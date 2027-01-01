# Rewa Local Technician Directory (`rewa_technicians`)

Offline-first, bilingual (**English & हिंदी**) Flutter Android application for discovering and contacting verified local technicians in **Rewa, Madhya Pradesh** — Electricians, Plumbers, AC & Cooler Mechanics, Carpenters, Tractor & Auto Mechanics, and Water Tankers.

## Live Links & Sharing
- **App Landing Page (Share in WhatsApp / Ads)**: https://suraj-k022.github.io/rewa_technicians/
- **Technician Registration Form (Google Form)**: https://docs.google.com/forms/d/e/1FAIpQLSeBg67C3jZm5cutIYEHXX17196gVfAmf0YpHSkMes26WjPP-g/viewform
- **Latest Release (APK & AAB)**: https://github.com/Suraj-K022/rewa_technicians/releases/latest
- **Privacy Policy**: https://suraj-k022.github.io/rewa_technicians/privacy_policy.html
- **Terms & Conditions**: https://suraj-k022.github.io/rewa_technicians/terms_and_conditions.html

---

## Features Implemented

### User Experience & UI
- **Zero Login / Guest-Only**: Instant access to all contacts without account creation.
- **Bilingual UI (EN / हिंदी)**: Live language toggle persisted in `SharedPreferences`, with bundled offline `PlusJakartaSans` and `NotoSansDevanagari` fonts.
- **Light & Dark Mode**: Persisted in-app Dark Mode toggle in Settings (`AppTheme.lightTheme` & `AppTheme.darkTheme`).
- **Responsive Design**: Adaptive sizing across screen sizes using `flutter_screenutil` (`360x800` design baseline) and `SafeArea` edge-to-edge support.
- **Discovery & Filtering**:
  - Curved hero header with a bottom-sheet **Rewa Locality Picker** and floating search bar (1-tap clear).
  - Live technician counts per service category on Home.
  - Inline filter bar on the List screen: **Active Category**, **Verified Only**, **Saved Favorites**, and **Locality** chips, plus pull-to-refresh and animated skeleton loading.
  - **Recently Viewed** horizontal strip on Home (persists last 5 opened profiles).
- **1-Tap Contact Actions**: Direct Call (`tel:`), WhatsApp (`wa.me`), 1-tap phone copy, native share sheet (`share_plus`), and **Report / Request Removal** dialog.
- **Branding**: Custom **Rewa Technicians** launcher icon (`flutter_launcher_icons`) and native Android 12+ splash screen (`flutter_native_splash`).

### Offline-First, Registration & Notifications
- **24-Hour Cache & Offline Mode**: Caches active `technicians` locally via `SharedPreferences`, displays an **Offline mode** banner when falling back to cache, and shows **Last synced** time in Settings.
- **Technician Registration**: Declarative form built with `reactive_forms` (+ WhatsApp quick-register fallback), explicit public-display consent, and a 2/day anti-spam cap in release builds.
- **Push Notifications & Deep Linking**:
  - Automatic subscription to the `rewa_updates` FCM topic (`firebase_messaging`).
  - Foreground toast alerts (`fluttertoast`) and notification tap routing (`rewatech://...` & `https://suraj-k022.github.io/rewa_technicians/...` via `app_links`).
- **Observability & Release Stability**: `firebase_analytics` (`AppAnalytics`), `firebase_crashlytics`, `firebase_app_check` (Play Integrity), `in_app_update`, and `logger` (`AppLogger`).

---

## How the App & Moderation Flow Works

1. **Browsing & Contacting**:
   - App loads `technicians` where `isActive == true` from Firestore (or the 24h local cache).
   - Users filter by locality, service, verified status, favorites, or dual-script (`searchKeywords`) search, then tap **Call** or **WhatsApp**.
2. **Technician Submission & Approval**:
   - A technician submits their profile via **List Your Service** → saved to Firestore `submissions` with `status: "pending"` (along with their device `fcmToken` if available).
   - Admin verifies the phone number and changes `status` to `"approved"` in Firebase Console.
   - Admin runs `node scripts/approve_sync.js`, which:
     1. Copies approved entries into `technicians` (`isActive: true`, `isVerified: true`, auto-generated `searchKeywords`).
     2. Marks the submission `status: "published"`.
     3. Sends a **personal approval push notification** to the submitter (via `fcmToken`).
     4. Broadcasts a **topic notification** (`rewa_updates`) to all users.
3. **Reporting / Removal**:
   - Tapping **Report** on any profile creates a document in `reports` for admin review.

---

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
docs/                         # GitHub Pages legal pages
├── privacy_policy.html
└── terms_and_conditions.html
scripts/                      # Local Firebase Admin tools
├── approve_sync.js           # Publishes "approved" submissions & sends push notifications
├── import_technicians.js     # Bulk-imports technicians from JSON
└── technicians_sample.json
.github/workflows/
├── ci.yml                    # Runs flutter analyze & flutter test on main pushes/PRs
└── release.yml               # Builds & publishes signed APK + AAB on v* tags
firestore.rules
AGENTS.md                     # AI agent project map & rules (plus CLAUDE.md, .cursor/rules/)
```

---

## Complete Project Setup

### 1. Prerequisites
- **Flutter SDK** (`>=3.4.0` Dart SDK) & **Android Studio / SDK** (Java 17)
- **Node.js LTS** (for `firebase-tools` and `scripts/`)
- **Firebase Project** (Spark free plan, Firestore in `asia-south1`)

### 2. Clone & Configure Firebase
```powershell
git clone https://github.com/Suraj-K022/rewa_technicians.git
cd rewa_technicians
flutter pub get

# Connect Firebase (Android) & deploy Firestore rules
firebase login
flutterfire configure --project=rewa-technicians --platforms=android --yes
firebase deploy --only firestore:rules
```
- Update `adminWhatsApp` in `lib/core/constants/rewa_data.dart` (`91XXXXXXXXXX`).
- Enable **Crashlytics**, **Google Analytics**, and **App Check (Play Integrity)** in Firebase Console.

### 3. Run, Analyze & Test
```powershell
flutter run
flutter analyze
flutter test
```
*(Model codegen is scoped in `build.yaml`: `dart run build_runner build --delete-conflicting-outputs --build-filter="lib/data/models/*.dart"`.)*

### 4. Admin Scripts Setup (`scripts/`)
```powershell
cd scripts
npm install
```
1. Download your Firebase service account key (**Firebase Console → Project settings → Service accounts → Generate new private key**) and save it as `scripts/serviceAccountKey.json` (git-ignored).
2. Publish approved submissions: `node scripts/approve_sync.js`
3. Bulk import technicians: `node scripts/import_technicians.js technicians_sample.json`

### 5. Android Release Signing & CI/CD
- **Local Release Builds**:
  1. Generate upload keystore:
     `keytool -genkey -v -keystore "$env:USERPROFILE\upload-keystore.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
  2. Create `android/key.properties` (git-ignored) with `storePassword`, `keyPassword`, `keyAlias=upload`, and `storeFile`.
  3. Build: `flutter build apk --release` or `flutter build appbundle --release`.
- **Automated GitHub Releases (`release.yml`)**:
  - Add repository secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`) under **Settings → Secrets and variables → Actions**.
  - Push a `v*` tag (`git tag v1.0.3 && git push origin v1.0.3`) to automatically build and publish `app-release.apk` and `app-release.aab`.
- **Legal Pages**: Enable GitHub Pages (`main` → `/docs`) for `privacy_policy.html` and `terms_and_conditions.html`.
