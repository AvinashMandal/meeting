# Meeting — 1:1 Chime (Flutter assessment)

Production-style Flutter shell around the [Amazon Chime SDK Flutter demo](https://github.com/aws-samples/amazon-chime-sdk-flutter-demo) pattern: **Method Channel** to Android/iOS native Chime SDKs, plus the **assessment REST API** (`POST /meetings` with JSON body per `Assessment API Documentation`).

## Prerequisites

- Flutter 3.41+ (Dart 3.11+)
- Android Studio / Xcode as usual for Flutter mobile
- Assessment **API key** (header `x-api-key`) — never commit it

## Configuration (no hardcoded secrets)

Pass the key at build/run time:

```bash
flutter run --dart-define=ASSESSMENT_API_KEY=your_key_here
```

Optional base URL override (default matches the assessment doc):

```bash
flutter run --dart-define=API_BASE_URL=https://assess.hipster-dev.com/api --dart-define=ASSESSMENT_API_KEY=your_key_here
```

## Run

```bash
flutter pub get
flutter run --dart-define=ASSESSMENT_API_KEY=your_key_here
```

## Android APK

Debug (verified on this repo):

```bash
flutter build apk --debug --dart-define=ASSESSMENT_API_KEY=your_key_here
```

Release:

```bash
flutter build apk --release --dart-define=ASSESSMENT_API_KEY=your_key_here
```

Output: `build/app/outputs/flutter-apk/app-release.apk`  
Application id: `com.example.meeting` (change in `android/app/build.gradle.kts` for store).

## iOS

1. Install CocoaPods deps:

   ```bash
   cd ios
   pod install
   cd ..
   ```

2. Open **`ios/Runner.xcworkspace`** in Xcode (not `.xcodeproj` alone).

3. Set signing team, then build/run. Pass the same `--dart-define` values via Xcode **Scheme → Run → Arguments → Environment Variables** is *not* the same as dart-define; for command line:

   ```bash
   flutter run --dart-define=ASSESSMENT_API_KEY=your_key_here
   ```

## Flow in the app

1. **Host (agent)** — `Create meeting & join as host` → calls `POST /meetings` with `{ "type": "agent" }`, then joins Chime with returned meeting + attendee.
2. **Guest (client)** — paste **Meeting ID** (UUID) → `{ "type": "client", "meeting_id": "..." }`.
3. **Host rejoin** — same Meeting ID → `{ "type": "agent", "meeting_id": "..." }`.

**Deep link (guest prepopulate):** `chimemeeting://join?meetingId=<UUID>`

## In-app observability (assessment)

- **Event log** (lobby icon + in-call FAB): last **50** native bridge events, de-duplicated lightly, timestamps preserved via structured cubit state.
- **Diagnostics** (in-call FAB): connection phase, reconnect attempt counter, network hint text.
- **Reconnect banner**: driven by `SessionPhaseCubit` when native sends `connectionBecamePoor`, `audioSessionDidDrop`, `audioSessionStartedConnecting`, etc. (wired on **Android** and **iOS** observers in this repo).

## Architecture note

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for state management, layers, token lifecycle, reconnect notes, and limitations.

## Tests

```bash
flutter test
```

## Privacy (store-facing copy)

- **Camera / microphone** are used only for real-time meeting audio/video. Purpose strings live in `ios/Runner/Info.plist` and should be mirrored in Play Console / App Store privacy forms.

## Reference

Local clone of the AWS demo (optional) is ignored as `_chime_ref/` — used only while porting native sources.
