# CricketPro Live (Flutter starter)

An offline-first Android/iPhone cricket scorer with local team/player management, manual ball-by-ball scoring, undo, saved score summaries, and local video replay clips.

## Requirements
- Flutter stable SDK (3.22+ recommended)
- Android Studio + Android SDK for Android builds
- Xcode on macOS for iPhone builds (iOS apps cannot be compiled/sign-installed on Windows)
- A physical phone is recommended for camera testing

## Install and run
1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Extract this project and open a terminal in `CricketProLive`.
3. Run:
   ```bash
   flutter doctor
   flutter pub get
   flutter run
   ```
4. Select an Android device or iPhone simulator/connected iPhone.

## Build
- Android APK: `flutter build apk --release`
- Android App Bundle: `flutter build appbundle --release`
- iOS: `flutter build ios --release` (requires macOS + Xcode; configure signing in Xcode)

## Permissions
### Android
Add inside `android/app/src/main/AndroidManifest.xml` under the manifest element:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```
The camera plugin may add required camera declarations through its manifest. Keep the generated Flutter manifest content.

### iOS
Add to `ios/Runner/Info.plist` inside the main dict:
```xml
<key>NSCameraUsageDescription</key>
<string>Record cricket replay clips.</string>
<key>NSMicrophoneUsageDescription</key>
<string>Record audio with cricket replay clips.</string>
```
If audio is not needed, camera recording can be configured without audio and microphone permission removed.

## Current implementation notes
- Data is stored locally in SQLite (`cricketpro.db`) and replay MP4 files in the app documents directory. No account or cloud service is used.
- This is a working starter/MVP codebase, not a certified official scoring engine. It currently implements common scoring actions and a basic innings counter.
- No-ball dialog supports 0/1/2/3/4/6 bat runs plus the mandatory one-run penalty and additional extras. Umpire can edit a recorded delivery's type, bat runs, extras, legal-ball status and wicket status from the ball log. Wicket is a generic wicket event; dismissal type, run-out batter selection, strike rotation on odd runs, bowler figures, full batter-by-batter stats, innings switching, and DRS review workflow are recommended next increments.
- Video replay records a clip on demand and lets the user scrub/play it locally. It does not automatically buffer the previous delivery or synchronize video timestamps to balls.
- Test on real devices before distribution. Configure app icons, package identifiers, privacy disclosures, and store signing before publishing.

## Custom six-delivery over rule
This project uses the requested local/custom rule: every recorded delivery increments the over delivery counter, including wide and no-ball. Wide adds exactly one run. No-ball adds zero by default (the no-ball dialog can also record bat runs/additional extras if the scorer selects them). An over ends after six total recorded deliveries, not six legal deliveries. This is a custom format and differs from standard Laws of Cricket.

## Corrected custom umpire and over rules
- An over contains six **legal** balls.
- Umpire marks each delivery as normal, wide, or no-ball.
- Normal deliveries count toward the six legal balls; runs scored by the batsman are added to the team total.
- Wide adds exactly one run to the team total and is not counted as a legal ball; the bowler must bowl another delivery.
- No-ball adds zero runs under this custom rule and is not counted as a legal ball; the bowler must bowl another delivery.
- Over progression occurs only after six legal deliveries. Wide and no-ball events do not advance the legal-ball counter.

## Added planning and team dashboard
- Dashboard navigation for availability polls, team management, virtual toss, scoring and match history.
- Local availability poll captures proposed date, location, weekend yes/no, holiday yes/no, and Available/Maybe/Not available responses.
- Team player list has Captain/Wicketkeeper/Player role selectors and local photo selection UI.
- Virtual toss screen provides a heads/tails coin flip.
- Live weather requires integration with a weather API and network permission; the current screen is a placeholder.
- Online poll sharing, multi-device responses, cloud player-photo storage, durable role persistence, match summary awards and notifications require the online backend phase.


## Updated source handoff (27 Dec 2026)

- `lib/main.dart` uses the standard Flutter Material import (`package:flutter/material.dart`).
- The match database now stores `deliveryCount`, matching the save and history code, and includes a version-1-to-version-2 migration.
- The overs dropdown safely handles a nullable selection.
- Keep the supplied `pubspec.yaml`; do not add `material_ui`.

Validation note: this source package has been statically patched but could not be run through `flutter analyze` or built in this environment because the Flutter/Dart SDK is not installed. The ZIP is source code, not a verified APK.


## Analyzer follow-up patch

Applied fixes for the three diagnostics reported by the user's Flutter 3.47-era analyzer:
- Material import changed to `package:material_ui/material_ui.dart`.
- `DropdownButtonFormField` uses `initialValue` instead of deprecated `value`.
- Camera recording flow checks `mounted` after asynchronous operations before using `BuildContext` or calling `setState`.

Please rerun `flutter analyze lib` in GitHub Actions to verify against the exact Flutter SDK and dependency resolution used by the workflow.


## Required dependency for Flutter 3.47+

The analyzer's Flutter SDK recommends the standalone Material package. `pubspec.yaml` now includes `material_ui: ^1.0.0`, and `lib/main.dart` imports `package:material_ui/material_ui.dart`. Upload BOTH files to the repository at their exact paths:
- `pubspec.yaml` (repository root)
- `lib/main.dart`

After both commits, let GitHub Actions run `flutter pub get` before `flutter analyze lib`.
