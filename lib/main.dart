import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/bookmarks_screen.dart';
import 'screens/home_screen.dart';
import 'screens/sources_screen.dart';
import 'services/bookmark_service.dart';
import 'services/news_service.dart';
import 'widgets/liquid_glass.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
    ),
  );
  final bookmarkService = BookmarkService();
  await bookmarkService.init();
  runApp(IraqOfficialNewsApp(bookmarkService: bookmarkService));
}

class IraqOfficialNewsApp extends StatelessWidget {
  final BookmarkService bookmarkService;

  const IraqOfficialNewsApp({
    super.key,
    required this.bookmarkService,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: bookmarkService,
      builder: (context, _) {
        final isDark = bookmarkService.isDarkMode;
        return MaterialApp(
          title: 'أخبار العراق الرسمية',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar', 'IQ'),
          supportedLocales: const [
            Locale('ar', 'IQ'),
            Locale('ar'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorSchemeSeed: const Color(0xFF10B981),
            scaffoldBackgroundColor: Colors.transparent,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorSchemeSeed: const Color(0xFF10B981),
            scaffoldBackgroundColor: Colors.transparent,
          ),
          home: MainShell(bookmarkService: bookmarkService),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final BookmarkService bookmarkService;

  const MainShell({super.key, required this.bookmarkService});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final NewsService _newsService = NewsService();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: LiquidGlassBackground(
        isDark: isDark,
        child: Stack(
          children: [
            IndexedStack(
              index: _currentIndex,
              children: [
                HomeScreen(
                  newsService: _newsService,
                  bookmarkService: widget.bookmarkService,
                ),
                SourcesScreen(
                  newsService: _newsService,
                  bookmarkService: widget.bookmarkService,
                ),
                BookmarksScreen(
                  bookmarkService: widget.bookmarkService,
                ),
              ],
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14 + MediaQuery.of(context).padding.bottom,
              child: LiquidGlassContainer(
                blurSigma: 20,
                borderRadius: BorderRadius.circular(30),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavButton(
                      icon: Icons.newspaper_rounded,
                      label: 'الرئيسية',
                      selected: _currentIndex == 0,
                      onTap: () => setState(() => _currentIndex = 0),
                      textPrimary: textPrimary,
                    ),
                    _NavButton(
                      icon: Icons.account_balance_rounded,
                      label: 'المصادر',
                      selected: _currentIndex == 1,
                      onTap: () => setState(() => _currentIndex = 1),
                      textPrimary: textPrimary,
                    ),
                    _NavButton(
                      icon: Icons.bookmarks_rounded,
                      label: 'المحفوظات',
                      selected: _currentIndex == 2,
                      onTap: () => setState(() => _currentIndex = 2),
                      textPrimary: textPrimary,
                    ),
                    _NavButton(
                      icon: isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      label: isDark ? 'فاتح' : 'داكن',
                      selected: false,
                      onTap: () => widget.bookmarkService.toggleTheme(),
                      textPrimary: textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color textPrimary;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? Colors.white : textPrimary.withValues(alpha: 0.72),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
