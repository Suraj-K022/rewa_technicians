# AGENTS.md — Rewa Local Technician Directory (`rewa_technicians`)

Token-efficient project map and engineering rules for AI coding agents.

## Architecture (3-Layer)
- `lib/core/` — Constants (`rewa_data.dart`), AutoRoute (`router/app_router.dart` + `.gr.dart`), Material 3 light/dark theme (`theme/app_theme.dart`), logging (`utils/app_logger.dart`), toasts (`utils/app_toast.dart`), external launchers (`utils/launch_helper.dart`).
- `lib/data/` — Freezed models (`models/technician.dart`, `models/submission.dart`) and offline-first repository (`repositories/technician_repo.dart`).
- `lib/presentation/` — State (`providers/directory_provider.dart`), 5 AutoRoute screens (`screens/`), reusable widgets (`widgets/`).
- `scripts/approve_sync.js` — Local Firebase Admin script to publish `status == "approved"` submissions to `technicians` (requires git-ignored `scripts/serviceAccountKey.json`).
- `firestore.rules` — Security rules (`technicians` read-only where `isActive == true`; `submissions` & `reports` create-only).

## Key Conventions
- **Zero Login**: Guest-only app; never add auth screens or `AuthGuard`.
- **State & Persistence**: `Provider` (`DirectoryProvider`) + `SharedPreferences` (24h cache, Saved Favorites, Recently Viewed max 5, Hindi toggle, Dark Mode toggle).
- **UI & Sizing**: Use `flutter_screenutil` (`.w`, `.h`, `.r`, `.sp`, designSize `360x800`), `AppTheme.cardShadow(context)`, and bundled offline fonts (`PlusJakartaSans` + `NotoSansDevanagari`). Keep all user-facing strings bilingual (`isHindi ? ... : ...`).
- **Theming**: Use `ThemeContextX` (`context.theme`, `context.colorScheme`, `context.textTheme`, `context.isDark` from `lib/core/theme/app_theme.dart`) or named local variables (`final theme = Theme.of(context);`, `final sheetTheme = Theme.of(sheetContext);`) instead of repeating `Theme.of(context)` inline. Use `AppTheme.amberTextColor(context)` for theme-aware amber labels/icons and keep light/dark overrides centralized in `AppTheme`.
- **Forms & Feedback**: Use `reactive_forms` (`^17.0.1`) for registration (`add_technician_screen.dart`), `AppToast` (`fluttertoast`) instead of `SnackBar`, and `AppLogger` (`logger`) for diagnostics.
- **Imports**: Keep `package:flutter/material.dart` across app files (matches `reactive_forms: ^17.0.1`).

## Codegen & Verification
- `build.yaml` scopes `freezed` and `json_serializable` to `lib/data/models/*.dart` (do not remove; avoids `analyzer 7.7.1` hangs on Flutter UI files).
- Run model codegen with:
  `dart run build_runner build --delete-conflicting-outputs --build-filter="lib/data/models/*.dart"`
- Always verify changes with:
  `flutter analyze`
  `flutter test`

## Cross-Surface Sync Checklist (Keep App, Form, Scripts & Web in Sync)
- **When adding/changing Rewa Localities**:
  1. `lib/core/constants/rewa_data.dart` (`RewaData.localities`)
  2. `scripts/google_form_apps_script.gs` (`setupForm()` area dropdown — remind user to update the live Google Form dropdown)
- **When adding/changing Service Categories**:
  1. `lib/core/constants/rewa_data.dart` (`RewaData.categories` with `id`, `en`, `hi`)
  2. `lib/presentation/widgets/service_category_card.dart` (`ServiceCategoryStyle.of`)
  3. `scripts/approve_sync.js` (`CATEGORY_LABELS`) & `scripts/import_technicians.js` (`VALID_CATEGORIES`)
  4. `scripts/google_form_apps_script.gs` (`CATEGORY_MAP` & `setupForm()` choices — remind user to update the live Google Form)
  5. `docs/index.html` (service pills) & `README.md`
- **When updating Version / Legal / Contact Info**:
  1. Release tags (`vX.Y.Z`) automatically set `--build-name` and `--build-number` in `.github/workflows/release.yml` (and `package_info_plus` reads it at runtime); keep `pubspec.yaml` (`version`) updated for local builds.
  2. `lib/core/constants/rewa_data.dart` (`adminWhatsApp`, `privacyPolicyUrl`, `termsUrl`)
  3. `docs/index.html`, `docs/privacy_policy.html`, `docs/terms_and_conditions.html`
