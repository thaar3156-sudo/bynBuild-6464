import 'package:flutter/material.dart';
import '../models/news_article.dart';
import '../services/bookmark_service.dart';
import '../services/news_service.dart';
import '../widgets/liquid_glass.dart';
import 'article_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final NewsService newsService;
  final BookmarkService bookmarkService;
  final OfficialSource? initialSourceFilter;

  const HomeScreen({
    super.key,
    required this.newsService,
    required this.bookmarkService,
    this.initialSourceFilter,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NewsCategory _selectedCategory = NewsCategory.all;
  OfficialSource? _selectedSource;
  List<NewsArticle> _articles = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedSource = widget.initialSourceFilter;
    _loadNews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNews({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await widget.newsService.fetchNews(
      category: _selectedCategory,
      sourceFilter: _selectedSource,
      forceRefresh: forceRefresh,
    );

    if (!mounted) return;
    setState(() {
      _articles = result.articles;
      _errorMessage = result.errorMessage;
      _isLoading = false;
    });
  }

  List<NewsArticle> get _filteredArticles {
    if (_searchQuery.trim().isEmpty) return _articles;
    final q = _searchQuery.trim().toLowerCase();
    return _articles.where((a) {
      return a.title.toLowerCase().contains(q) ||
          a.summary.toLowerCase().contains(q) ||
          a.source.name.toLowerCase().contains(q);
    }).toList();
  }

  void _openArticle(NewsArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ArticleDetailScreen(
          article: article,
          bookmarkService: widget.bookmarkService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.72)
        : const Color(0xFF475569);

    final filtered = _filteredArticles;
    final featured = filtered.take(5).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: LiquidGlassContainer(
              blurSigma: 16,
              borderRadius: BorderRadius.circular(24),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      if (_selectedSource != null &&
                          widget.initialSourceFilter != null) ...[
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: textPrimary,
                            size: 19,
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedSource?.name ?? 'أخبار العراق الرسمية',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              _selectedSource != null
                                  ? _selectedSource!.domain
                                  : 'مصادر حكومية ورسمية موثوقة 100%',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _showSearch = !_showSearch;
                            if (!_showSearch) {
                              _searchController.clear();
                              _searchQuery = '';
                            }
                          });
                        },
                        icon: Icon(
                          _showSearch
                              ? Icons.close_rounded
                              : Icons.search_rounded,
                          color: textPrimary,
                        ),
                        tooltip: 'بحث في الأخبار',
                      ),
                      IconButton(
                        onPressed: () => _loadNews(forceRefresh: true),
                        icon: Icon(Icons.refresh_rounded, color: textPrimary),
                        tooltip: 'تحديث',
                      ),
                    ],
                  ),
                  if (_showSearch) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      style: TextStyle(color: textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'ابحث في الأخبار الرسمية...',
                        hintStyle: TextStyle(color: textSecondary, fontSize: 13.5),
                        prefixIcon: Icon(Icons.search_rounded, color: textSecondary),
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withValues(alpha: 0.07)
                            : Colors.black.withValues(alpha: 0.04),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: NewsCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = NewsCategory.values[index];
                final isSelected = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () {
                    if (_selectedCategory == cat) return;
                    setState(() => _selectedCategory = cat);
                    _loadNews();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
                            )
                          : null,
                      color: isSelected
                          ? null
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.white.withValues(alpha: 0.68)),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.16)
                                : Colors.white.withValues(alpha: 0.9)),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cat.icon,
                          size: 15,
                          color: isSelected ? Colors.white : textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat.label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                            color: isSelected ? Colors.white : textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? _buildLoadingSkeleton(isDark)
                : _errorMessage != null && filtered.isEmpty
                    ? _buildErrorState(textPrimary, textSecondary)
                    : filtered.isEmpty
                        ? _buildEmptySearch(textPrimary, textSecondary)
                        : RefreshIndicator(
                            color: const Color(0xFF10B981),
                            onRefresh: () => _loadNews(forceRefresh: true),
                            child: CustomScrollView(
                              physics: const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics(),
                              ),
                              cacheExtent: 700,
                              slivers: [
                                if (_searchQuery.isEmpty && featured.isNotEmpty)
                                  SliverToBoxAdapter(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              18, 10, 18, 8),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFF10B981),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'أبرز الأخبار الرسمية الآن',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 176,
                                          child: ListView.separated(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16),
                                            scrollDirection: Axis.horizontal,
                                            physics:
                                                const BouncingScrollPhysics(),
                                            itemCount: featured.length,
                                            separatorBuilder: (_, __) =>
                                                const SizedBox(width: 12),
                                            itemBuilder: (context, idx) {
                                              final item = featured[idx];
                                              return SizedBox(
                                                width: 285,
                                                child: LiquidGlassContainer(
                                                  enableBlur: true,
                                                  blurSigma: 12,
                                                  borderRadius:
                                                      BorderRadius.circular(24),
                                                  padding:
                                                      const EdgeInsets.all(16),
                                                  tintColor: item
                                                      .source.accentColor
                                                      .withValues(
                                                          alpha: isDark
                                                              ? 0.16
                                                              : 0.14),
                                                  onTap: () =>
                                                      _openArticle(item),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Align(
                                                              alignment:
                                                                  AlignmentDirectional
                                                                      .centerStart,
                                                              child:
                                                                  OfficialSourceBadge(
                                                                source:
                                                                    item.source,
                                                                compact: true,
                                                              ),
                                                            ),
                                                          ),
                                                          Text(
                                                            item.timeAgoArabic,
                                                            style: TextStyle(
                                                              fontSize: 11,
                                                              color:
                                                                  textSecondary,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const Spacer(),
                                                      Text(
                                                        item.title,
                                                        maxLines: 3,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 15,
                                                          height: 1.45,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: textPrimary,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        'اضغط لقراءة التفاصيل الرسمية ←',
                                                        style: TextStyle(
                                                          fontSize: 11.5,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: item.source
                                                              .accentColor,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                      ],
                                    ),
                                  ),
                                SliverList.builder(
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final article = filtered[index];
                                    return ListenableBuilder(
                                      listenable: widget.bookmarkService,
                                      builder: (context, _) {
                                        final saved = widget.bookmarkService
                                            .isBookmarked(article.id);
                                        return NewsCard(
                                          article: article,
                                          isBookmarked: saved,
                                          onTap: () => _openArticle(article),
                                          onBookmarkTap: () => widget
                                              .bookmarkService
                                              .toggleBookmark(article),
                                        );
                                      },
                                    );
                                  },
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 98),
                                ),
                              ],
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton(bool isDark) {
    final shimmerColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    return ListView.builder(
      padding: const EdgeInsets.only(top: 12, bottom: 96),
      itemCount: 5,
      itemBuilder: (_, __) => LiquidGlassContainer(
        enableBlur: false,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 120,
              height: 18,
              decoration: BoxDecoration(
                color: shimmerColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 16,
              decoration: BoxDecoration(
                color: shimmerColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 220,
              height: 16,
              decoration: BoxDecoration(
                color: shimmerColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(Color textPrimary, Color textSecondary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LiquidGlassContainer(
          blurSigma: 14,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 46,
                color: Color(0xFFF59E0B),
              ),
              const SizedBox(height: 14),
              Text(
                _errorMessage ?? 'تعذر تحميل الأخبار',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => _loadNews(forceRefresh: true),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearch(Color textPrimary, Color textSecondary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LiquidGlassContainer(
          blurSigma: 14,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off_rounded, size: 44, color: textSecondary),
              const SizedBox(height: 12),
              Text(
                'لا توجد نتائج مطابقة لـ "$_searchQuery"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
