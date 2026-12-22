import 'package:flutter/material.dart';

import '../models/article.dart';
import '../models/category.dart';
import '../models/region.dart';
import '../services/bookmark_store.dart';
import '../services/news_service.dart';
import '../widgets/app_logo.dart';
import '../widgets/article_card.dart';
import 'admin/admin_home_screen.dart';
import 'article_detail_screen.dart';
import 'saved_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NewsService _newsService = const NewsService();
  final BookmarkStore _bookmarkStore = BookmarkStore();

  String _selectedRegionId = 'all';
  String _selectedCategoryId = 'all';
  String _searchQuery = '';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  Set<String> _bookmarkedIds = {};

  late Future<NewsFetchResult> _newsFuture;

  @override
  void initState() {
    super.initState();
    _newsFuture = _loadNews();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final items = await _bookmarkStore.load();
    if (!mounted) return;
    setState(() => _bookmarkedIds = items.map((e) => e.id).toSet());
  }

  Future<void> _toggleBookmark(Article article) async {
    await _bookmarkStore.toggle(article);
    await _loadBookmarks();
  }

  Future<NewsFetchResult> _loadNews() {
    return _newsService.fetchNews(
      regionId: _selectedRegionId,
      categoryId: _selectedCategoryId,
    );
  }

  void _refresh() {
    setState(() {
      _newsFuture = _loadNews();
    });
  }

  List<Article> _applySearch(List<Article> articles) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return articles;
    return articles.where((a) {
      return a.title.toLowerCase().contains(query) ||
          a.summary.toLowerCase().contains(query) ||
          a.content.toLowerCase().contains(query) ||
          a.sourceName.toLowerCase().contains(query);
    }).toList();
  }



  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search news...',
                  border: InputBorder.none,
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  AppLogo(size: 34),
                  SizedBox(width: 10),
                  Text('Globe Radio News'),
                ],
              ),
        actions: [
          IconButton(
            tooltip: _isSearching ? 'Close search' : 'Search',
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _searchQuery = '';
                  _searchController.clear();
                }
                _isSearching = !_isSearching;
              });
            },
          ),
          IconButton(
            tooltip: 'Saved stories',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SavedScreen()),
              );
              _loadBookmarks();
            },
          ),
          IconButton(
            tooltip: 'Admin workspace',
            icon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.radio, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Globe News Inc.',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Nigeria • Africa • International news',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: regions.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final region = regions[index];
                final selected = region.id == _selectedRegionId;
                return ChoiceChip(
                  label: Text(region.name),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedRegionId = region.id;
                      _newsFuture = _loadNews();
                    });
                  },
                );
              },
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = category.id == _selectedCategoryId;
                return ChoiceChip(
                  label: Text(category.name),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategoryId = category.id;
                      _newsFuture = _loadNews();
                    });
                  },
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<NewsFetchResult>(
              future: _newsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 48),
                          const SizedBox(height: 12),
                          const Text('Could not load news.'),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: _refresh,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final result = snapshot.data!;
                final articles = _applySearch(result.articles);
                final bannerMessage = result.message;

                if (articles.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.newspaper_outlined,
                            size: 56,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text('No stories found', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(
                            'Try a different region/category or search term.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: articles.length + (bannerMessage != null ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (bannerMessage != null && index == 0) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (result.isCached
                                    ? theme.colorScheme.secondaryContainer
                                    : theme.colorScheme.tertiaryContainer)
                                .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: theme.colorScheme.outlineVariant),
                          ),
                          child: Text(
                            bannerMessage,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      );
                    }

                    final article = articles[bannerMessage != null ? index - 1 : index];
                    return ArticleCard(
                      article: article,
                      isBookmarked: _bookmarkedIds.contains(article.id),
                      onBookmarkTap: () => _toggleBookmark(article),
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ArticleDetailScreen(article: article)),
                        );
                        _loadBookmarks();
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
