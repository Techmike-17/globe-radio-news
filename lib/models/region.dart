class NewsRegion {
  final String id;
  final String name;

  const NewsRegion({required this.id, required this.name});
}

const regions = <NewsRegion>[
  NewsRegion(id: 'all', name: 'All Regions'),
  NewsRegion(id: 'nigeria', name: 'Nigeria'),
  NewsRegion(id: 'africa', name: 'Africa'),
  NewsRegion(id: 'international', name: 'International'),
];
