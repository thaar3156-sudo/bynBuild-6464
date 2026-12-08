import 'package:flutter/material.dart';

enum NewsCategory {
  all('الكل', Icons.public_rounded),
  politics('سياسة وحكومة', Icons.account_balance_rounded),
  economy('اقتصاد ومصارف', Icons.trending_up_rounded),
  security('أمن ودفاع', Icons.shield_rounded),
  services('صحة وخدمات', Icons.medical_services_rounded),
  education('تعليم وثقافة', Icons.school_rounded),
  sports('رياضة', Icons.sports_soccer_rounded);

  final String label;
  final IconData icon;
  const NewsCategory(this.label, this.icon);
}

class OfficialSource {
  final String id;
  final String name;
  final String shortName;
  final String domain;
  final String description;
  final Color accentColor;

  const OfficialSource({
    required this.id,
    required this.name,
    required this.shortName,
    required this.domain,
    required this.description,
    required this.accentColor,
  });

  String get officialUrl => 'https://$domain';
}

class OfficialSources {
  static const List<OfficialSource> all = [
    OfficialSource(
      id: 'ina',
      name: 'وكالة الأنباء العراقية (واع)',
      shortName: 'واع الرسمية',
      domain: 'ina.iq',
      description: 'الوكالة الإخبارية الرسمية الأولى لجمهورية العراق',
      accentColor: Color(0xFF10B981),
    ),
    OfficialSource(
      id: 'pmo',
      name: 'المكتب الإعلامي لرئيس الوزراء',
      shortName: 'رئاسة الوزراء',
      domain: 'pmo.iq',
      description: 'البيانات والقرارات الرسمية لمجلس الوزراء العراقي',
      accentColor: Color(0xFF0EA5E9),
    ),
    OfficialSource(
      id: 'parliament',
      name: 'مجلس النواب العراقي',
      shortName: 'مجلس النواب',
      domain: 'iq.parliament.iq',
      description: 'الأخبار التشريعية والرقابية وجداول الجلسات الرسمية',
      accentColor: Color(0xFF6366F1),
    ),
    OfficialSource(
      id: 'alsabaah',
      name: 'جريدة الصباح الرسمية',
      shortName: 'جريدة الصباح',
      domain: 'alsabaah.iq',
      description: 'الصحيفة اليومية الرسمية الصادرة عن شبكة الإعلام العراقي',
      accentColor: Color(0xFFF59E0B),
    ),
    OfficialSource(
      id: 'imn',
      name: 'شبكة الإعلام العراقي',
      shortName: 'الإعلام العراقي',
      domain: 'imn.iq',
      description: 'المؤسسة الإعلامية الرسمية للدولة العراقية',
      accentColor: Color(0xFF14B8A6),
    ),
    OfficialSource(
      id: 'cbi',
      name: 'البنك المركزي العراقي',
      shortName: 'البنك المركزي',
      domain: 'cbi.iq',
      description: 'البيانات النقدية والمصرفية وأسعار الصرف الرسمية',
      accentColor: Color(0xFFEAB308),
    ),
    OfficialSource(
      id: 'oil',
      name: 'وزارة النفط العراقية',
      shortName: 'وزارة النفط',
      domain: 'oil.gov.iq',
      description: 'أخبار الطاقة والإنتاج والتصدير النفطي الرسمي',
      accentColor: Color(0xFFF97316),
    ),
    OfficialSource(
      id: 'moi',
      name: 'وزارة الداخلية العراقية',
      shortName: 'وزارة الداخلية',
      domain: 'moi.gov.iq',
      description: 'البيانات الأمنية والخدمية والمرورية الرسمية',
      accentColor: Color(0xFF3B82F6),
    ),
    OfficialSource(
      id: 'mod',
      name: 'وزارة الدفاع العراقية',
      shortName: 'وزارة الدفاع',
      domain: 'mod.mil.iq',
      description: 'بيانات العمليات العسكرية والأمن الوطني',
      accentColor: Color(0xFF22C55E),
    ),
    OfficialSource(
      id: 'moh',
      name: 'وزارة الصحة العراقية',
      shortName: 'وزارة الصحة',
      domain: 'moh.gov.iq',
      description: 'البلاغات الصحية والخدمات الطبية الرسمية',
      accentColor: Color(0xFFEC4899),
    ),
    OfficialSource(
      id: 'mohesr',
      name: 'وزارة التعليم العالي والبحث العلمي',
      shortName: 'التعليم العالي',
      domain: 'mohesr.gov.iq',
      description: 'قرارات الجامعات والبعثات والقبول المركزي',
      accentColor: Color(0xFF8B5CF6),
    ),
    OfficialSource(
      id: 'mofa',
      name: 'وزارة الخارجية العراقية',
      shortName: 'وزارة الخارجية',
      domain: 'mofa.gov.iq',
      description: 'البيانات الدبلوماسية والعلاقات الدولية للعراق',
      accentColor: Color(0xFF06B6D4),
    ),
  ];

  static OfficialSource? matchByUrlOrName(String? url, String? sourceName) {
    final lowerUrl = (url ?? '').toLowerCase();
    final lowerName = (sourceName ?? '').toLowerCase();
    for (final s in all) {
      if (lowerUrl.contains(s.domain) ||
          lowerName.contains(s.domain) ||
          lowerName.contains(s.shortName.toLowerCase()) ||
          lowerName.contains(s.name.toLowerCase())) {
        return s;
      }
    }
    if (lowerName.contains('الأنباء العراقية') || lowerName.contains('واع')) {
      return all[0];
    }
    if (lowerName.contains('رئيس الوزراء') || lowerName.contains('مجلس الوزراء')) {
      return all[1];
    }
    if (lowerName.contains('النواب') || lowerName.contains('البرلمان')) {
      return all[2];
    }
    if (lowerName.contains('الصباح')) {
      return all[3];
    }
    if (lowerName.contains('البنك المركزي')) {
      return all[5];
    }
    return null;
  }
}

class NewsArticle {
  final String id;
  final String title;
  final String summary;
  final String url;
  final String? imageUrl;
  final OfficialSource source;
  final NewsCategory category;
  final DateTime publishedAt;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.url,
    this.imageUrl,
    required this.source,
    required this.category,
    required this.publishedAt,
  });

  String get timeAgoArabic {
    final diff = DateTime.now().difference(publishedAt);
    if (diff.inSeconds < 60) return 'الآن';
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      if (m == 1) return 'منذ دقيقة';
      if (m == 2) return 'منذ دقيقتين';
      if (m <= 10) return 'منذ $m دقائق';
      return 'منذ $m دقيقة';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      if (h == 1) return 'منذ ساعة';
      if (h == 2) return 'منذ ساعتين';
      if (h <= 10) return 'منذ $h ساعات';
      return 'منذ $h ساعة';
    }
    final d = diff.inDays;
    if (d == 1) return 'منذ يوم';
    if (d == 2) return 'منذ يومين';
    if (d <= 10) return 'منذ $d أيام';
    return '${publishedAt.year}/${publishedAt.month.toString().padLeft(2, '0')}/${publishedAt.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'url': url,
        'imageUrl': imageUrl,
        'sourceId': source.id,
        'category': category.name,
        'publishedAt': publishedAt.toIso8601String(),
      };

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    final sourceId = json['sourceId'] as String? ?? 'ina';
    final matchedSource = OfficialSources.all.firstWhere(
      (s) => s.id == sourceId,
      orElse: () => OfficialSources.all.first,
    );
    final catName = json['category'] as String? ?? 'all';
    final matchedCat = NewsCategory.values.firstWhere(
      (c) => c.name == catName,
      orElse: () => NewsCategory.all,
    );
    return NewsArticle(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      url: json['url'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      source: matchedSource,
      category: matchedCat,
      publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
