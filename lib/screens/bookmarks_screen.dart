import 'package:flutter/material.dart';
import '../services/bookmark_service.dart';
import '../widgets/liquid_glass.dart';
import 'article_detail_screen.dart';

class BookmarksScreen extends StatelessWidget {
  final BookmarkService bookmarkService;

  const BookmarksScreen({
    super.key,
    required this.bookmarkService,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.72)
        : const Color(0xFF475569);

    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: bookmarkService,
        builder: (context, _) {
          final saved = bookmarkService.bookmarks;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: LiquidGlassContainer(
                  blurSigma: 16,
                  borderRadius: BorderRadius.circular(24),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.bookmarks_rounded,
                        color: Color(0xFF10B981),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الأخبار المحفوظة',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              'متاحة للقراءة في أي وقت (${saved.length})',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (saved.isNotEmpty)
                        IconButton(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('مسح المحفوظات'),
                                content: const Text(
                                  'هل تريد حذف جميع الأخبار المحفوظة؟',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('إلغاء'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                    ),
                                    child: const Text('حذف الكل'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await bookmarkService.clearBookmarks();
                            }
                          },
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: textSecondary,
                          ),
                          tooltip: 'مسح الكل',
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: saved.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: LiquidGlassContainer(
                            blurSigma: 14,
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.bookmark_add_outlined,
                                  size: 48,
                                  color: textSecondary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'لا توجد أخبار محفوظة بعد',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'اضغط على أيقونة الحفظ في أي خبر للرجوع إليه لاحقاً.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(top: 4, bottom: 100),
                        itemCount: saved.length,
                        itemBuilder: (context, index) {
                          final article = saved[index];
                          return NewsCard(
                            article: article,
                            isBookmarked: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ArticleDetailScreen(
                                    article: article,
                                    bookmarkService: bookmarkService,
                                  ),
                                ),
                              );
                            },
                            onBookmarkTap: () =>
                                bookmarkService.toggleBookmark(article),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
