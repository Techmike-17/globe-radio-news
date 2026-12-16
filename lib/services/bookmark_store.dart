import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

class BookmarkStore {
  static const _key = 'bookmarked_articles_v1';

  Future<List<Article>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(Article.fromJson)
          .toList();
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<bool> isBookmarked(String articleId) async {
    final items = await load();
    return items.any((a) => a.id == articleId);
  }

  Future<void> toggle(Article article) async {
    final items = await load();
    final index = items.indexWhere((a) => a.id == article.id);
    if (index >= 0) {
      items.removeAt(index);
    } else {
      items.insert(0, article);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items.map((a) => a.toJson()).toList()));
  }

  Future<void> remove(String articleId) async {
    final items = await load();
    items.removeWhere((a) => a.id == articleId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items.map((a) => a.toJson()).toList()));
  }
}
