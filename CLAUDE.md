# CLAUDE.md

Read `AGENTS.md` in the repository root for the full project map, architecture, conventions, and verification commands.

Quick reminders:
- Zero-login bilingual (EN/Hindi) Flutter Android app (`Provider` + `AutoRoute` + `Freezed` + `Firestore`).
- Use `AppLogger`, `AppToast`, `AppTheme`, and `flutter_screenutil` (`.w`/`.h`/`.r`/`.sp`).
- Scope `build_runner` to `lib/data/models/*.dart` (configured in `build.yaml`).
- Verify with `flutter analyze` and `flutter test` before finishing.
