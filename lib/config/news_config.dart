/// Free-tier friendly configuration.
///
/// Recommended free options (pick one):
/// - GNews (free tier): https://gnews.io/
/// - NewsData.io (free tier): https://newsdata.io/
///
/// For a real radio station, use your own backend/CMS as the main source and
/// optionally merge external headlines with source attribution.
class NewsConfig {
  /// Do NOT hardcode your real API key in source control.
  /// Pass it at run/build time:
  /// flutter run --dart-define=GNEWS_API_KEY=YOUR_KEY
  /// flutter build apk --dart-define=GNEWS_API_KEY=YOUR_KEY
  static const String gnewsApiKey = String.fromEnvironment('GNEWS_API_KEY', defaultValue: '');

  /// Base URL for GNews API.
  static const String gnewsBaseUrl = 'https://gnews.io/api/v4';
}
