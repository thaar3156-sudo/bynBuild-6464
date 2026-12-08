import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/news_article.dart';

class BookmarkService extends ChangeNotifier {
  static const String _bookmarksKey = 'saved_iraq_news_v1';
  static const String _darkModeKey = 'liquid_glass_dark_mode';

  final List<NewsArticle> _bookmarks = [];
  bool _isDarkMode = true;
  bool _initialized = false;

  List<NewsArticle> get bookmarks => List.unmodifiable(_bookmarks);
  bool get isDarkMode => _isDarkMode;
  bool get initialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_darkModeKey) ?? true;

    final rawList = prefs.getStringList(_bookmarksKey) ?? [];
    _bookmarks.clear();
    for (final raw in rawList) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _bookmarks.add(NewsArticle.fromJson(map));
      } catch (_) {}
    }
    _initialized = true;
    notifyListeners();
  }

  bool isBookmarked(String articleId) {
    return _bookmarks.any((a) => a.id == articleId);
  }

  Future<void> toggleBookmark(NewsArticle article) async {
    final idx = _bookmarks.indexWhere((a) => a.id == article.id);
    if (idx >= 0) {
      _bookmarks.removeAt(idx);
    } else {
      _bookmarks.insert(0, article);
    }
    notifyListeners();
    await _persistBookmarks();
  }

  Future<void> clearBookmarks() async {
    _bookmarks.clear();
    notifyListeners();
    await _persistBookmarks();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, _isDarkMode);
  }

  Future<void> _persistBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _bookmarks.map((a) => jsonEncode(a.toJson())).toList();
    await prefs.setStringList(_bookmarksKey, encoded);
  }
}
