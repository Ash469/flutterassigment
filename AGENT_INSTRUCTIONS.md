# Instructions for the AI Coding Agent

You are implementing the Flutter User Feedback Collection Application from the accompanying PRD, TRD, and implementation plan. Treat those documents as the source of truth.

## Execution rules

1. Inspect the existing repository before changing files. Preserve working code and conventions where reasonable.
2. If the repository is empty, scaffold the Flutter app using the architecture in TRD.
3. Implement in the order defined by `IMPLEMENTATION_PLAN.md`. Complete one phase, run checks, and then continue.
4. Do not ask the user to approve routine implementation details. Use the explicit defaults in the PRD.
5. Do not invent backend services. Feedback data and media are local; Firebase is for Google authentication only.
6. Do not add screens beyond the five required primary screens. Export must be an action from User Details.
7. Use BLoC for all feature state. Widgets render state and dispatch events; they must not contain business logic or direct database/file/auth calls.
8. Use `get_it` for dependency injection. Register abstractions and concrete implementations centrally.
9. Use Drift/SQLite behind repositories. No SQL in widgets or BLoCs.
10. Keep models immutable and prefer typed failures over raw exception strings.
11. Never store media bytes in SQLite. Store media files and their metadata/path/URI.
12. Use scoped-storage-compliant Downloads APIs. Never hard-code a public storage filesystem path or request broad legacy storage access as a shortcut.
13. Do not bypass local authentication for CSV export.
14. Do not show Thank You until all required persistence work has succeeded.
15. Prevent duplicate submissions and duplicate export actions while operations are in progress.
16. Keep user-entered data in the draft after recoverable errors.
17. Avoid logging personal details, feedback descriptions, tokens, or CSV contents.
18. Add tests for each meaningful unit and integration boundary.
19. Run `dart format`, `flutter analyze`, and relevant tests after each phase.
20. Update README and implementation notes when setup or behavior changes.

## Required implementation behavior

- Startup listens to Firebase auth state.
- Authenticated owner UID is attached to every feedback record.
- Collection screens are protected by auth state.
- User Details validates name, email, and contact.
- Bug Description validates a non-empty description.
- Media Collection supports image/video selection, previews, removal, and submit.
- Device metadata is captured at submission.
- Feedback and media metadata are stored locally.
- Media files are copied into the appropriate Downloads location.
- Thank You appears after success and returns to a clean User Details form.
- CSV export authenticates the owner locally before querying/exporting.
- CSV contains the required assignment fields and correctly escaped values.
- Export file is timestamped and does not overwrite previous exports.

## Do not

- Replace BLoC with Provider, Riverpod, GetX, or setState-based feature state.
- Use Firebase Firestore/Realtime Database as the feedback database.
- Create a web dashboard or admin panel.
- Add a separate export screen.
- Make media attachment mandatory.
- silently discard a draft after a failed submission.
- claim that Google Sign-In verifies physical ownership of the hardware.
- silently skip biometric authentication if unavailable.
- use fake/mock persistence in the final mandatory flow.
- leave placeholder buttons or TODO implementations in required functionality.

## Required final report from the agent

At completion, report:
1. Features implemented.
2. Architecture and key package choices.
3. Database schema and migration details.
4. Firebase setup steps and required console configuration.
5. Android/iOS storage and biometric behavior, including any platform limitations.
6. Commands executed and results for formatter, analyzer, tests, and build.
7. Known issues or unimplemented requirements (be explicit).
8. How to run the app from a clean checkout.
9. Git commit summary.

Do not claim a test passed unless it was actually run and its result observed.
