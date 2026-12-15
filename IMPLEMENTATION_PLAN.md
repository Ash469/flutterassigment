# Implementation Plan
## One-week delivery plan

This plan sequences work so the app remains runnable at the end of every phase. Do not build all screens first and defer integration until the end.

## Phase 0 — Project setup and decisions (Day 1, morning)

1. Create Flutter project and initialize Git.
2. Confirm target platform and minimum OS versions; assume Android-first.
3. Add dependencies: BLoC, Equatable, Firebase Core/Auth, Google Sign-In, Drift, get_it, image_picker/file_picker, device_info_plus, package_info_plus, local_auth, path_provider, CSV, UUID, and the selected Downloads integration.
4. Configure Firebase Android app and enable Google provider.
5. Add environment/config documentation; do not commit secrets.
6. Create theme tokens, app shell, error model, and DI bootstrap.
7. Run `flutter analyze` and a clean debug build.

**Exit criteria:** Project builds on a real/emulated target device; Firebase initialization succeeds.

## Phase 1 — Authentication and routing (Day 1, afternoon)

1. Implement AuthRepository and Firebase data source.
2. Implement AuthBloc with auth-state subscription, Google sign-in, sign-out.
3. Build Google Login screen with loading/error states.
4. Implement auth-aware route guard.
5. Test fresh install, successful login, cancellation, restart/session restore, and sign-out.

**Exit criteria:** Unauthenticated users cannot reach collection screens.

## Phase 2 — Database and domain layer (Day 2)

1. Define Drift tables for feedback and feedback media.
2. Configure database initialization, indexes, foreign keys, and schema version.
3. Define domain entities and repository interface.
4. Implement local data source and repository.
5. Register dependencies in get_it.
6. Add repository and migration tests.
7. Verify data persists after force-close/relaunch.

**Exit criteria:** A test feedback entity can be stored and queried by owner UID without UI-level SQL.

## Phase 3 — Feedback draft and form screens (Day 3)

1. Implement immutable FeedbackDraft model.
2. Implement FeedbackBloc events/states for details, description, and navigation draft updates.
3. Build User Details screen with name/email/contact validation.
4. Build Bug Description screen with required description and character count.
5. Add step indicator and transitions.
6. Verify back navigation preserves entered values.
7. Add owner export/sign-out actions to User Details shell (export action can initially show a not-yet-ready state).

**Exit criteria:** User can move through the first three required screens with validation and draft preservation.

## Phase 4 — Media picker and file storage (Day 4)

1. Implement media selection for images and videos.
2. Add preview/thumbnail, file metadata, remove action, and configurable limits.
3. Implement DownloadsStorageService with Android scoped-storage behavior.
4. Implement collision-resistant names and safe file copying.
5. Handle picker cancellation, permissions, unsupported formats, missing source files, and size limits.
6. Test on target Android API levels and at least one physical device.

**Exit criteria:** Selected files can be copied into the app's Downloads folder and reopened after app restart.

## Phase 5 — Submission pipeline and Thank You (Day 5)

1. Implement device metadata service.
2. Implement SubmitFeedback use case.
3. Implement staged media copy and database transaction/cleanup behavior.
4. Wire Media Collection submit action to FeedbackBloc.
5. Prevent repeated submission while in progress.
6. Build Thank You screen.
7. Add 2–3 second auto-return plus manual continue.
8. Verify one submission creates one record and correct media rows.
9. Test failure recovery: file copy failure and DB failure must not show success.

**Exit criteria:** End-to-end local feedback collection works reliably.

## Phase 6 — Biometric-gated CSV export (Day 6)

1. Implement LocalAuthService using local_auth.
2. Verify biometric and device-credential behavior on supported target devices.
3. Implement owner-scoped query.
4. Implement CSV mapping with exact deterministic headers and correct escaping.
5. Write timestamped UTF-8 CSV into scoped Downloads.
6. Wire export action into User Details.
7. Add empty, authenticating, generating, success, and failure states.
8. Test commas, quotes, newlines, Unicode, multiple media links, and large datasets.

**Exit criteria:** Export cannot occur without successful local authentication and produces a usable CSV in Downloads.

## Phase 7 — Polish, verification, and submission (Day 7)

1. Refine visual design, animations, responsive layouts, loading states, and accessibility.
2. Run formatter, analyzer, unit tests, widget tests, and integration tests.
3. Test complete flow on a clean install and after app restart.
4. Verify no sensitive content or tokens appear in logs.
5. Update README with Firebase setup, platform setup, permissions, architecture, build commands, and known limitations.
6. Write `DESIGN_NOTES.md` covering design choices, challenges, and future improvements.
7. Create release APK if requested; verify install and run.
8. Push source and necessary resource files to GitHub.
9. Prepare email submission to `info@remoteward.com` with repository link and brief design document.

**Exit criteria:** Repository is reproducible from README; all mandatory assignment criteria have been demonstrated.

## Priority order if time becomes constrained

**P0 — Must work**
- Firebase Google authentication.
- Five-screen flow.
- Required form validation.
- Image/video attachment.
- Local SQL persistence.
- Owner-scoped biometric/device-credential-gated CSV export.
- Downloads storage behavior.
- BLoC and get_it architecture.

**P1 — Quality**
- Device/app metadata.
- Retry-safe submission and duplicate prevention.
- File cleanup/recovery.
- Automated tests.
- Good empty/error/loading states.

**P2 — Polish**
- Sophisticated animations.
- Camera capture in addition to gallery.
- CSV share/open shortcut.
- Rich media preview.

Do not sacrifice a P0 requirement to add decorative animation.

## Suggested daily commits

- `chore: initialize flutter app and firebase`
- `feat(auth): implement google sign in with auth bloc`
- `feat(data): add drift schema and feedback repository`
- `feat(feedback): add details and description flow`
- `feat(media): add image video picker and downloads storage`
- `feat(feedback): persist submissions and thank you flow`
- `feat(export): add local auth and csv export`
- `test: add coverage and finalize documentation`

## Definition of done

A feature is done only when:
- UI is connected to BLoC, not hard-coded.
- Loading, success, empty, and error states are handled where applicable.
- Data is persisted or exported as required.
- Relevant tests pass.
- `flutter analyze` has no unresolved errors.
- No TODO/stub remains in the mandatory path.
- The README explains setup and verification.
