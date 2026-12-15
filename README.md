# Flutter User Feedback Collection Application

A local-first Flutter mobile application for collecting structured bug/issue feedback with media attachments, persisting records in SQLite (via Drift), and exporting owner-scoped records to CSV behind biometric/device-credential authentication.

## Architecture

- **State Management:** `flutter_bloc` (`AuthBloc`, `FeedbackBloc`, `ExportBloc`)
- **Dependency Injection:** `get_it` (`lib/core/di/injection.dart`)
- **Routing:** `go_router` with reactive Firebase auth-state guard (`lib/app/router.dart`)
- **Local Database:** `drift` + `sqlite3_flutter_libs` (`lib/features/feedback/data/database/app_database.dart`)
- **Authentication:** `firebase_auth` + `google_sign_in`
- **Biometric Gate:** `local_auth`

## Setup & Run

1. Generate platform folders (if not already present):
   ```bash
   flutter create . --platforms=android,ios
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Generate Drift database code:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
4. Configure Firebase:
   - Create a Firebase project and enable **Google** under Authentication → Sign-in method.
   - Register your Android app, add your debug SHA-1 fingerprint, and place `google-services.json` in `android/app/google-services.json`.
   - For iOS, place `GoogleService-Info.plist` in `ios/Runner/GoogleService-Info.plist` and configure the reversed client ID URL scheme.
5. Verify:
   ```bash
   dart format .
   flutter analyze
   flutter test
   ```
6. Run the app:
   ```bash
   flutter run
   ```
