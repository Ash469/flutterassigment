# Product Requirements Document (PRD)
## Flutter User Feedback Collection Application

**Document version:** 1.0  
**Source:** User-provided assignment screenshots, “Assignment: Flutter User Feedback Application”  
**Delivery constraint:** One week  
**Product type:** Local-first Flutter mobile application

---

## 1. Product overview

Build a polished Flutter application that lets an authenticated device owner collect structured bug/issue feedback from people using the device, attach related images or videos, persist submissions locally, and securely export all collected records to a CSV file.

The application has exactly five primary screens in the required flow:

1. Google Login
2. User Details
3. Bug Description
4. Media Collection
5. Thank You

After a successful submission, the Thank You screen displays confirmation and automatically returns to User Details so another entry can be recorded.

## 2. Goals

- Authenticate the device owner using Google Sign-In through Firebase Authentication.
- Restrict access to feedback collection to the authenticated owner.
- Capture feedback submitter details, issue description, device information, and media.
- Persist feedback and user data in a local SQL database.
- Keep media and exported CSV files in the device's Downloads location using scoped-storage-compliant APIs.
- Require device-owner biometric/device-credential authentication before CSV export.
- Provide a clean, minimal, professional, animated interface with smooth transitions.
- Use BLoC for application state and `get_it` for dependency injection.

## 3. Non-goals

Unless required by the evaluator or explicitly approved, do not add:
- A remote backend for feedback records.
- Cloud upload or synchronization of feedback/media.
- An admin web dashboard.
- Push notifications.
- Multi-tenant/team management.
- A sixth dedicated export screen.
- Complex analytics or charts.

Firebase is required for authentication; the assignment specifies local SQL persistence for feedback data.

## 4. Actors and access model

### 4.1 Device owner
The person who authenticates with Google on the device. This account operates the app, can collect feedback entries, and can export the local dataset.

### 4.2 Feedback submitter
The person whose details and issue are being recorded. This person does not need an app account and does not authenticate.

### 4.3 Access rules
- Unauthenticated users must remain on the Google Login screen.
- Only the currently authenticated Firebase user may access collection and export functionality.
- Store the owner's Firebase UID with each feedback record.
- On sign-out, clear in-memory form state and return to Google Login. Do not delete saved feedback.
- The assignment does not define device attestation or proof that the Google account holder physically owns the hardware. Do not claim that Google Sign-In proves physical device ownership.

## 5. Required user journey

1. App launches and checks Firebase authentication state.
2. If no authenticated owner exists, show Google Login.
3. Owner signs in with Google through Firebase Authentication.
4. Show User Details form.
5. Capture submitter name, email, and contact number.
6. Continue to Bug Description and capture issue details.
7. Continue to Media Collection; attach zero or more images/videos.
8. Review the captured information within the media screen (inline summary) and submit.
9. Validate and persist feedback metadata in SQLite/Drift and copy selected media into app-managed Downloads storage.
10. Show Thank You confirmation only after persistence succeeds.
11. Automatically return to User Details after a short, configurable delay; reset form state for the next entry.
12. Owner can invoke CSV export from a persistent action on the User Details screen (for example, an app-bar action or overflow menu). Authenticate using biometrics/device credentials first.
13. Generate CSV containing all locally stored feedback records, save it to Downloads, and show the resulting file path/name and success/failure feedback.

## 6. Functional requirements

### FR-01: Google authentication
- Integrate Firebase Authentication with Google Sign-In.
- Support sign-in, auth-state restoration on app restart, and sign-out.
- Display loading state during authentication.
- Display actionable error messages for cancellation, network failure, Firebase failure, and unavailable Google account configuration.
- Never expose collection screens before an authenticated Firebase user is available.

**Acceptance criteria**
- Fresh install opens Login.
- Successful Google sign-in opens User Details.
- Restarting while signed in restores the authenticated session.
- Sign-out returns to Login.
- Auth errors do not crash the app.

### FR-02: User Details
Required inputs:
- Name
- Email
- Contact number

Requirements:
- Trim values and validate required fields.
- Validate email format.
- Validate contact number as a reasonable phone string; avoid assuming one country-specific format unless the assignment owner specifies one.
- Preserve values when navigating backward/forward within the current draft.
- Do not silently reuse the previous submitter's details after a successful submission.
- Show inline validation errors and disable progression when invalid.

**Acceptance criteria**
- Empty required fields cannot proceed.
- Invalid email is rejected.
- Valid details proceed to Bug Description.
- Back navigation preserves draft values.

### FR-03: Bug Description
- Provide a prominent multiline description field.
- Description is required.
- Enforce a documented maximum length (recommended 5,000 characters).
- Display character count.
- Preserve draft data when navigating backward.

**Acceptance criteria**
- Empty/whitespace-only description cannot proceed.
- Description survives back navigation.
- Over-limit text is prevented or clearly validated.

### FR-04: Media Collection
- Allow selecting multiple images and videos from the device.
- Allow capture using the camera if practical and supported by the chosen picker package; gallery selection is mandatory.
- Display selected media as thumbnails/previews with filename/type.
- Allow removing an attachment before submission.
- Handle permission denial, unsupported file types, picker cancellation, large files, and missing files.
- Copy selected files into an app-managed folder under Downloads (or the closest platform-compliant public Downloads location) at submission time.
- Persist media metadata and the final stored path/URI.
- Set configurable limits. Recommended initial limits: 10 attachments per report, 25 MB per individual video, 100 MB total per report. Make limits visible and enforce them.
- Do not store large binary media blobs inside SQLite.

**Acceptance criteria**
- User can attach images and videos.
- User can remove an attachment before submission.
- A successful submission retains media after app restart.
- A failed file copy does not produce a misleading successful submission.
- Permission denial is handled with an explanation and a route to system settings where supported.

### FR-05: Submission and Thank You
- Submit a single feedback report atomically as far as practical.
- Generate a unique local feedback ID and timestamps.
- Capture device metadata (at minimum manufacturer, model, OS/platform version, app version where available).
- Persist owner UID, submitter details, issue description, device metadata, and media references.
- Prevent duplicate submissions from rapid repeated taps.
- Show Thank You only after database persistence and required media copy operations complete.
- Automatically return to User Details and reset the draft.
- If submission fails, keep the user on the form with entered data intact and show retry guidance.

**Acceptance criteria**
- Successful submit produces one database record.
- Double-tapping submit does not create duplicates.
- Thank You is not shown for failed persistence.
- Return-to-form occurs automatically and starts a clean entry.

### FR-06: Local data persistence
- Use SQLite through Drift (preferred) or sqflite.
- Implement a dedicated database/repository/service layer; UI widgets must not execute SQL directly.
- Use `get_it` for dependency injection.
- Persist feedback records and media metadata.
- Include schema versioning/migrations.
- Use transactions for related record inserts.
- Query records by authenticated owner UID for export.
- Data remains available after app restart.

**Acceptance criteria**
- Database operations are isolated behind repositories/services.
- Database schema supports multiple feedback entries and multiple media items per entry.
- App upgrades can migrate schema without deleting existing data.

### FR-07: CSV export
- Provide export from User Details without adding a sixth primary screen.
- Before export, invoke `local_auth` with biometric authentication and device-credential fallback where supported.
- If authentication fails or is cancelled, do not export.
- Export all records for the currently authenticated owner.
- CSV must include these required logical columns:
  1. Device Owner
  2. User Details
  3. Bug/Issue
  4. User Device
  5. Description and Media Links
- Recommended explicit CSV headers:
  `device_owner_name,device_owner_email,submitter_name,submitter_email,submitter_contact,bug_issue,device_manufacturer,device_model,device_os,app_version,description,media_links,created_at,feedback_id`
- Encode multiple media links in one cell using a stable delimiter such as `;` and ensure CSV escaping.
- Use UTF-8; handle commas, quotes, line breaks, and Unicode correctly.
- Save the CSV in Downloads using a timestamped filename such as `feedback_export_YYYYMMDD_HHmmss.csv`.
- Avoid overwriting previous exports.
- Show success/failure and the file name/location. Provide a share/open action if practical.
- If there are no records, show a clear empty-state message and do not create a misleading empty export unless explicitly desired.

**Acceptance criteria**
- Export prompts for biometric/device credential authentication.
- Failed authentication prevents export.
- Export includes all records owned by the current account.
- CSV opens in common spreadsheet applications and preserves special characters.
- Export file is placed in the appropriate scoped Downloads location.
- Media references correspond to the files copied by the app.

### FR-08: Device information
Capture a consistent device snapshot at submission time:
- Manufacturer
- Model
- OS name/platform
- OS version
- App version/build number where available

Do not collect unrelated device identifiers such as IMEI, advertising ID, or precise location.

## 7. Screen requirements and UX

### Screen 1 — Google Login
- App logo/name and concise explanation.
- Primary “Continue with Google” button.
- Loading indicator and error feedback.
- Minimal, professional visual hierarchy.
- Auth state controls routing.

### Screen 2 — User Details
- Step indicator (1 of 3 for the feedback-entry portion).
- Name, email, contact fields.
- Continue button.
- Export action available to authenticated owner.
- Optional sign-out action in overflow menu.
- Do not expose a separate export page.

### Screen 3 — Bug Description
- Step indicator (2 of 3).
- Large multiline issue-description input.
- Back and Continue actions.
- Character count and validation.

### Screen 4 — Media Collection
- Step indicator (3 of 3).
- Add image/video action.
- Attachment grid/list with remove controls.
- Inline summary of submitter and issue description.
- Submit button and back action.
- Clear upload/copy progress state during submission.

### Screen 5 — Thank You
- Success icon/animation.
- Confirmation that the feedback was saved locally.
- Brief message that another entry can be recorded.
- Automatic redirect to User Details after approximately 2–3 seconds.
- Optional “Continue now” action to avoid forcing the user to wait.

### Visual direction
Use Mobbin (https://mobbin.com/) as inspiration for contemporary mobile patterns, not as a source to copy a specific proprietary screen. Use:
- A restrained color palette and consistent design tokens.
- Clear typography and spacing.
- Rounded but not excessive surfaces.
- Subtle motion for screen transitions, button feedback, and success confirmation.
- Accessible contrast, touch targets, and readable form labels.
- Responsive layouts for common phone sizes.
- Respect reduced-motion preferences where possible.

## 8. Data model — product view

### Feedback
- `id`: UUID/string primary key
- `owner_uid`: Firebase UID
- `owner_name`: Google profile display name snapshot
- `owner_email`: Google profile email snapshot
- `submitter_name`
- `submitter_email`
- `submitter_contact`
- `bug_issue`: category/title; if no separate category is specified, use a default such as “Bug/Issue” or omit this field and map the description to the required column.
- `description`
- `device_manufacturer`
- `device_model`
- `device_os`
- `device_os_version`
- `app_version`
- `created_at`

### FeedbackMedia
- `id`: UUID/string primary key
- `feedback_id`: foreign key to Feedback
- `original_name`
- `stored_name`
- `stored_path_or_uri`
- `mime_type`
- `media_type` (`image` or `video`)
- `file_size_bytes`
- `created_at`

## 9. Non-functional requirements

- **Reliability:** No success state before persistence completes.
- **Security:** Firebase auth gate; owner UID scoping; local-auth gate for export; no secrets committed to source control.
- **Privacy:** Collect only fields required by the assignment; do not upload feedback to cloud.
- **Performance:** Smooth navigation; avoid loading full video files into memory; use thumbnails.
- **Maintainability:** BLoC, repository/service separation, DI, typed models, clear folder structure.
- **Accessibility:** Labels, semantic controls, adequate contrast, scalable text, adequate tap targets.
- **Compatibility:** Declare supported Android/iOS versions based on package requirements. Validate actual Downloads behavior on target platforms.
- **Observability:** Structured debug logs without printing personal feedback content, tokens, or sensitive paths.

## 10. Assumptions and decisions to confirm

The assignment leaves these details unspecified. Use the defaults below unless the evaluator provides different requirements:
1. Android is the primary evaluation platform; keep Flutter code portable where reasonable.
2. Feedback records are local-only. Firebase is used only for owner authentication.
3. Feedback submitters are not required to sign in.
4. Name, email, and contact are required.
5. Bug description is required; no separate issue-category field is mandated.
6. Attachments are optional.
7. Export includes all local records belonging to the current owner.
8. Export is initiated from User Details, preserving the five-screen requirement.
9. Device credential fallback is allowed because the assignment says biometric (fingerprint/password) authentication.
10. Media limits are configurable and can be adjusted after testing.

## 11. Release acceptance checklist

- [ ] Exactly five primary screens are implemented in the specified flow.
- [ ] Google Sign-In uses Firebase Authentication.
- [ ] Unauthenticated access is blocked.
- [ ] BLoC drives UI state and events.
- [ ] SQLite/Drift persistence is behind a dedicated data layer.
- [ ] `get_it` provides dependency injection.
- [ ] Multiple images/videos can be attached and removed.
- [ ] Media is stored in Downloads using scoped-storage-compliant behavior.
- [ ] Device metadata is stored with each report.
- [ ] Submission is duplicate-safe and failure-safe.
- [ ] Export requires local authentication.
- [ ] CSV has the required logical columns and correct escaping.
- [ ] CSV is stored in Downloads without overwriting prior exports.
- [ ] Thank You automatically redirects to a clean User Details form.
- [ ] README explains Firebase setup, build/run steps, permissions, architecture, and limitations.
- [ ] A brief design/challenges/future-improvements document is included for submission.
