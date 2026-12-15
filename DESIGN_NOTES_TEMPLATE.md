# Design Choices, Challenges, and Future Improvements

## 1. Design choices
- Explain the visual direction and how Mobbin was used as inspiration.
- Explain the five-screen flow and navigation decisions.
- Explain why BLoC, Drift/SQLite, and get_it were selected.
- Explain the local-first data approach and Firebase's limited role.

## 2. Architecture
- Summarize presentation, domain, data, and core layers.
- Explain authentication gating and owner UID scoping.
- Explain how media files are stored separately from database metadata.

## 3. Challenges faced
Document actual challenges encountered, such as:
- Firebase Google Sign-In configuration.
- Android scoped Downloads storage.
- Biometric/device credential differences across devices.
- Coordinating filesystem writes with database transactions.
- Media size and preview performance.

Do not list a challenge as solved unless it was encountered and addressed.

## 4. Testing
- Devices/emulators tested.
- Android/iOS versions tested.
- Unit/widget/integration test commands and outcomes.
- Manual test scenarios completed.

## 5. Limitations
- Platform-specific Downloads behavior.
- Any biometric/device credential limitations.
- Any known media format or file-size restrictions.

## 6. Future improvements
Potential improvements, not required for the assignment:
- Optional encrypted local database.
- Search/filter and feedback history screen (would require approval because the assignment specifies five screens).
- Optional secure cloud backup.
- Configurable issue categories.
- Better export file sharing and media packaging.
- Automated crash reporting without collecting feedback content.
