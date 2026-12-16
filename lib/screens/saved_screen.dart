import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/bookmark_store.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final BookmarkStore _store = BookmarkStore();
  List<Article> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _store.load();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _toggle(Article article) async {
    await _store.toggle(article);
    await _load();
  }

  void _open(Article article) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ArticleDetailScreen(article: article)),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Stories')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No saved stories yet. Tap the bookmark icon on a story to save it.'),
                ))
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final article = _items[index];
                    return ArticleCard(
                      article: article,
                      isBookmarked: true,
                      onBookmarkTap: () => _toggle(article),
                      onTap: () => _open(article),
                    );
                  },
                ),
    );
  }
}
