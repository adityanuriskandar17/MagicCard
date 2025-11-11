# Repository Guidelines

## Project Structure & Module Organization
The Flutter entry point is `lib/main.dart`, while NFC logic is isolated under `lib/services/` (`hce_service.dart` for host card emulation and `nfc_reader_service.dart` for hardware reads). Platform shells (`android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/`) stay untouched unless you are wiring native NFC hooks. Tests reside in `test/`, currently `widget_test.dart`, and should mirror the structure of `lib/`. Device-specific tips live in `RUN_INSTRUCTIONS.md`.

## Build, Test, and Development Commands
- `flutter pub get` — install or refresh dependencies whenever `pubspec.yaml` changes.
- `flutter analyze` — run static analysis using the ruleset pulled in via `flutter_lints`.
- `flutter test --coverage` — execute unit/widget suites and update `coverage/lcov.info` for CI review.
- `flutter run -d <deviceId>` — launch the app with hot reload on a tethered Android device; review `RUN_INSTRUCTIONS.md` for NFC prerequisites.
- `flutter build apk --release` — produce a distributable APK at `build/app/outputs/flutter-apk/` for manual installs or demos.

## Coding Style & Naming Conventions
Follow the defaults enforced by `flutter_lints`. Keep two-space indentation, prefer `dart format lib test` before committing, and avoid trailing prints in production code. Use `snake_case` for files (`nfc_reader_service.dart`), `PascalCase` for widgets/services, and `camelCase` for methods and fields.

## Testing Guidelines
Every new feature touching NFC parsing or HCE responses needs at least a widget or service test placed under `test/` and suffixed `_test.dart`. Use the existing widget test as a template for pumping widgets and asserting copy. Guard async NFC flows with fake channels or dependency injection so they can be exercised by `flutter test`. Target ≥80% coverage on modified files; explain any shortfall in the PR.

## Commit & Pull Request Guidelines
Adopt Conventional Commits (`feat:`, `fix:`, `chore:`) to keep changelog generation straightforward. Keep commit scopes small and runnable (`flutter analyze && flutter test` should pass on each commit). PRs must describe intent, list key changes, and call out testing evidence (device, OS, NFC scenario). Link issues or tasks, attach screenshots for UI changes, and mention any required updates to `RUN_INSTRUCTIONS.md` or platform manifests.

## Security & Configuration Tips
Never commit signing keys or real card data. Mask identifiers captured while testing NFC reads, and store sample payloads under `test/fixtures/` instead. Confirm `android/app/src/main/AndroidManifest.xml` retains NFC and HCE permissions after your change set, and remind reviewers when a manual setting is required on device (default payment app, NFC toggle, etc.).
