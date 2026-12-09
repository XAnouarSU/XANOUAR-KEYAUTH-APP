# XANOUAR KeyAuth (Flutter Android admin app)

Native Android admin client for the `WEBSITE-AUTH-API-SRC` dashboard.

## Setup
1. Edit `lib/config/api_config.dart` and set `baseUrl` to your deployed dashboard (https).
2. Make sure `android/app/src/main/AndroidManifest.xml` has
   `<uses-permission android:name="android.permission.INTERNET"/>`.
3. `flutter pub get && flutter run` (or `flutter build apk --release`).

## Notes
- Auth: `POST /api/admin/login` sets an HttpOnly cookie; the app stores the cookie
  value (`ApiConfig.sessionCookieName`) and re-sends it as a `Cookie` header.
- Writes send an `Origin` header equal to `baseUrl` (the backend enforces same-origin).
- Fonts Manrope / DM Mono are referenced but not bundled; add them under `fonts:` in
  `pubspec.yaml` if you want the exact web look, otherwise the system font is used.
