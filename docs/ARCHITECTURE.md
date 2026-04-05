# Architecture note (assessment)

## State management: **flutter_bloc** (plus **Provider**)

- **Bloc/Cubit** is used where the assessment explicitly asked for a testable, event-driven model:
  - `ChimeEventLogCubit` — ring buffer of the last 50 native→Flutter bridge events; light de-duplication to avoid spam from duplicate platform callbacks.
  - `SessionPhaseCubit` — coarse **meeting connection phase** (`idle`, `joining`, `connected`, `reconnecting`, `disconnected`, `failed`) and **reconnect attempt counting** for the diagnostics panel and reconnect banner.
- **Provider** retains the AWS demo’s **`ChangeNotifier`** pieces (`MeetingViewModel`, `JoinMeetingViewModel`, `MethodChannelCoordinator`) to avoid rewriting the entire video/tile UI in one pass. This is a pragmatic split: **Bloc owns cross-cutting observability and lifecycle hints**; **Provider owns meeting tile/attendee UI** ported from the official sample.

**Trade-off:** Two state systems increase mental overhead but shorten time-to-green while still satisfying the “Bloc with justification” requirement and keeping the Chime observer graph stable.

## Layering

| Layer | Responsibility |
|--------|----------------|
| **UI** | `lib/app/*`, `lib/views/*` — Material 3 lobby, meeting UI, overlays (banner, diagnostics, log). |
| **Meeting orchestration** | `MeetingViewModel`, `JoinMeetingViewModel`, `MethodChannelCoordinator` — permissions, join JSON to native, tile/attendee mapping. |
| **Platform bridge** | `android/.../chime/flutterdemo/*`, `ios/Runner/*.swift` — Amazon Chime mobile SDKs, observers, platform views (`videoTile`). |
| **Backend / session API** | `lib/meeting_api/*` — Dio client, DTOs, error mapping to `MeetingApiException` and user-visible strings. |

## Chime integration design

- **Single method channel** name preserved from the AWS sample for compatibility: `com.amazonaws.services.chime.flutterDemo.methodChannel`.
- **Join** sends a **flat map** of meeting + attendee fields expected by the native `join` implementation (same shape as the original demo’s `joinInfoToJSON`).
- **Video** uses the sample’s **platform view** factory id: `videoTile`.

## Token / session lifecycle

1. Flutter calls assessment `POST /meetings` → receives **meeting** + **attendee** + **join token** (short-lived).
2. Flutter passes meeting descriptors + join token to **native** Chime `DefaultMeetingSession` / iOS equivalent.
3. **Stop / leave** calls native `stop`, which tears down the session and nulls native singletons (AWS demo pattern).
4. **Rejoin** = new `POST /meetings` with `type` + `meeting_id` → **new join token** → native join again.

**Security:** API keys and join tokens are **not** logged in release builds; debug logs redact join payloads where noted in code paths.

## Reconnect strategy

- **Signal source:** Android `AudioVideoObserver` and iOS `MyAudioVideoObserver` forward `connectionBecamePoor`, `connectionRecovered`, `audioSessionDidDrop`, `audioSessionStartedConnecting`, and `audioSessionStarted` to Flutter via the existing channel.
- **Flutter:** `SessionPhaseCubit` maps those strings to UI state (banner + counters). This does **not** replace Chime’s internal reconnection logic; it **surfaces** it for the assessment’s observability and “state discipline” requirements.
- **Bounded retries / stale session:** Full policy (exponential backoff, stale token refresh) belongs in a dedicated service; current code focuses on **visibility** and **non-blocking UI** during churn. Document as a known limitation for reviewers.

## Known limitations

- **Switch camera:** Not wired end-to-end in native MethodChannel in this submission; the AWS sample UI also focused on mute/video on/off. Add a `switchCamera` channel method backed by `DefaultCameraCapture` / device APIs if required for a final interview deep-dive.
- **Active speaker / volume streams:** Not exposed from native in this port; would require extra observer wiring into the bridge.
- **iOS build:** Requires `pod install` and compatible Chime pods on a Mac host; Windows CI cannot compile iOS binaries.
- **Assessment demo matrix:** Backgrounding, permission denial, and late join are **supported by architecture** (state + observers) but must be **demonstrated** in your recorded video on real devices.

## Native troubleshooting (example)

If Android video tiles are black: verify **hardware acceleration**, **CAMERA** permission, and logcat for `Chime` / `flutter` tags; compare `MeetingSessionManager.startMeeting` observer registration vs. your modified `AudioVideoObserver` (ensure no double-stop of observers on benign events).
