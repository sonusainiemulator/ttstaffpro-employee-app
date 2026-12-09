# Changelog
## [1.3.11] - 2026-12-09

### Fixed
- Prevent API 401 responses from automatically clearing the saved local login session. Signing out remains an explicit user action.

## [1.3.10] - 2026-11-04

### Fixed (CI/CD pipelines)
- **Android Beta CI/CD build**: every run failed because the active Gradle script pinned the Android Gradle Plugin to 8.9.1, below Flutter's minimum of 8.11.1. Bumped to 8.11.1, the version the kiosk app already builds with.
- **Release signing**: the release build type used the debug key, so the uploaded AAB would not match the upload keystore that CI decodes. It now uses `android/key.properties` when present and falls back to the debug key for local runs.
- **Slack notifications**: the success and failure steps now pass `webhook-type: incoming-webhook`. The previous `INCOMING_WEBHOOK` value was rejected.
- **Google Play upload**: `r0adkll/upload-google-play` has no `serviceAccountJsonKeyData` input. Replaced it with `serviceAccountJsonPlainText`.
- **GitHub Release step**: the beta job now declares `permissions: contents: write` so `GITHUB_TOKEN` can create releases.
- **Kiosk release workflow**: manual release runs published to a release named after the branch (`main`). They now use the `release_tag` input, as documented in the workflow header.

### Changed
- Version bumped to `1.3.10+20261107`.

## [1.3.9] - 2026-11-04

### Changed
- Redesigned the employee app's shared visual system, attendance-first Home screen, navigation, and module surfaces while preserving existing workflows and organization-enabled features.

## [1.3.8] - 2026-11-04

### Fixed (App Review follow-up audit)
- **Passkey sign-in on iOS**: added the Associated Domains entitlement `webcredentials:ttstaffpro.in` to `RunnerDebug.entitlements` and the new `RunnerRelease.entitlements`. The association file for `DPVZF7DM83.com.ttstaffpro.employee` is deployed to `/www/wwwroot/ttstaffpro.in/public/.well-known/apple-app-site-association` on the production server (served at `https://ttstaffpro.in/.well-known/apple-app-site-association`).
- **Push notifications in App Store builds**: Release had no entitlements file, so `aps-environment` was missing. `RunnerRelease.entitlements` sets `production`, and the misplaced `aps-environment` key was removed from `Info.plist`.
- **Camera purpose string**: rewritten to match real use (profile photo, asset QR scanning, face attendance), and the "a the place" typo is gone.
- **Unused permission declarations removed**: `NSMotionUsageDescription` and `NSSpeechRecognitionUsageDescription`. No feature uses them. The Podfile sets `PERMISSION_SENSORS` and `PERMISSION_SPEECH_RECOGNIZER` to `0`, so the binary no longer references those APIs.

### Changed
- Version bumped to `1.3.8+20261105`.
- **App Store Connect upload (v1.3.8+20261105)**: archived and exported the App Store IPA, passed App Store Connect validation with no errors, then uploaded it (Delivery UUID: `3c7b4bc3-6466-4a64-96b9-b6735a2ab1e3`).
- **Resubmitted for App Review**: withdrew 1.3.7 (review submission `2f6d93a3-440e-4870-8d14-54b0a4e4bee8`), changed the App Store version record to `1.3.8`, attached build `20261105`, and submitted review submission `2c62b95d-223c-4ca0-a465-147576a1ba72` (Waiting for Review). Release type remains **AFTER_APPROVAL**.

## [1.3.7] - 2026-11-04

### Fixed (App Review Guideline 2.1(a) – crash on launch)
- **Adopted the UIScene lifecycle**: Apple requires apps built with the iOS 27 SDK (Xcode 27) to adopt UIScene, or they fail to launch. Build `1.3.6 (20261016)` was rejected after crashing on launch on iPad Air 11-inch (M3), iPadOS 27.2 (crash log: `EXC_BREAKPOINT` in `UIApplicationEvaluateRuntimeIssueForNoSceneLifecycleAdoption`).
  - `ios/Runner/Info.plist`: added `UIApplicationSceneManifest` with `FlutterSceneDelegate`.
  - `ios/Runner/AppDelegate.swift`: conforms to `FlutterImplicitEngineDelegate`; plugin registration moved to `didInitializeImplicitFlutterEngine`.
- **Added `NSFaceIDUsageDescription`**: attendance check-in uses `local_auth`, and iOS terminates the app on Face ID devices when this key is missing.

### Changed
- Version bumped to `1.3.7+20261104` for resubmission to App Store review.
- **App Store Connect upload (v1.3.7+20261104)**: Archived and exported the App Store IPA, then uploaded it to App Store Connect (Delivery UUID: `c6c979fe-7f83-4120-a9da-0b5170f5acda`).
- **Resubmitted for App Review**: the rejected App Store version record changed from `1.3.6` to `1.3.7`, build `20261104` was attached, and review submission `2f6d93a3-440e-4870-8d14-54b0a4e4bee8` moved to `WAITING_FOR_REVIEW`. Release type remains **AFTER_APPROVAL**.

## [1.3.6] - 2026-10-16

### Changed (App Store Production Release)
- **Version bumped** to `1.3.6+20261016` for the App Store (production) release track.
- Built an iOS App Store archive and exported the App Store IPA (`build/ios/ipa/open_core_hr.ipa`, 63.7MB).
- **App Store Connect upload (v1.3.6+20261016)**: Uploaded the App Store IPA to App Store Connect (Delivery UUID: `b7bf5d76-8502-46d1-9fcb-abc3ecdc08aa`). Transferred 62766186 bytes in 7.757 seconds.
- **Submitted to App Store review**: App Store version `1.3.6` created from the withdrawn `1.3.5` record (all localized metadata and screenshots preserved), build `20261016` attached, export compliance answered (`usesNonExemptEncryption = false`), and submitted for review (review submission `2f6d93a3-440e-4870-8d14-54b0a4e4bee8`, state `WAITING_FOR_REVIEW`). Release type is **AFTER_APPROVAL**, so v1.3.6 goes live publicly as soon as Apple approves it.
- No functional/runtime changes — this release carries forward the App Store Guideline 2.5.4 compliance and ITMS-90683 purpose-string fixes from `1.3.5` so a fresh build is available for App Store review.

## [1.3.5] - 2026-10-06

### Fixed (App Store Connect ITMS-90683 Resolution)
- **Restored `NSLocationAlwaysAndWhenInUseUsageDescription`** in `ios/Runner/Info.plist`. Build `1.3.4+20260923` was accepted but flagged with App Store Connect warning **90683**, because the app binary statically references `CLLocationManager.requestAlwaysAuthorization`. That selector is compiled into the linked location pods (`geolocator_apple`, `permission_handler_apple`, `location`) regardless of whether the app calls it, so Apple requires the purpose string to be present in `Info.plist`.
- **Runtime behavior is unchanged — still foreground-only.** `NSLocationWhenInUseUsageDescription` remains in place, so the `location` plugin requests only *while-in-use* authorization; the *always* prompt is never shown and location is never collected in the background. `UIBackgroundModes` still excludes `location`, so Guideline 2.5.4 compliance from 1.3.3/1.3.4 is preserved.
- **Version bumped** to `1.3.5+20261006` so a fresh build can be uploaded (build number `20260923` is already used on App Store Connect).
- **TestFlight Upload (v1.3.5+20261006)**: Built iOS release archive (357.8MB) and exported App Store IPA (60MB). Uploaded to Apple App Store Connect TestFlight (Delivery UUID: 30e6c8fb-fdef-4692-b623-83ee287cd2cd). Transferred 62766161 bytes in 24.423 seconds.

## [1.3.4] - 2026-09-23

### Fixed (App Store Guideline 2.5.4 Resolution)
- **Removed "Always" Location Keys from Info.plist**: Removed `NSLocationAlwaysUsageDescription` and `NSLocationAlwaysAndWhenInUseUsageDescription` from `ios/Runner/Info.plist`. The app strictly uses foreground-only location (`NSLocationWhenInUseUsageDescription`) for user-initiated check-in, check-out, and visit marking.
- **Updated `NSLocationWhenInUseUsageDescription`**: Clarified that location is accessed exclusively while actively using the app, ensuring full compliance with App Store Review Guideline 2.5.4.

## [1.3.3] - 2026-09-21 17:15:00 IST

### Fixed (App Store Rejection Resolution)
- **Guideline 2.5.4 – Removed background location mode**: Removed `location` from `UIBackgroundModes` in `ios/Runner/Info.plist`. The app only requests location at the moment of user-initiated check-in, check-out, and visit marking — it does NOT continuously track location in the background. The `fetch` and `remote-notification` background modes are retained for push notifications and data sync.
- **Guideline 1.5 – Updated NSLocation usage descriptions**: Clarified all three NSLocation permission strings to clearly state the purpose: recording attendance coordinates, calculating distance travelled during field visits, and verifying presence at client/worksite locations — not employee tracking.
- **TestFlight Upload (v1.3.3+20260921)**: Built iOS release archive (357.8MB) and exported App Store IPA (60MB). Uploaded to Apple App Store Connect TestFlight (Delivery UUID: 2dd23e6e-15cd-4821-b9bb-9a6a2b1054ac). Transferred 62766177 bytes in 29.766 seconds.

## [1.3.2] - 2026-09-07

### Fixed
- Fixed face registration status after removal: removed/reset profiles now correctly show "Not registered", enabling the "Add your face" button so employees can re-register.
- Added administrator face profile reset/remove action in the admin registrations screen (Done tab), allowing admins to reset an employee's face so they can register again.

### Changed
- Face registration now prevents duplicate submissions while a profile is pending or approved.
- Approved face profiles can be removed from the kiosk before a new registration is captured.
- Employee self-registration shows approval status and submits a removal request for approved profiles.

## [1.3.0] - 2026-09-01

### Added
- **Passkey login (biometric / fingerprint) support.** Employees can now sign in with the device's fingerprint or face instead of a password, and set up a passkey from Settings → "Set up biometric login (passkey)". Built on the existing backend `PasskeyHelloAuth` module (WebAuthn) with new sessionless mobile API endpoints (`passkey/login/options`, `passkey/login/verify`, `passkey/register/options`, `passkey/register/verify`) that issue the same JWT session as a normal login.
- New `lib/service/passkey_service.dart` + `lib/api/dio_api/repositories/passkey_repository.dart` (uses the `passkeys` plugin, pinned to 2.17.4 for `package_info_plus` compatibility).
- `LoginStore.savePasskeyUser()` persists a passkey-authenticated session identically to a password login.

## [1.2.3] - 2026-08-31

### Security
- Auth tokens are now stored in platform-secure storage (Android Keystore / iOS Keychain) instead of plaintext SharedPreferences. Existing sessions migrate automatically and a safe fallback keeps login working if secure storage is unavailable (`lib/utils/token_storage.dart`, +6 unit tests).

### Fixed
- Kiosk now sends device-health heartbeats every 60s — they were implemented but never scheduled, so registered kiosks always appeared offline in the admin console.

### Changed
- Gradle wrapper upgraded to 8.14.1 (removes the “Gradle 8.13 will be dropped” warning) for the employee app and the kiosk.

### Added
- `docs/MVP_LAUNCH_ANALYSIS.md` — market-launch pain/gap analysis and prioritized roadmap.

## [1.2.2] - 2026-08-31

### Fixed
- Kiosk face scan no longer accepts every face: on-device matching now uses a calibrated strict distance threshold, a nearest-neighbour margin (ambiguous scans are rejected), a frontal-pose gate and a liveness (eyes-open) gate, and requires exactly one face in frame. Previously the permissive 0.32 threshold accepted virtually any face as a registered employee.

## [1.2.1] - 2026-08-31

### Added
- Kiosk face-scan result now matches the product poster: green check, "Face Verified", "Attendance Marked", a live timestamp and "Welcome <Name>!".
- Kiosk screens now show a TT Staff Pro branded footer ("TT STAFF PRO | ttstaffpro.in") together with the app version.

## [1.2.0] - 2026-08-31

### Added
- New **Face Attendance Admin** console (Settings → Face Attendance Admin) with six tabs: Dashboard, Audit Log, Failed, Spoof, Devices and Settings.
- Backend endpoints now fully wired and verified on the live server: `admin/dashboard`, `admin/audit-log`, `admin/failed-recognitions`, `admin/spoof-events`, `admin/devices/health`, `admin/settings` (GET/PUT, DB-persisted), `admin/self-registration/audits`, `admin/profiles/{id}/re-enroll`, `self/refresh`, `device/events/{eventUuid}`.

### Fixed
- `admin/profiles/{id}/show|approve|reject|reset|re-enroll` previously returned 404 because implicit route-model binding did not resolve the tenant-scoped profile — now resolved explicitly per request.
- Dashboard, audit, failed, spoof, device and settings models now parse the backend's snake_case payloads (`present_employees`, `confidence_score`, `approval_status`, ...) and handle the Laravel paginator (`data.data`) shape.
- `updateSettings` now sends a snake_case body so the server accepts it.

## [1.1.10] - 2026-08-31

### Fixed
- Kiosk attendance report now renders date & time in Asia/Kolkata, so a scan made just after midnight is no longer shown as the previous day.
- After a successful scan the kiosk holds the result for 20 seconds before re-arming, so the same face is not captured again immediately.
- Added server-side 20s cooldown so lingering faces cannot flip check-in/check-out state within seconds.

## [1.1.9] - 2026-08-31

### Fixed
- Admin "Done / Pending" face-registration screen: the Approved and Rejected tabs were empty because the profile `status` filter used values (`approved`/`rejected`) that do not exist in the `status` column — it now queries `active`/`inactive`.
- Self face-registration screen: `FaceEligibility` and `OwnFaceProfileStatus` now parse the snake_case payload (`can_register`, `employee_id`, `approval_status`, `created_at`, ...) so the status card shows the real registered / approved state instead of always "Not registered".

## [1.1.8] - 2026-08-31

### Fixed
- `FaceProfileSummary` now parses both snake_case and camelCase admin-profiles payloads (`employee_id`, `approval_status`, ...) with int-tolerant ids, so the kiosk can tell which employees already have a registered face.
- `getAdminProfiles` now unwraps both the `{ profiles: [...] }` body and the Laravel paginator (`data.data`) shape returned by the server.

## [1.1.7] - 2026-08-31

### Fixed
- `RecognitionUploadResult` now parses both snake_case and camelCase event payloads (`attendance_action`/`attendance_id`), so the kiosk can display the actual check-in / check-out action returned by the server.
- `uploadRecognitionEvent` surfaces the ApiResponse top-level `message` so the kiosk can show the server's human-readable result.

## [1.1.6] - 2026-08-31

### Fixed
- Kiosk employee model now parses face-registration status (faceRegistered / face_registered / hasFace / has_face / isRegistered), so the picker can tell registered from unregistered staff.
- Added `copyWith` on `KioskEmployee` so the kiosk can enrich employees with approved-profile status without mutating the source list.
- Added regression coverage for face-registration status parsing.

## [1.1.5] - 2026-08-31

### Fixed
- Kiosk attendance report parsing now accepts both camelCase and snake_case server payloads, so staff names and attendance timestamps are no longer dropped when the backend returns `employee_name`, `check_in`, `check_out`, or `marked_at`.
- The daily attendance list now clearly shows each staff member's full name and exact date/time record, making it obvious who marked attendance and when.
- Added regression coverage to protect the attendance report against future payload mismatches.

## [1.1.4] - 2026-08-30

### Fixed
- `KioskEmployee` parsing now tolerates `employee_id` arriving as a numeric
  string (not just int) so the kiosk employee picker cannot crash on a
  serialization mismatch.

### Added
- Repository test covering `kioskEmployees` snake_case + string-id parsing.

## [1.1.3] - 2026-08-30

### Fixed
- Camera preview/capture no longer hardcodes a 90° rotation — it now derives
  from the device's sensor orientation, fixing sideways/upside-down face images
  on real devices (self face registration flow).

## [1.1.2] - 2026-08-30

### Added
- Face Attendance integration: employee self-registration + admin approval screens (`FaceRegistrationScreen`, `FaceRegistrationAdminScreen`).
- Kiosk models + updated `FaceAttendanceRepository` (profile-package download, kiosk endpoints).
- Tests for face profile snake_case/camelCase parsing (`face_profile_parse_test.dart`).

### Changed
- Bumped `mobile_scanner` to `^7.2.0` and `google_mlkit_face_detection` to `^0.15.1`.
- Login store/screen, settings, home, splash & QR scanner updated for face-attendance entry points.
- `.gitignore` now excludes root `*.apk`/`*.aab`, `android/build/`, `ssh-config.ttstaffpro` and the standalone `/apps/` sub-apps (tracked in their own GitHub repos).

### Fixed
- Face profile parsing now handles snake_case API responses.

## [1.1.0] - 2026-04-22

### Changed
- Bumped app version to `1.1.0+0`.

## [5.0.4] - 2026-04-22

### Fixed
- **Payroll Module**: Corrected Salary Structure API route to use `payroll/salary-structure`, resolving `Resource not found` on Salary Structure screen.
- **Localization Compile Issue**: Fixed Vietnamese locale class closing-brace placement that could break debug build in recent changes.

### Changed
- Bumped app version to `5.0.4+7`.

## [5.0.3] - 2026-04-20

### Fixed
- **Actual Time Report**: Fixed overtime calculation bug where `lateCheckoutMinutes` and `actualBreakMinutes` were erroneously treated precisely as hours if provided via the API. Ensure standard conversion to hours when processing.

## [5.0.1] - 2026-04-02

### Added
- **Attendance Module**: Integrated V1 mobile-optimized API for Attendance.
- **Actual Time Report**: Added new `ActualTimeReportModel` and screen for detailed attendance reporting.
- **Release Assets**: Automatic build of signed APK and AAB for GitHub releases.

### Fixed
- **Payroll Module**: Corrected 404 errors by aligning with V1 API endpoints (Payroll Records, Payslip, Salary Structure).
- **Data Mapping**: Updated multiple screens to handle snake_case JSON from the new API.
- **UI/UX**: Refactored navigation bar and design system markers for better consistency.
- **App Store Fixes**: Addressed compilation and lint errors across Loan, Expense, and Leave modules.

### Changed
- Updated `pubspec.yaml` dependencies and configuration.
- Enhanced `android_beta.yml` workflow for better GitHub Release integration.


## [2026-01-18]

### Added
- **Signed App Bundle Build**: Successfully built signed Android App Bundle (`.aab`).
    - **Keystore**: Generated `android/app/upload-keystore.jks`.
        - Alias: `upload`
        - Passwords: `android`
    - **Configuration**: Created `android/key.properties` for signing credentials.
    - **Build Command**: `flutter build appbundle --release --obfuscate --split-debug-info=./coverage/html`
    - **Artifact**: `build/app/outputs/bundle/release/app-release.aab` (Size: ~85.9MB)
- **Documentation**: Added build checklist and project path to README.
- **Project Management**: Added `PROJECT_MANAGEMENT.md`, `CONTRIBUTING.md`, and GitHub issue templates.
- **Automation**: 
    - Configured **Dependabot** (`.github/dependabot.yml`) for weekly dependency updates.
    - Configured **CodeRabbit** (`.coderabbit.yaml`) for AI code reviews.
