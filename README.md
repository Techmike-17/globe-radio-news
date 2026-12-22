# Globe Radio News

Flutter news app for Globe Radio with region-based news (Nigeria, Africa, International), categories (including Pan-Africanist), bookmarks, and a local mock admin workspace.

## News sources
- **Primary:** public RSS feeds (no API key) — Premium Times, Vanguard Nigeria, Daily Post Nigeria, Channels TV, BBC Africa, Africanews, France 24 Africa, Al Jazeera, BBC World, France 24 World.
- **Secondary:** GNews API free tier (used when RSS has too few results).
- **Offline/fallback:** local cache + clearly labeled demo/sample stories.

## Important: Android internet permission
`android/app/src/main/AndroidManifest.xml` includes:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```
Without this permission, live RSS/GNews requests fail and the app falls back to demo stories.

## Running / building with GNews key
The GNews API key is NOT stored in source code. Pass it at run/build time:

```powershell
flutter run --dart-define=GNEWS_API_KEY=YOUR_GNEWS_KEY
flutter build apk --dart-define=GNEWS_API_KEY=YOUR_GNEWS_KEY
```

If you skip `--dart-define`, RSS feeds still work; GNews is simply disabled.

APK output:
`build/app/outputs/flutter-apk/app-release.apk`

## Admin workspace (mock, no login yet)
Open the admin icon on the home screen to test the 3 roles:
- **Managing Supervisor:** review, approve/send back, approve translations, publish, request translation.
- **Editor:** create/edit drafts, publish directly, source link required for external/aggregated stories.
- **Translator:** translate into Hausa/Igbo/Yoruba/Swahili and submit to Translation Review.

Drafts are stored locally (`shared_preferences`) for now.

## Tests
```powershell
flutter test
```
