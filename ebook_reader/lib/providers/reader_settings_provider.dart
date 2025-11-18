import 'package:flutter/material.dart';
import '../services/db_service.dart';

class ReaderSettingsProvider extends ChangeNotifier {
  final Map<String, bool> _darkMode = {};
  final Map<String, double> _fontSize = {};
  final Map<String, int> lastPage = {};
  final Map<String, Set<int>> bookmarks = {};
  final Map<String, Map<int, List<String>>> highlights = {};

  double fontSizeFor(String id) => _fontSize[id] ?? 18;
  bool isDarkModeFor(String id) => _darkMode[id] ?? false;

  Future<void> loadSettingsForBook(String id) async {
    final data = await DbService.instance.getSettings(id);
    if (data != null) {
      lastPage[id] = data["last_page"] ?? 0;
      _fontSize[id] = (data["font_size"] as num?)?.toDouble() ?? 18;
      _darkMode[id] = (data["dark_mode"] == 1);
    } else {
      lastPage[id] = 0;
      _fontSize[id] = 18;
      _darkMode[id] = false;
    }

    final b = await DbService.instance.getBookmarks(id);
    bookmarks[id] = b.toSet();

    final hs = await DbService.instance.getHighlights(id);
    final map = <int, List<String>>{};
    for (final r in hs) {
      final page = (r['page'] as int);
      final text = (r['text'] as String);
      map.putIfAbsent(page, () => []).add(text);
    }
    highlights[id] = map;

    notifyListeners();
  }

  Future<void> updateLastPage(String id, int page) async {
    lastPage[id] = page;
    await DbService.instance
        .upsert(id, page, fontSizeFor(id), isDarkModeFor(id));
    notifyListeners();
  }

  Future<void> updateFont(String id, double size) async {
    _fontSize[id] = size;
    await DbService.instance
        .upsert(id, lastPage[id] ?? 0, fontSizeFor(id), isDarkModeFor(id));
    notifyListeners();
  }

  Future<void> toggleTheme(String id) async {
    _darkMode[id] = !isDarkModeFor(id);
    await DbService.instance
        .upsert(id, lastPage[id] ?? 0, fontSizeFor(id), isDarkModeFor(id));
    notifyListeners();
  }

  bool isBookmarked(String id, int page) =>
      bookmarks[id]?.contains(page) ?? false;

  Future<void> toggleBookmark(String id, int page) async {
    final set = bookmarks.putIfAbsent(id, () => <int>{});
    if (set.contains(page)) {
      set.remove(page);
      await DbService.instance.removeBookmark(id, page);
    } else {
      set.add(page);
      await DbService.instance.addBookmark(id, page);
    }
    notifyListeners();
  }

  List<String> getHighlightsFor(String id, int page) =>
      highlights[id]?[page] ?? [];

  Future<void> addHighlight(String id, int page, String text) async {
    final map = highlights.putIfAbsent(id, () => {});
    final list = map.putIfAbsent(page, () => []);
    list.add(text);
    await DbService.instance.addHighlight(id, page, text);
    notifyListeners();
  }

  Future<void> removeHighlight(String id, int page, String text) async {
    final map = highlights[id];
    if (map != null) {
      final list = map[page];
      if (list != null) {
        list.remove(text);
        if (list.isEmpty) map.remove(page);
      }
    }
    await DbService.instance.removeHighlight(id, page, text);
    notifyListeners();
  }
}
