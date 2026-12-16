import '../models/article.dart';

/// DEMO ONLY: These are fictional placeholder stories (not real news).
/// Replace with real newsroom content or a configured news API.
final sampleArticles = <Article>[
  Article(
    id: 'ng-1',
    title: 'Lagos State Launches New Urban Transport Initiative',
    summary:
        'A demo story showing how Nigerian local news would appear in the app.',
    content:
        'This is sample/demo content (not real news).\n\n'
        'In a real deployment, this article would come from your newsroom CMS or a verified news source. '
        'It could cover transport updates, government announcements, and community impact across Lagos.',
    categoryId: 'politics',
    regionId: 'nigeria',
    author: 'Globe Radio Newsroom (Demo)',
    publishedAt: DateTime(2026, 12, 15, 9, 30),
    imageUrl:
        'https://images.unsplash.com/photo-1577948000111-9c970dfe3743?auto=format&fit=crop&w=1200&q=80',
    sourceName: 'Demo (Sample)',
    isSample: true,
  ),
  Article(
    id: 'ng-2',
    title: 'Naira Watch: Markets React to Weekly Economic Outlook',
    summary:
        'Demo business/economics headline for Nigeria-focused coverage.',
    content:
        'This is sample/demo content (not real news).\n\n'
        'Use this section for verified market updates, CBN policy news, inflation reports, and business analysis relevant to Nigeria.',
    categoryId: 'economics',
    regionId: 'nigeria',
    author: 'Globe Radio Newsroom (Demo)',
    publishedAt: DateTime(2026, 12, 15, 8, 10),
    imageUrl:
        'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?auto=format&fit=crop&w=1200&q=80',
    sourceName: 'Demo (Sample)',
    isSample: true,
  ),
  Article(
    id: 'ng-3',
    title: 'Super Eagles Training Camp Opens Ahead of Qualifier',
    summary:
        'Demo sports story for Nigerian football coverage.',
    content:
        'This is sample/demo content (not real news).\n\n'
        'A real story here would include squad updates, match previews, interviews, and live radio highlights from Globe Radio.',
    categoryId: 'sports',
    regionId: 'nigeria',
    author: 'Globe Radio Sports Desk (Demo)',
    publishedAt: DateTime(2026, 12, 14, 18, 45),
    imageUrl:
        'https://images.unsplash.com/photo-1522778119026-d647f0596c20?auto=format&fit=crop&w=1200&q=80',
    sourceName: 'Demo (Sample)',
    isSample: true,
  ),
  Article(
    id: 'af-1',
    title: 'African Tech Hubs Report Growth in Startup Funding',
    summary:
        'Demo Africa-wide business/technology headline.',
    content:
        'This is sample/demo content (not real news).\n\n'
        'This slot can carry verified African innovation, startup, and economy stories from trusted sources or your own correspondents.',
    categoryId: 'economics',
    regionId: 'africa',
    author: 'Globe Radio Africa Desk (Demo)',
    publishedAt: DateTime(2026, 12, 14, 12, 00),
    imageUrl:
        'https://images.unsplash.com/photo-1529107386315-e1a2ed48a620?auto=format&fit=crop&w=1200&q=80',
    sourceName: 'Demo (Sample)',
    isSample: true,
  ),
  Article(
    id: 'af-2',
    title: 'Continental Tournament Draw Sets Up Exciting Matchups',
    summary:
        'Demo African sports headline for regional coverage.',
    content:
        'This is sample/demo content (not real news).\n\n'
        'A real story here would report on confirmed fixtures, team reactions, and tournament schedules across Africa.',
    categoryId: 'sports',
    regionId: 'africa',
    author: 'Globe Radio Africa Desk (Demo)',
    publishedAt: DateTime(2026, 12, 13, 16, 20),
    imageUrl:
        'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?auto=format&fit=crop&w=1200&q=80',
    sourceName: 'Demo (Sample)',
    isSample: true,
  ),
  Article(
    id: 'int-1',
    title: 'Global Leaders Meet to Discuss Climate and Energy Policy',
    summary:
        'Demo international politics headline.',
    content:
        'This is sample/demo content (not real news).\n\n'
        'In production, this feed can show verified international headlines from a trusted news API or your editorial team, with source attribution.',
    categoryId: 'politics',
    regionId: 'international',
    author: 'Globe Radio World Desk (Demo)',
    publishedAt: DateTime(2026, 12, 15, 7, 00),
    imageUrl:
        'https://images.unsplash.com/photo-1523995462485-3d171b5c8fa9?auto=format&fit=crop&w=1200&q=80',
    sourceName: 'Demo (Sample)',
    isSample: true,
  ),
  Article(
    id: 'int-2',
    title: 'International Markets Mixed as Investors Weigh New Data',
    summary:
        'Demo international economics headline.',
    content:
        'This is sample/demo content (not real news).\n\n'
        'This section can be powered by a free-tier news API for international business updates, with links back to original sources.',
    categoryId: 'economics',
    regionId: 'international',
    author: 'Globe Radio World Desk (Demo)',
    publishedAt: DateTime(2026, 12, 14, 14, 35),
    imageUrl:
        'https://images.unsplash.com/photo-1526304640581-d334cdbbf45e?auto=format&fit=crop&w=1200&q=80',
    sourceName: 'Demo (Sample)',
    isSample: true,
  ),
  Article(
    id: 'ng-4',
    title: 'Community Voices: Local Residents Call for Better Health Access',
    summary:
        'Demo local/community story for Nigeria.',
    content:
        'This is sample/demo content (not real news).\n\n'
        'This can represent local radio stories gathered by Globe Radio reporters and published through the admin/editor workflow.',
    categoryId: 'local',
    regionId: 'nigeria',
    author: 'Globe Radio Newsroom (Demo)',
    publishedAt: DateTime(2026, 12, 13, 10, 05),
    imageUrl:
        'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?auto=format&fit=crop&w=1200&q=80',
    sourceName: 'Demo (Sample)',
    isSample: true,
  ),
];
