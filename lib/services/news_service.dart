import 'dart:convert';

import 'package:dart_rss/dart_rss.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/news_config.dart';
import '../data/sample_news.dart';
import '../models/article.dart';

class NewsFetchResult {
  final List<Article> articles;
  final String source; // 'rss', 'gnews', 'mixed', 'cache', 'sample'
  final String? message;

  const NewsFetchResult({
    required this.articles,
    required this.source,
    this.message,
  });

  bool get isCached => source == 'cache';
  bool get isSample => source == 'sample';
}

class _RssSource {
  final String name;
  final String url;
  final String regionId; // nigeria, africa, international
  const _RssSource({required this.name, required this.url, required this.regionId});
}

class NewsService {
  const NewsService();

  static const _cachePrefix = 'news_cache_v2_';
  static const _cacheMetaPrefix = 'news_cache_meta_v2_';

  // Free RSS sources (no API key). Primary sources.
  static const List<_RssSource> _rssSources = [
    _RssSource(
      name: 'Premium Times',
      url: 'https://www.premiumtimesng.com/feed',
      regionId: 'nigeria',
    ),
    _RssSource(
      name: 'Vanguard Nigeria',
      url: 'https://www.vanguardngr.com/feed/',
      regionId: 'nigeria',
    ),
    _RssSource(
      name: 'Daily Post Nigeria',
      url: 'https://dailypost.ng/feed/',
      regionId: 'nigeria',
    ),
    _RssSource(
      name: 'Channels TV',
      url: 'https://www.channelstv.com/feed/',
      regionId: 'nigeria',
    ),
    _RssSource(
      name: 'BBC Africa',
      url: 'https://feeds.bbci.co.uk/news/world/africa/rss.xml',
      regionId: 'africa',
    ),
    _RssSource(
      name: 'Africanews',
      url: 'https://www.africanews.com/feed/',
      regionId: 'africa',
    ),
    _RssSource(
      name: 'France 24 Africa',
      url: 'https://www.france24.com/en/africa/rss',
      regionId: 'africa',
    ),
    _RssSource(
      name: 'Al Jazeera',
      url: 'https://www.aljazeera.com/xml/rss/all.xml',
      regionId: 'international',
    ),
    _RssSource(
      name: 'BBC World',
      url: 'https://feeds.bbci.co.uk/news/world/rss.xml',
      regionId: 'international',
    ),
    _RssSource(
      name: 'France 24 World',
      url: 'https://www.france24.com/en/world/rss',
      regionId: 'international',
    ),
  ];

  /// Fetches news with free-tier-friendly strategy:
  /// 1. RSS feeds (primary, free/no key)
  /// 2. GNews (secondary fallback if configured)
  /// 3. Cache (when API/feed fails or quota reached)
  /// 4. Demo/sample data
  Future<NewsFetchResult> fetchNews({
    required String regionId,
    required String categoryId,
  }) async {
    try {
      final rssArticles = await _fetchFromRss(regionId: regionId, categoryId: categoryId);
      var combined = List<Article>.from(rssArticles);
      var usedGNews = false;

      // Fallback/augment with GNews if we have few results and key is configured.
      if (combined.length < 5 && NewsConfig.gnewsApiKey.trim().isNotEmpty) {
        final gnews = await _fetchFromGNews(regionId: regionId, categoryId: categoryId);
        if (gnews.isNotEmpty) {
          combined = _dedupe([...combined, ...gnews]);
          usedGNews = true;
        }
      }

      if (combined.isNotEmpty) {
        combined.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
        await _saveCache(regionId, categoryId, combined);
        final source = usedGNews && rssArticles.isNotEmpty
            ? 'mixed'
            : (usedGNews ? 'gnews' : 'rss');
        final message = source == 'mixed'
            ? 'Live headlines from RSS sources + GNews (cached for reuse).'
            : (source == 'gnews'
                ? 'Live headlines from GNews (cached for reuse).'
                : 'Live headlines from RSS sources (cached for reuse).');
        return NewsFetchResult(articles: combined, source: source, message: message);
      }

      // No live results -> cache fallback
      final cached = await _readCache(regionId, categoryId);
      if (cached.isNotEmpty) {
        return NewsFetchResult(
          articles: cached,
          source: 'cache',
          message: 'Could not refresh live feeds. Showing saved news.',
        );
      }
      final anyCached = await _readAnyCache();
      if (anyCached.isNotEmpty) {
        return NewsFetchResult(
          articles: anyCached,
          source: 'cache',
          message: 'Showing saved news (live feeds unavailable).',
        );
      }

      return NewsFetchResult(
        articles: _filterSample(regionId: regionId, categoryId: categoryId),
        source: 'sample',
        message: 'Live feeds unavailable. Showing demo stories.',
      );
    } catch (_) {
      final cached = await _readCache(regionId, categoryId);
      if (cached.isNotEmpty) {
        return NewsFetchResult(
          articles: cached,
          source: 'cache',
          message: 'Network error. Showing saved news.',
        );
      }
      final anyCached = await _readAnyCache();
      if (anyCached.isNotEmpty) {
        return NewsFetchResult(
          articles: anyCached,
          source: 'cache',
          message: 'Showing saved news.',
        );
      }
      return NewsFetchResult(
        articles: _filterSample(regionId: regionId, categoryId: categoryId),
        source: 'sample',
        message: 'Network error. Showing demo stories.',
      );
    }
  }

  Future<List<Article>> _fetchFromRss({
    required String regionId,
    required String categoryId,
  }) async {
    final sources = _selectRssSources(regionId);
    final results = <Article>[];

    for (final source in sources) {
      try {
        final response = await http.get(Uri.parse(source.url)).timeout(const Duration(seconds: 10));
        if (response.statusCode != 200) continue;
        final feed = RssFeed.parse(response.body);
        for (final item in feed.items.take(12)) {
          final title = (item.title ?? '').trim();
          final link = (item.link ?? '').trim();
          if (title.isEmpty && link.isEmpty) continue;
          final description = _cleanHtml(item.description ?? item.content?.value ?? '');
          final content = _cleanHtml(item.content?.value ?? item.description ?? '');
          final pubDate = _parseRssDate(item.pubDate);
          final imageUrl = _extractRssImage(item);
          final mappedCategory = _inferCategory('$title $description', fallback: categoryId);

          final article = Article(
            id: link.isNotEmpty ? link : '${source.name}-$title',
            title: title.isEmpty ? 'Untitled' : title,
            summary: description.isEmpty ? content : description,
            content: content.isEmpty ? (description.isEmpty ? 'Open the source link for the full story.' : description) : content,
            categoryId: mappedCategory,
            regionId: source.regionId,
            author: item.author ?? item.dc?.creator ?? source.name,
            publishedAt: pubDate,
            imageUrl: imageUrl ??
                'https://images.unsplash.com/photo-1504711434969-e33886168f5c?auto=format&fit=crop&w=1200&q=80',
            sourceName: source.name,
            sourceUrl: link.isEmpty ? null : link,
            isSample: false,
          );
          results.add(article);
        }
      } catch (_) {
        // Ignore a single feed failure and continue.
      }
    }

    var filtered = results;
    if (categoryId != 'all') {
      filtered = filtered.where((a) => a.categoryId == categoryId).toList();
      // If strict category filtering removes too much, keep some relevant items by keyword.
      if (filtered.length < 3) {
        final loose = results.where((a) => _matchesCategory('${a.title} ${a.summary}', categoryId)).toList();
        filtered = _dedupe([...filtered, ...loose]);
      }
    }

    // Sort newest first and cap to keep UI light.
    filtered.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return _dedupe(filtered).take(20).toList();
  }

  List<_RssSource> _selectRssSources(String regionId) {
    if (regionId == 'nigeria') {
      return _rssSources.where((s) => s.regionId == 'nigeria').toList();
    }
    if (regionId == 'africa') {
      return _rssSources.where((s) => s.regionId == 'africa' || s.name == 'Al Jazeera').toList();
    }
    if (regionId == 'international') {
      return _rssSources.where((s) => s.regionId == 'international').toList();
    }
    // all: pick a balanced mix across the three regions
    return const [
      _RssSource(name: 'Premium Times', url: 'https://www.premiumtimesng.com/feed', regionId: 'nigeria'),
      _RssSource(name: 'Vanguard Nigeria', url: 'https://www.vanguardngr.com/feed/', regionId: 'nigeria'),
      _RssSource(name: 'BBC Africa', url: 'https://feeds.bbci.co.uk/news/world/africa/rss.xml', regionId: 'africa'),
      _RssSource(name: 'Africanews', url: 'https://www.africanews.com/feed/', regionId: 'africa'),
      _RssSource(name: 'Al Jazeera', url: 'https://www.aljazeera.com/xml/rss/all.xml', regionId: 'international'),
      _RssSource(name: 'BBC World', url: 'https://feeds.bbci.co.uk/news/world/rss.xml', regionId: 'international'),
    ];
  }

  Future<List<Article>> _fetchFromGNews({
    required String regionId,
    required String categoryId,
  }) async {
    try {
      final uri = _buildGNewsUri(regionId: regionId, categoryId: categoryId);
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return [];
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return _dedupe(
        (json['articles'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map((item) => _mapGNewsArticle(item, regionId, categoryId))
            .toList(),
      );
    } catch (_) {
      return [];
    }
  }

  List<Article> _dedupe(List<Article> items) {
    final seen = <String>{};
    final out = <Article>[];
    for (final a in items) {
      final key = (a.sourceUrl?.isNotEmpty == true ? a.sourceUrl! : a.title)
          .trim()
          .toLowerCase();
      if (key.isEmpty) continue;
      if (seen.add(key)) out.add(a);
    }
    return out;
  }

  Future<void> _saveCache(String regionId, String categoryId, List<Article> articles) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_cachePrefix${regionId}_$categoryId';
    final metaKey = '$_cacheMetaPrefix${regionId}_$categoryId';
    final payload = jsonEncode(articles.map((a) => a.toJson()).toList());
    await prefs.setString(key, payload);
    await prefs.setString(metaKey, DateTime.now().toIso8601String());
    await prefs.setString('${_cachePrefix}latest', payload);
    await prefs.setString('${_cacheMetaPrefix}latest', DateTime.now().toIso8601String());
  }

  Future<List<Article>> _readCache(String regionId, String categoryId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_cachePrefix${regionId}_$categoryId';
    return _decodeArticles(prefs.getString(key));
  }

  Future<List<Article>> _readAnyCache() async {
    final prefs = await SharedPreferences.getInstance();
    final latest = _decodeArticles(prefs.getString('${_cachePrefix}latest'));
    if (latest.isNotEmpty) return latest;

    final keys = prefs
        .getKeys()
        .where((k) => k.startsWith(_cachePrefix) && k != '${_cachePrefix}latest')
        .toList();
    DateTime? newestTime;
    List<Article> newest = [];
    for (final key in keys) {
      final metaKey = key.replaceFirst(_cachePrefix, _cacheMetaPrefix);
      final time = DateTime.tryParse(prefs.getString(metaKey) ?? '');
      final articles = _decodeArticles(prefs.getString(key));
      if (articles.isEmpty) continue;
      if (newestTime == null || (time != null && time.isAfter(newestTime))) {
        newestTime = time ?? newestTime;
        newest = articles;
      }
    }
    return newest;
  }

  List<Article> _decodeArticles(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.whereType<Map<String, dynamic>>().map(Article.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  List<Article> _filterSample({required String regionId, required String categoryId}) {
    var items = List<Article>.from(sampleArticles);
    if (regionId != 'all') {
      items = items.where((a) => a.regionId == regionId).toList();
    }
    if (categoryId != 'all') {
      items = items.where((a) => a.categoryId == categoryId).toList();
    }
    items.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return items;
  }

  Uri _buildGNewsUri({required String regionId, required String categoryId}) {
    final params = <String, String>{
      'apikey': NewsConfig.gnewsApiKey.trim(),
      'lang': 'en',
      'max': '10',
    };

    if (regionId == 'nigeria') {
      params['country'] = 'ng';
      params['category'] = _mapCategory(categoryId);
      return Uri.parse('${NewsConfig.gnewsBaseUrl}/top-headlines').replace(queryParameters: params);
    }

    params['q'] = _buildSearchQuery(regionId: regionId, categoryId: categoryId);
    params['sortby'] = 'publishedAt';
    return Uri.parse('${NewsConfig.gnewsBaseUrl}/search').replace(queryParameters: params);
  }

  String _buildSearchQuery({required String regionId, required String categoryId}) {
    final categoryTerm = switch (categoryId) {
      'politics' => '(politics OR government OR election)',
      'economics' => '(economy OR business OR market OR inflation)',
      'sports' => '(sports OR football OR soccer OR basketball)',
      'pan_african' => '("Pan-African" OR "Pan African" OR "African unity" OR "African liberation" OR "decolonization" OR "AU" OR "African Union")',
      'entertainment' => '(entertainment OR music OR film OR celebrity)',
      'local' => '(community OR local)',
      _ => '(news)',
    };

    final regionTerm = switch (regionId) {
      'africa' => '(Africa OR African OR Nigeria OR Kenya OR Ghana OR South Africa)',
      'international' => '(world OR international OR US OR Europe OR Asia OR Middle East)',
      _ => '(Nigeria OR Africa OR world OR international)',
    };

    return '$regionTerm AND $categoryTerm';
  }

  String _mapCategory(String categoryId) {
    switch (categoryId) {
      case 'politics':
        return 'nation';
      case 'economics':
        return 'business';
      case 'sports':
        return 'sports';
      case 'entertainment':
        return 'entertainment';
      case 'pan_african':
        return 'world';
      case 'local':
        return 'general';
      default:
        return 'general';
    }
  }

  String _inferCategory(String text, {required String fallback}) {
    if (fallback != 'all') return fallback;
    final lower = text.toLowerCase();
    if (_matchesCategory(lower, 'pan_african')) return 'pan_african';
    if (_matchesCategory(lower, 'sports')) return 'sports';
    if (_matchesCategory(lower, 'economics')) return 'economics';
    if (_matchesCategory(lower, 'politics')) return 'politics';
    if (_matchesCategory(lower, 'entertainment')) return 'entertainment';
    if (_matchesCategory(lower, 'local')) return 'local';
    return 'general';
  }

  bool _matchesCategory(String text, String categoryId) {
    final lower = text.toLowerCase();
    final keywords = switch (categoryId) {
      'politics' => ['politic', 'government', 'election', 'minister', 'president', 'parliament', 'senate'],
      'economics' => ['econom', 'business', 'market', 'inflation', 'naira', 'bank', 'finance', 'trade'],
      'sports' => ['sport', 'football', 'soccer', 'league', 'match', 'coach', 'fifa', 'afcon', 'olympic'],
      'pan_african' => ['pan-african', 'pan african', 'african unity', 'african liberation', 'decolon', 'african union', 'diaspora', 'black unity'],
      'entertainment' => ['entertain', 'music', 'film', 'movie', 'celebrity', 'artist', 'nollywood'],
      'local' => ['community', 'local', 'state', 'city', 'lagos', 'abuja'],
      _ => <String>[],
    };
    return keywords.any(lower.contains);
  }

  DateTime _parseRssDate(String? raw) {
    if (raw == null || raw.isEmpty) return DateTime.now();
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed;
    // Common RSS format: "Wed, 15 Dec 2026 09:30:00 GMT"
    try {
      // Very small fallback parser for RFC822-like dates.
      final months = {
        'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
        'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12,
      };
      final parts = raw.replaceAll(',', '').split(RegExp(r'\s+'));
      if (parts.length >= 5) {
        final day = int.tryParse(parts[1]);
        final month = months[parts[2]];
        final year = int.tryParse(parts[3]);
        final timeParts = parts[4].split(':');
        if (day != null && month != null && year != null && timeParts.length >= 2) {
          final hour = int.tryParse(timeParts[0]) ?? 0;
          final minute = int.tryParse(timeParts[1]) ?? 0;
          final second = timeParts.length > 2 ? int.tryParse(timeParts[2]) ?? 0 : 0;
          return DateTime.utc(year, month, day, hour, minute, second).toLocal();
        }
      }
    } catch (_) {}
    return DateTime.now();
  }

  String? _extractRssImage(RssItem item) {
    // Try media content/thumbnail, then enclosure.
    try {
      final mediaContent = item.media?.contents;
      if (mediaContent != null && mediaContent.isNotEmpty) {
        final url = mediaContent.first.url;
        if (url != null && url.isNotEmpty) return url;
      }
      final thumbnails = item.media?.thumbnails;
      if (thumbnails != null && thumbnails.isNotEmpty) {
        final url = thumbnails.first.url;
        if (url != null && url.isNotEmpty) return url;
      }
    } catch (_) {}

    final enclosureUrl = item.enclosure?.url;
    if (enclosureUrl != null && enclosureUrl.isNotEmpty) return enclosureUrl;
    return null;
  }

  String _cleanHtml(String input) {
    if (input.isEmpty) return '';
    var text = input.replaceAll(RegExp(r'<[^>]*>'), ' ');
    text = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return text;
  }

  Article _mapGNewsArticle(Map<String, dynamic> item, String regionId, String categoryId) {
    final source = (item['source'] as Map<String, dynamic>?) ?? {};
    final publishedAtRaw = item['publishedAt'] as String?;
    final publishedAt = DateTime.tryParse(publishedAtRaw ?? '') ?? DateTime.now();
    final url = item['url'] as String?;

    return Article(
      id: url ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: (item['title'] as String?) ?? 'Untitled',
      summary: (item['description'] as String?) ?? '',
      content: ((item['content'] as String?)?.trim().isNotEmpty == true)
          ? (item['content'] as String)
          : ((item['description'] as String?) ?? 'Open the source link for the full story.'),
      categoryId: categoryId == 'all' ? _inferCategory('${item['title'] ?? ''} ${item['description'] ?? ''}', fallback: 'all') : categoryId,
      regionId: regionId == 'all' ? 'international' : regionId,
      author: (source['name'] as String?) ?? 'News Source',
      publishedAt: publishedAt,
      imageUrl: (item['image'] as String?) ??
          'https://images.unsplash.com/photo-1504711434969-e33886168f5c?auto=format&fit=crop&w=1200&q=80',
      sourceName: (source['name'] as String?) ?? 'External Source',
      sourceUrl: url,
      isSample: false,
    );
  }
}
