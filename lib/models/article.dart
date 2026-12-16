class Article {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String categoryId;
  final String regionId; // nigeria, africa, international
  final String author;
  final DateTime publishedAt;
  final String imageUrl;
  final String sourceName;
  final String? sourceUrl;
  final bool isSample;

  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.categoryId,
    required this.regionId,
    required this.author,
    required this.publishedAt,
    required this.imageUrl,
    this.sourceName = 'Globe Radio News',
    this.sourceUrl,
    this.isSample = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'content': content,
      'categoryId': categoryId,
      'regionId': regionId,
      'author': author,
      'publishedAt': publishedAt.toIso8601String(),
      'imageUrl': imageUrl,
      'sourceName': sourceName,
      'sourceUrl': sourceUrl,
      'isSample': isSample,
    };
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      summary: (json['summary'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      categoryId: (json['categoryId'] ?? 'general').toString(),
      regionId: (json['regionId'] ?? 'international').toString(),
      author: (json['author'] ?? 'Unknown').toString(),
      publishedAt:
          DateTime.tryParse((json['publishedAt'] ?? '').toString()) ??
          DateTime.now(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      sourceName: (json['sourceName'] ?? 'News Source').toString(),
      sourceUrl: json['sourceUrl']?.toString(),
      isSample: json['isSample'] == true,
    );
  }
}
