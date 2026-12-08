import 'package:flutter/material.dart';
import '../models/news_article.dart';
import '../services/bookmark_service.dart';
import '../services/news_service.dart';
import '../widgets/liquid_glass.dart';
import 'home_screen.dart';

class SourcesScreen extends StatelessWidget {
  final NewsService newsService;
  final BookmarkService bookmarkService;

  const SourcesScreen({
    super.key,
    required this.newsService,
    required this.bookmarkService,
  });

  void _openSourceNews(BuildContext context, OfficialSource source) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.transparent,
          body: LiquidGlassBackground(
            isDark: isDark,
            child: HomeScreen(
              newsService: newsService,
              bookmarkService: bookmarkService,
              initialSourceFilter: source,
            ),
          ),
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

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: LiquidGlassContainer(
              blurSigma: 16,
              borderRadius: BorderRadius.circular(24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_rounded,
                    color: Color(0xFF10B981),
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'المصادر العراقية الرسمية',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          '${OfficialSources.all.length} مؤسسة ووكالة رسمية معتمدة',
                          style: TextStyle(
                            fontSize: 12,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
              itemCount: OfficialSources.all.length,
              itemBuilder: (context, index) {
                final source = OfficialSources.all[index];
                return LiquidGlassContainer(
                  enableBlur: false,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => _openSourceNews(context, source),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: source.accentColor.withValues(
                            alpha: isDark ? 0.2 : 0.14,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: source.accentColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Icon(
                          Icons.verified_rounded,
                          color: source.accentColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              source.name,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              source.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              source.domain,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: source.accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: textSecondary,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
