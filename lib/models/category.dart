class NewsCategory {
  final String id;
  final String name;

  const NewsCategory({required this.id, required this.name});
}

const categories = <NewsCategory>[
  NewsCategory(id: 'all', name: 'All'),
  NewsCategory(id: 'politics', name: 'Politics'),
  NewsCategory(id: 'economics', name: 'Economics'),
  NewsCategory(id: 'sports', name: 'Sports'),
  NewsCategory(id: 'pan_african', name: 'Pan-Africanist'),
  NewsCategory(id: 'entertainment', name: 'Entertainment'),
  NewsCategory(id: 'local', name: 'Local'),
];
