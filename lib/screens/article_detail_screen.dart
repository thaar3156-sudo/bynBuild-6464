import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/news_article.dart';
import '../services/bookmark_service.dart';
import '../widgets/liquid_glass.dart';

class ArticleDetailScreen extends StatelessWidget {
  final NewsArticle article;
  final BookmarkService bookmarkService;

  const ArticleDetailScreen({
    super.key,
    required this.article,
    required this.bookmarkService,
  });

  Future<void> _openOfficialSource(BuildContext context) async {
    final uri = Uri.tryParse(article.url);
    if (uri == null) {
      _showSnack(context, 'رابط المصدر غير صالح.');
      return;
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showSnack(context, 'تعذر فتح المتصفح لعرض الخبر الرسمي.');
      }
    } catch (_) {
      if (context.mounted) {
        _showSnack(context, 'تعذر فتح الرابط الرسمي.');
      }
    }
  }

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.78)
        : const Color(0xFF334155);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LiquidGlassBackground(
        isDark: isDark,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: LiquidGlassContainer(
                  blurSigma: 16,
                  borderRadius: BorderRadius.circular(20),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: textPrimary,
                          size: 20,
                        ),
                        tooltip: 'رجوع',
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'تفاصيل الخبر الرسمي',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      ListenableBuilder(
                        listenable: bookmarkService,
                        builder: (context, _) {
                          final saved = bookmarkService.isBookmarked(article.id);
                          return IconButton(
                            onPressed: () => bookmarkService.toggleBookmark(article),
                            icon: Icon(
                              saved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: saved ? const Color(0xFF10B981) : textPrimary,
                            ),
                            tooltip: saved ? 'إزالة من المحفوظات' : 'حفظ الخبر',
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (article.imageUrl != null &&
                          article.imageUrl!.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Image.network(
                              article.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      LiquidGlassContainer(
                        blurSigma: 14,
                        borderRadius: BorderRadius.circular(26),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                OfficialSourceBadge(source: article.source),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : Colors.black.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        article.category.icon,
                                        size: 14,
                                        color: textSecondary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        article.category.label,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              article.title,
                              style: TextStyle(
                                fontSize: 20,
                                height: 1.5,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 15,
                                  color: textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${article.timeAgoArabic}  •  ${article.publishedAt.year}/${article.publishedAt.month.toString().padLeft(2, '0')}/${article.publishedAt.day.toString().padLeft(2, '0')}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Divider(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.12)
                                  : Colors.black.withValues(alpha: 0.08),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              article.summary,
                              style: TextStyle(
                                fontSize: 15.5,
                                height: 1.75,
                                color: textPrimary.withValues(alpha: 0.92),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: article.source.accentColor.withValues(
                                  alpha: isDark ? 0.14 : 0.09,
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: article.source.accentColor
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_rounded,
                                    color: article.source.accentColor,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'مصدر عراقي رسمي معتمد',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${article.source.name} (${article.source.domain})',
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
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () => _openOfficialSource(context),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                icon: const Icon(Icons.open_in_new_rounded),
                                label: const Text(
                                  'قراءة الخبر كاملاً في الموقع الرسمي',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
