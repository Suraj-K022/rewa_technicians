# Rewa Local Technician Directory (`rewa_technicians`)

Offline-first bilingual (English & Hindi) Flutter Android app for finding local technicians (Electricians, Plumbers, AC & Cooler, Carpenters, Mechanics, Water Tankers) in **Rewa, Madhya Pradesh**.

## Key Features
- **Zero Login / Guest-Only**: Instant access to technician contacts without account creation.
- **Offline-First 24h Cache**: Fetches active technicians from Cloud Firestore and caches locally via `SharedPreferences` for 24 hours.
- **Bilingual UI (EN / हिंदी)**: Live language toggle persisted locally, paired with bundled offline `PlusJakartaSans` and `NotoSansDevanagari` fonts.
- **Filtering & Saved Contacts**: Search by name/skill/area, filter by Verified, Saved Favorites, Service Category, and Rewa localities.
- **1-Tap Actions**: Direct Call (`tel:`), WhatsApp (`wa.me`), Contact/App Sharing (`share_plus`), and Listing Removal Reports.
- **Technician Registration**: Declarative form powered by `reactive_forms` with WhatsApp quick-registration fallback and a 2/day anti-spam cap in release builds.
- **Release & Observability**: Firebase App Check (Play Integrity), Firebase Crashlytics, Play Store flexible In-App Updates, and `logger` console diagnostics.

## Tech Stack
- **State Management**: `provider` (`ChangeNotifierProvider`)
- **Routing**: `auto_route` (`app_router.dart`)
- **Models**: `freezed` + `json_serializable`
- **Forms & UI**: `reactive_forms`, `flutter_screenutil`, `fluttertoast`, Material 3 (`AppTheme`)
- **Backend**: `firebase_core`, `cloud_firestore`, `firebase_app_check`, `firebase_crashlytics`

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
│       ├── app_logger.dart
│       ├── app_toast.dart
│       └── launch_helper.dart
├── data/
│   ├── models/ (technician.dart, submission.dart + .freezed/.g)
│   └── repositories/technician_repo.dart
└── presentation/
    ├── providers/directory_provider.dart
    ├── screens/ (home, technician_list, technician_detail, add_technician, settings)
    └── widgets/ (service_category_card, technician_card, empty_state_view, info_row_tile)
scripts/
└── approve_sync.js   # Local admin script to publish "approved" submissions to technicians
firestore.rules       # Firestore security rules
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
3. **Deploy Firestore security rules**:
   ```powershell
   firebase deploy --only firestore:rules
   ```
4. **Publish approved submissions (optional local admin script)**:
   - Save your Firebase service account JSON as `scripts/serviceAccountKey.json` (git-ignored).
   - Mark submissions `status: "approved"` in Firestore, then run:
     ```powershell
     node scripts/approve_sync.js
     ```

## Before Play Store Release
- Update `adminWhatsApp` and `privacyPolicyUrl` in `lib/core/constants/rewa_data.dart`.
- *(Optional)* Place a `1024x1024` icon at `assets/icon/app_icon.png` and run `dart run flutter_launcher_icons`.
- Build release bundle: `flutter build appbundle --release`.
