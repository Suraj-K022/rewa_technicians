# Rewa Local Technician Directory (`rewa_technicians`)

Offline-first bilingual (English & Hindi) Flutter Android app for finding local technicians (Electricians, Plumbers, AC & Cooler, Carpenters, Mechanics, Water Tankers) in **Rewa, Madhya Pradesh**.

## Key Features
- **Zero Login / Guest-Only**: Instant access to technician contacts without account creation.
- **Offline-First 24h Cache & Sync Status**: Fetches active technicians from Cloud Firestore, caches locally via `SharedPreferences`, shows an offline mode banner when serving cached fallback data, and displays last-synced time in Settings.
- **Bilingual UI (EN / हिंदी) & Dark Mode**: Live language toggle and Light/Dark theme toggle persisted locally, paired with bundled offline `PlusJakartaSans` and `NotoSansDevanagari` fonts.
- **Discovery & Personalization**: Search by name/skill/area, filter by Verified, Saved Favorites, Service Category, and Rewa localities, view live category counts, and access a **Recently Viewed** strip on Home.
- **1-Tap Actions**: Direct Call (`tel:`), WhatsApp (`wa.me`), 1-tap phone copy, Contact/App Sharing (`share_plus`), and Listing Removal Reports.
- **Technician Registration**: Declarative form powered by `reactive_forms` with WhatsApp quick-registration fallback and a 2/day anti-spam cap in release builds.
- **Push Notifications & Deep Linking**: Topic broadcasts (`rewa_updates`), personal approval notifications on publish, and deep links (`rewatech://...` and `https://suraj-k022.github.io/rewa_technicians/...`).
- **Release & Observability**: Firebase App Check (Play Integrity), Firebase Crashlytics, Firebase Analytics (`AppAnalytics`), Play Store flexible In-App Updates, custom launcher icon, native Android 12+ splash screen, and `logger` console diagnostics.

## Tech Stack
- **State & Routing**: `provider` (`ChangeNotifierProvider`), `auto_route`
- **Models**: `freezed` + `json_serializable`
- **Forms & UI**: `reactive_forms`, `flutter_screenutil`, `fluttertoast`, Material 3 (`AppTheme`), `flutter_launcher_icons`, `flutter_native_splash`
- **Backend & Links**: `firebase_core`, `cloud_firestore`, `firebase_app_check`, `firebase_crashlytics`, `firebase_analytics`, `firebase_messaging`, `app_links`

## Project Structure
```text
lib/
├── main.dart
├── firebase_options.dart
├── core/
│   ├── constants/rewa_data.dart
│   ├── router/app_router.dart (+ .gr.dart)
│   ├── theme/app_theme.dart
│   └── utils/
│       ├── app_analytics.dart
│       ├── app_logger.dart
│       ├── app_toast.dart
│       ├── deep_link_handler.dart
│       ├── launch_helper.dart
│       └── notification_service.dart
├── data/
│   ├── models/ (technician.dart, submission.dart + .freezed/.g)
│   └── repositories/technician_repo.dart
└── presentation/
    ├── providers/directory_provider.dart
    ├── screens/ (home, technician_list, technician_detail, add_technician, settings)
    └── widgets/ (service_category_card, technician_card, empty_state_view, info_row_tile)
docs/
├── privacy_policy.html
└── terms_and_conditions.html
scripts/
└── approve_sync.js   # Publishes "approved" submissions & sends approval + topic notifications
firestore.rules       # Firestore security rules
AGENTS.md             # AI agent project map & rules (plus CLAUDE.md and .cursor/rules/project.mdc)
```

## Setup & Commands
1. **Install dependencies & run**:
   ```powershell
   flutter pub get
   flutter run
   ```
2. **Analyze & test**:
   ```powershell
   flutter analyze
   flutter test
   ```
3. **Model codegen** (scoped via `build.yaml`):
   ```powershell
   dart run build_runner build --delete-conflicting-outputs --build-filter="lib/data/models/*.dart"
   ```
4. **Deploy Firestore security rules**:
   ```powershell
   firebase deploy --only firestore:rules
   ```
5. **Publish approved submissions & notify users**:
   - Save your Firebase service account JSON as `scripts/serviceAccountKey.json` (git-ignored).
   - Mark submissions `status: "approved"` in Firestore, then run:
     ```powershell
     node scripts/approve_sync.js
     ```

## Play Store Release Checklist
- Enable GitHub Pages (`main` → `/docs`) for `privacy_policy.html` and `terms_and_conditions.html`.
- Enable **App Check enforcement** for Cloud Firestore in Firebase Console.
- Configure Android release signing (`key.jks` + `key.properties`) and build:
  `flutter build appbundle --release`
- Run Closed Testing with at least 12 testers opted-in for 14 continuous days.
