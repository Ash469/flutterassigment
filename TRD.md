# Technical Requirements Document (TRD)
## Flutter User Feedback Collection Application

## 1. Recommended technology stack

| Concern | Recommendation | Reason |
|---|---|---|
| UI | Flutter / Dart | Required framework |
| State management | `flutter_bloc`, `equatable` | Required BLoC architecture |
| Authentication | `firebase_core`, `firebase_auth`, `google_sign_in` | Google Sign-In through Firebase |
| Local database | `drift`, `sqlite3_flutter_libs` (platform-dependent setup) | Typed SQLite access and migrations |
| Dependency injection | `get_it` | Required DI example |
| Media picker | `image_picker` or `file_picker` | Image/video selection |
| Device metadata | `device_info_plus`, `package_info_plus` | Device and app version |
| Local authentication | `local_auth` | Biometric/device credential gate |
| File paths | `path_provider` | App-managed directories |
| Downloads storage | Platform-specific scoped-storage integration (e.g. `media_store_plus` where appropriate) | Public Downloads behavior |
| CSV | `csv` | Correct CSV generation/escaping |
| IDs | `uuid` | Unique feedback/media IDs |
| Permissions | `permission_handler` only where needed | Platform permission handling |
| Navigation | `go_router` or Navigator 2.0 | Auth-aware routing and predictable flow |

Pin compatible package versions during implementation and commit `pubspec.lock`.

## 2. Architecture

Use a feature-first, layered architecture. Widgets must not call Firebase, SQLite, file APIs, or device-info APIs directly.

```text
lib/
  app/
    app.dart
    router.dart
    theme/
      app_colors.dart
      app_theme.dart
      app_spacing.dart
  core/
    di/
      injection.dart
    errors/
      app_exception.dart
      failure.dart
    utils/
      validators.dart
      csv_exporter.dart
      file_name_generator.dart
  features/
    auth/
      data/
        auth_repository_impl.dart
        auth_remote_data_source.dart
      domain/
        app_user.dart
        auth_repository.dart
      presentation/
        bloc/auth_bloc.dart
        pages/login_page.dart
        widgets/google_sign_in_button.dart
    feedback/
      data/
        database/
          app_database.dart
          tables/feedback_table.dart
          tables/feedback_media_table.dart
        datasources/feedback_local_data_source.dart
        repositories/feedback_repository_impl.dart
      domain/
        entities/feedback_entry.dart
        entities/feedback_media.dart
        repositories/feedback_repository.dart
        usecases/submit_feedback.dart
        usecases/get_feedback_for_owner.dart
      presentation/
        bloc/feedback_bloc.dart
        pages/user_details_page.dart
        pages/bug_description_page.dart
        pages/media_collection_page.dart
        pages/thank_you_page.dart
        widgets/...
    export/
      data/
        csv_export_service.dart
        downloads_storage_service.dart
        local_auth_service.dart
      presentation/
        bloc/export_bloc.dart
  main.dart
```

### Dependency direction
Presentation → domain abstractions/use cases → data implementations.  
Core services are injected. Domain entities should not depend on Flutter widgets or database row classes.

## 3. BLoC design

### AuthBloc
Events:
- `AuthSubscriptionRequested`
- `GoogleSignInRequested`
- `SignOutRequested`

States:
- `AuthInitial`
- `AuthLoading`
- `Authenticated(AppUser)`
- `Unauthenticated`
- `AuthFailure(message)`

The app subscribes to Firebase auth-state changes at startup. Routing must react to the authenticated state rather than relying on a one-time check.

### FeedbackBloc
Events:
- `DraftUserDetailsChanged`
- `UserDetailsValidated`
- `DescriptionChanged`
- `MediaAdded`
- `MediaRemoved`
- `SubmitFeedbackRequested`
- `FeedbackDraftReset`

States:
- `FeedbackDraftState` (immutable draft data)
- `FeedbackValidationFailure`
- `FeedbackSubmitting`
- `FeedbackSubmissionSuccess(feedbackId)`
- `FeedbackSubmissionFailure(message)`

Keep draft state in one immutable state object so back/forward navigation does not lose values. Prevent a second submit event while `FeedbackSubmitting`.

### ExportBloc
Events:
- `ExportRequested`

States:
- `ExportIdle`
- `ExportAuthenticating`
- `ExportGenerating`
- `ExportSuccess(fileName, location)`
- `ExportEmpty`
- `ExportFailure(message)`
- `ExportAuthenticationCancelled`

The export service must not generate a file unless local authentication succeeds.

## 4. Data schema

Drift-style logical schema:

### feedback_entries
| Column | Type | Constraints |
|---|---|---|
| id | TEXT | Primary key (UUID) |
| owner_uid | TEXT | Not null, indexed |
| owner_name | TEXT | Not null |
| owner_email | TEXT | Not null |
| submitter_name | TEXT | Not null |
| submitter_email | TEXT | Not null |
| submitter_contact | TEXT | Not null |
| bug_issue | TEXT | Not null; default `Bug/Issue` if no category UI |
| description | TEXT | Not null |
| device_manufacturer | TEXT | Nullable |
| device_model | TEXT | Nullable |
| device_os | TEXT | Nullable |
| device_os_version | TEXT | Nullable |
| app_version | TEXT | Nullable |
| created_at | INTEGER | Not null (UTC epoch milliseconds) |

### feedback_media
| Column | Type | Constraints |
|---|---|---|
| id | TEXT | Primary key (UUID) |
| feedback_id | TEXT | Not null, FK to feedback_entries.id, cascade delete |
| original_name | TEXT | Not null |
| stored_name | TEXT | Not null |
| stored_path_or_uri | TEXT | Not null |
| mime_type | TEXT | Nullable |
| media_type | TEXT | Not null (`image`/`video`) |
| file_size_bytes | INTEGER | Not null |
| created_at | INTEGER | Not null |

Indexes:
- `feedback_entries(owner_uid)`
- `feedback_entries(created_at)`
- `feedback_media(feedback_id)`

Use database migrations and enable foreign keys. Store UTC timestamps and format them only at the UI/export boundary.

## 5. Repository contracts

```dart
abstract interface class FeedbackRepository {
  Future<String> createFeedback({
    required FeedbackEntry entry,
    required List<FeedbackMedia> media,
  });

  Future<List<FeedbackEntryWithMedia>> getAllForOwner(String ownerUid);

  Future<int> countForOwner(String ownerUid);
}
```

The concrete implementation should:
1. Receive a validated domain object and media metadata.
2. Ensure copied media files exist before finalizing the database record.
3. Insert feedback and media rows in a database transaction.
4. On database failure, clean up newly copied files where safe.
5. Return the generated feedback ID only after successful persistence.

For stronger crash recovery, use a staging strategy:
- Copy files into a temporary app-managed staging directory.
- Insert metadata and final paths in a transaction.
- Move staged files to final Downloads location.
- If any move fails, roll back DB rows and clean up partial output.
- On app startup, clean stale staging files and detect missing media references.

Because filesystem operations and SQLite transactions cannot form one true atomic transaction, document and handle partial-failure recovery explicitly.

## 6. Media storage design

- Use picker-returned paths only as temporary source files.
- Copy media into an application-controlled folder, e.g. `Downloads/FeedbackApp/`.
- Generate collision-resistant stored names: `<feedbackUuid>_<mediaUuid>.<ext>`.
- Preserve the original filename as metadata, not as the storage key.
- Validate MIME type/extension and file size before copying.
- Do not load full video bytes into memory; use streaming file copy.
- Persist the final path/URI, media type, MIME type, size, and display filename.
- Use platform-specific APIs to write to public Downloads under scoped storage. Do not rely on unrestricted legacy storage permissions or hard-code `/storage/emulated/0/Download`.
- On Android, verify the selected Downloads implementation on real devices and supported API levels. If a public Downloads URI is returned, store the URI and use its content resolver/document API for future access.
- On iOS, public Downloads is not a general app-writable folder. Use the app Documents directory and the system share/export flow; document this platform difference.

## 7. CSV export contract

Required logical columns from the assignment:
- Device Owner
- User Details
- Bug/Issue
- User Device
- Description and Media Links

Recommended flattened headers:
```csv
device_owner_name,device_owner_email,submitter_name,submitter_email,submitter_contact,bug_issue,device_manufacturer,device_model,device_os,device_os_version,app_version,description,media_links,created_at,feedback_id
```

Mapping:
- Device Owner → owner name/email.
- User Details → submitter name/email/contact.
- Bug/Issue → issue label/category (default `Bug/Issue` if no category field exists).
- User Device → manufacturer/model/OS/version/app version.
- Description and Media Links → description plus a `media_links` cell containing semicolon-separated stored paths/URIs.

Implementation:
1. Obtain authenticated Firebase user.
2. Trigger `LocalAuthentication.authenticate`.
3. Require success; allow device credential fallback where supported/configured.
4. Fetch all records where `owner_uid == currentUser.uid`.
5. If none, emit `ExportEmpty`.
6. Build rows with deterministic column order.
7. Use the `csv` package; never manually concatenate comma-separated strings.
8. Encode UTF-8 (consider BOM only if needed for Excel compatibility; document the choice).
9. Write to scoped Downloads storage with a timestamped unique name.
10. Return file URI/name to UI.
11. Show success and offer open/share where supported.

Security note: CSV contains personal information. Do not log its contents. Do not silently share/upload it.

## 8. Authentication and security

- Configure Firebase project and Android/iOS app identifiers.
- Enable Google provider in Firebase Console.
- Configure SHA-1/SHA-256 fingerprints for Android where required.
- Configure platform-specific Google Sign-In URL schemes/client IDs for iOS.
- Use Firebase UID as the stable owner key.
- Never store Google access tokens in the local database.
- Keep `google-services.json` / `GoogleService-Info.plist` out of public repositories if project policy requires; follow Firebase's current platform setup and repository policy.
- Gate all protected routes with AuthBloc.
- Require local authentication on every export attempt, not just once per app session.
- If device authentication is not enrolled or unavailable, show a clear error and do not silently bypass the gate. The assignment's “fingerprint/password” wording should be implemented as biometric/device credential fallback where the platform API supports it.

## 9. Error handling matrix

| Scenario | Expected behavior |
|---|---|
| Google sign-in cancelled | Return to login, no crash |
| No network during sign-in | Show retryable error |
| Firebase auth failure | Keep login screen |
| Required field missing | Inline validation |
| Picker permission denied | Explain and provide settings guidance |
| Unsupported/oversized media | Reject item and explain limit |
| Source media disappears | Remove invalid selection or fail submission clearly |
| File copy fails | Do not show Thank You; retain draft |
| SQLite insert fails | Roll back DB transaction and clean staged files |
| Rapid submit taps | Ignore while submitting |
| Local auth cancelled | Cancel export, create no CSV |
| Local auth unavailable | Explain; do not bypass |
| No feedback records | Show empty-state message |
| Downloads write denied/fails | Show failure and safe platform-specific alternative only if allowed |
| CSV contains quotes/newlines/Unicode | Correctly escaped UTF-8 output |

## 10. Routing and navigation

- At app startup, show a lightweight loading/splash state while auth state resolves; this is not a sixth product screen.
- Unauthenticated → Login.
- Authenticated → User Details.
- User Details → Bug Description → Media Collection → Thank You.
- Back navigation returns to the previous entry step and preserves draft state.
- Thank You → User Details automatically after 2–3 seconds; provide a manual continue action.
- Sign-out clears draft and routes to Login.
- Export is an action/modal/snackbar from User Details, not a new primary screen.

## 11. Testing strategy

### Unit tests
- Validators.
- FeedbackBloc event/state transitions.
- AuthBloc state handling with mocked repository.
- CSV column order, escaping, Unicode, multi-media formatting.
- Repository transaction behavior.
- Filename generation and owner scoping.

### Widget tests
- Login loading/error/success states.
- User Details validation.
- Description required validation.
- Media add/remove states.
- Submit loading and failure states.
- Thank You display and continuation action.
- Export authentication and result states.

### Integration tests
- Firebase sign-in flow (use test configuration/accounts).
- End-to-end feedback submission and persistence after restart.
- Multiple media attachments.
- CSV export to Downloads on target Android API levels.
- Local-auth success, failure, and cancellation.
- Sign-out and protected-route behavior.

## 12. Platform caveats

The assignment says “device” and prefers a Downloads folder but does not specify Android or iOS. Public Downloads behavior differs by platform. Treat Android as the primary target unless told otherwise, implement through scoped-storage APIs, and document the iOS Documents/share-sheet behavior rather than promising a public Downloads path on iOS.
