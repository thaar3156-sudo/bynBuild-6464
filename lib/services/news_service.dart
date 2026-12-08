import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../models/news_article.dart';

class NewsFetchResult {
  final List<NewsArticle> articles;
  final String? errorMessage;

  const NewsFetchResult({
    required this.articles,
    this.errorMessage,
  });
}

class NewsService {
  static const Duration _timeout = Duration(seconds: 12);

  static const Map<String, String> _headers = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36',
    'Accept': 'application/rss+xml, application/xml, application/json, text/xml;q=0.9, */*;q=0.8',
  };

  final Map<String, List<NewsArticle>> _cache = {};

  Future<NewsFetchResult> fetchNews({
    NewsCategory category = NewsCategory.all,
    OfficialSource? sourceFilter,
    bool forceRefresh = false,
  }) async {
    final cacheKey = '${category.name}_${sourceFilter?.id ?? 'all'}';
    if (!forceRefresh && _cache.containsKey(cacheKey)) {
      return NewsFetchResult(articles: _cache[cacheKey]!);
    }

    final List<Future<List<NewsArticle>>> tasks = [];

    if (sourceFilter != null) {
      tasks.add(_fetchGoogleNewsForOfficialDomains(
        domains: [sourceFilter.domain],
        category: category,
        forcedSource: sourceFilter,
      ));
      if (sourceFilter.id == 'parliament') {
        tasks.add(_fetchParliamentWpJson());
      } else if (sourceFilter.id == 'ina') {
        tasks.add(_fetchDirectRss(
          'https://www.ina.iq/rssfeed',
          OfficialSources.all[0],
          category,
        ));
      }
    } else {
      final domains = OfficialSources.all.map((s) => s.domain).toList();
      tasks.add(_fetchGoogleNewsForOfficialDomains(
        domains: domains,
        category: category,
      ));

      if (category == NewsCategory.all || category == NewsCategory.politics) {
        tasks.add(_fetchParliamentWpJson());
      }
      if (category == NewsCategory.all) {
        tasks.add(_fetchDirectRss(
          'https://www.ina.iq/rssfeed',
          OfficialSources.all[0],
          category,
        ));
      }
    }

    try {
      final results = await Future.wait(
        tasks.map((f) => f.catchError((_) => <NewsArticle>[])),
      );

      final combined = <NewsArticle>[];
      for (final list in results) {
        combined.addAll(list);
      }

      if (combined.isEmpty) {
        // Check connectivity by testing a lightweight lookup
        final hasNet = await _hasInternetConnection();
        if (!hasNet) {
          return const NewsFetchResult(
            articles: [],
            errorMessage: 'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مجدداً.',
          );
        }
        return const NewsFetchResult(
          articles: [],
          errorMessage: 'لم يتم العثور على أخبار جديدة من المصادر الرسمية حالياً.',
        );
      }

      final deduped = _deduplicateAndSort(combined);
      _cache[cacheKey] = deduped;
      return NewsFetchResult(articles: deduped);
    } on SocketException {
      return const NewsFetchResult(
        articles: [],
        errorMessage: 'تعذر الاتصال بالشبكة. تحقق من اتصال الإنترنت.',
      );
    } on TimeoutException {
      return const NewsFetchResult(
        articles: [],
        errorMessage: 'انتهت مهلة الاتصال بالمصادر الرسمية. حاول مجدداً.',
      );
    } catch (_) {
      return const NewsFetchResult(
        articles: [],
        errorMessage: 'حدث خطأ أثناء جلب الأخبار الرسمية. يرجى المحاولة لاحقاً.',
      );
    }
  }

  Future<bool> _hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('ina.iq').timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      try {
        final result = await InternetAddress.lookup('google.com').timeout(const Duration(seconds: 4));
        return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
      } catch (_) {
        return false;
      }
    }
  }

  Future<List<NewsArticle>> _fetchGoogleNewsForOfficialDomains({
    required List<String> domains,
    required NewsCategory category,
    OfficialSource? forcedSource,
  }) async {
    final siteQuery = domains.map((d) => 'site:$d').join(' OR ');
    final categoryKeywords = _keywordsForCategory(category);
    final rawQuery = categoryKeywords.isEmpty
        ? '($siteQuery)'
        : '($siteQuery) ($categoryKeywords)';
    final encodedQuery = Uri.encodeQueryComponent(rawQuery);
    final url = Uri.parse(
      'https://news.google.com/rss/search?q=$encodedQuery&hl=ar&gl=IQ&ceid=IQ:ar',
    );

    final response = await http.get(url, headers: _headers).timeout(_timeout);
    if (response.statusCode != 200) return [];

    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    final doc = XmlDocument.parse(body);
    final items = doc.findAllElements('item');
    final articles = <NewsArticle>[];

    for (final item in items) {
      final rawTitle = item.getElement('title')?.innerText ?? '';
      final link = item.getElement('link')?.innerText.trim() ?? '';
      final pubDateStr = item.getElement('pubDate')?.innerText.trim() ?? '';
      final descriptionRaw = item.getElement('description')?.innerText ?? '';
      final sourceEl = item.getElement('source');
      final sourceUrl = sourceEl?.getAttribute('url') ?? '';
      final sourceText = sourceEl?.innerText.trim() ?? '';

      final matchedSource = forcedSource ??
          OfficialSources.matchByUrlOrName(sourceUrl, sourceText) ??
          OfficialSources.matchByUrlOrName(link, rawTitle);

      if (matchedSource == null) continue;

      final cleanTitle = _cleanGoogleNewsTitle(rawTitle, sourceText);
      if (cleanTitle.isEmpty || link.isEmpty) continue;

      final cleanSummary = _stripHtml(descriptionRaw);
      final publishedAt = _parseDate(pubDateStr);
      final imageUrl = _extractImageFromHtml(descriptionRaw);
      final inferredCategory = category == NewsCategory.all
          ? _inferCategory('$cleanTitle $cleanSummary', matchedSource)
          : category;

      articles.add(
        NewsArticle(
          id: link.hashCode.toString(),
          title: cleanTitle,
          summary: cleanSummary.isEmpty ? cleanTitle : cleanSummary,
          url: link,
          imageUrl: imageUrl,
          source: matchedSource,
          category: inferredCategory,
          publishedAt: publishedAt,
        ),
      );
    }

    return articles;
  }

  Future<List<NewsArticle>> _fetchDirectRss(
    String rssUrl,
    OfficialSource source,
    NewsCategory requestedCategory,
  ) async {
    final response = await http.get(Uri.parse(rssUrl), headers: _headers).timeout(_timeout);
    if (response.statusCode != 200) return [];

    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    final doc = XmlDocument.parse(body);
    final items = doc.findAllElements('item');
    final articles = <NewsArticle>[];

    for (final item in items) {
      final title = _stripHtml(item.getElement('title')?.innerText ?? '');
      final link = item.getElement('link')?.innerText.trim() ?? '';
      final descRaw = item.getElement('description')?.innerText ?? '';
      final pubDate = item.getElement('pubDate')?.innerText.trim() ?? '';
      final enclosureUrl = item.getElement('enclosure')?.getAttribute('url');

      if (title.isEmpty || link.isEmpty) continue;

      final summary = _stripHtml(descRaw);
      final imageUrl = enclosureUrl ?? _extractImageFromHtml(descRaw);
      final inferredCategory = _inferCategory('$title $summary', source);

      if (requestedCategory != NewsCategory.all &&
          inferredCategory != requestedCategory) {
        continue;
      }

      articles.add(
        NewsArticle(
          id: link.hashCode.toString(),
          title: title,
          summary: summary.isEmpty ? title : summary,
          url: link,
          imageUrl: imageUrl,
          source: source,
          category: inferredCategory,
          publishedAt: _parseDate(pubDate),
        ),
      );
    }
    return articles;
  }

  Future<List<NewsArticle>> _fetchParliamentWpJson() async {
    final url = Uri.parse(
      'https://iq.parliament.iq/wp-json/wp/v2/posts?_embed&per_page=10',
    );
    final response = await http.get(url, headers: _headers).timeout(_timeout);
    if (response.statusCode != 200) return [];

    final decoded = jsonDecode(utf8.decode(response.bodyBytes, allowMalformed: true));
    if (decoded is! List) return [];

    final parliamentSource = OfficialSources.all.firstWhere(
      (s) => s.id == 'parliament',
    );
    final articles = <NewsArticle>[];

    for (final post in decoded) {
      if (post is! Map<String, dynamic>) continue;
      final titleObj = post['title'] as Map<String, dynamic>?;
      final excerptObj = post['excerpt'] as Map<String, dynamic>?;
      final contentObj = post['content'] as Map<String, dynamic>?;
      final link = post['link'] as String? ?? '';
      final dateStr = post['date'] as String? ?? '';

      final title = _stripHtml(titleObj?['rendered'] as String? ?? '');
      if (title.isEmpty || link.isEmpty) continue;

      final excerpt = _stripHtml(excerptObj?['rendered'] as String? ?? '');
      final content = _stripHtml(contentObj?['rendered'] as String? ?? '');
      final summary = content.length > excerpt.length ? content : excerpt;

      String? imageUrl;
      final embedded = post['_embedded'] as Map<String, dynamic>?;
      final media = embedded?['wp:featuredmedia'] as List?;
      if (media != null && media.isNotEmpty && media.first is Map) {
        imageUrl = (media.first as Map)['source_url'] as String?;
      }

      articles.add(
        NewsArticle(
          id: link.hashCode.toString(),
          title: title,
          summary: summary.isEmpty ? title : summary,
          url: link,
          imageUrl: imageUrl,
          source: parliamentSource,
          category: NewsCategory.politics,
          publishedAt: _parseDate(dateStr),
        ),
      );
    }

    return articles;
  }

  String _keywordsForCategory(NewsCategory category) {
    switch (category) {
      case NewsCategory.all:
        return '';
      case NewsCategory.politics:
        return 'رئيس الوزراء OR مجلس النواب OR وزارة الخارجية OR الحكومة OR قانون';
      case NewsCategory.economy:
        return 'البنك المركزي OR اقتصاد OR نفط OR موازنة OR دينار OR استثمار';
      case NewsCategory.security:
        return 'أمن OR وزارة الداخلية OR وزارة الدفاع OR العمليات المشتركة OR شرطة';
      case NewsCategory.services:
        return 'وزارة الصحة OR كهرباء OR خدمات OR إعمار OR بلدية OR ماء';
      case NewsCategory.education:
        return 'التعليم العالي OR تربية OR جامعات OR ثقافة OR طلبة';
      case NewsCategory.sports:
        return 'رياضة OR المنتخب العراقي OR كرة القدم OR دوري نجوم العراق';
    }
  }

  NewsCategory _inferCategory(String text, OfficialSource source) {
    if (source.id == 'cbi' || source.id == 'oil') return NewsCategory.economy;
    if (source.id == 'moi' || source.id == 'mod') return NewsCategory.security;
    if (source.id == 'moh') return NewsCategory.services;
    if (source.id == 'mohesr') return NewsCategory.education;
    if (source.id == 'parliament' || source.id == 'pmo' || source.id == 'mofa') {
      return NewsCategory.politics;
    }

    if (RegExp(r'كرة|المنتخب|دوري|رياضة|ملعب|أولمبي').hasMatch(text)) {
      return NewsCategory.sports;
    }
    if (RegExp(r'بنك|نفط|دولار|دينار|موازنة|استثمار|تجارة|اقتصاد').hasMatch(text)) {
      return NewsCategory.economy;
    }
    if (RegExp(r'أمن|شرطة|دفاع|جيش|مكافحة|إرهاب|مخدرات|حدود').hasMatch(text)) {
      return NewsCategory.security;
    }
    if (RegExp(r'صحة|مستشفى|كهرباء|إعمار|طريق|ماء|خدمات').hasMatch(text)) {
      return NewsCategory.services;
    }
    if (RegExp(r'جامعة|تعليم|تربية|طلبة|ثقافة|كتاب|معرض').hasMatch(text)) {
      return NewsCategory.education;
    }
    return NewsCategory.politics;
  }

  List<NewsArticle> _deduplicateAndSort(List<NewsArticle> list) {
    final seen = <String>{};
    final result = <NewsArticle>[];
    list.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    for (final article in list) {
      final normalized = article.title.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (seen.add(normalized)) {
        result.add(article);
      }
    }
    return result;
  }

  String _cleanGoogleNewsTitle(String title, String sourceName) {
    var cleaned = _stripHtml(title);
    if (sourceName.isNotEmpty) {
      final suffix = ' - $sourceName';
      if (cleaned.endsWith(suffix)) {
        cleaned = cleaned.substring(0, cleaned.length - suffix.length);
      }
    }
    return cleaned.trim();
  }

  String _stripHtml(String input) {
    if (input.isEmpty) return '';
    return input
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&laquo;', '«')
        .replaceAll('&raquo;', '»')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String? _extractImageFromHtml(String html) {
    final match = RegExp(r'<img[^>]+src="([^"]+)"', caseSensitive: false).firstMatch(html);
    if (match != null) {
      final url = match.group(1);
      if (url != null && url.startsWith('http')) return url;
    }
    return null;
  }

  DateTime _parseDate(String raw) {
    if (raw.isEmpty) return DateTime.now();
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso.toLocal();

    try {
      return HttpDate.parse(raw).toLocal();
    } catch (_) {
      return DateTime.now();
    }
  }
}
