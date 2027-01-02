# Contributing to Rewa Technicians

Thank you for helping improve **Rewa Technicians**!

## Getting Started

1. Fork and clone the repository:
   ```bash
   git clone https://github.com/Suraj-K022/rewa_technicians.git
   cd rewa_technicians
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run code generation if you modify `lib/data/models/*.dart`:
   ```bash
   dart run build_runner build --delete-conflicting-outputs --build-filter="lib/data/models/*.dart"
   ```

## Before Opening a Pull Request

- Keep all user-facing strings bilingual (English + Hindi).
- Follow the theming and architecture conventions in `AGENTS.md`.
- Verify your changes pass static analysis and tests:
  ```bash
  flutter analyze
  flutter test
  ```
- Open a pull request targeting `main` and fill out the PR checklist.
