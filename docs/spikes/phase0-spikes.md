# Phase 0 spike results (2026-11-25)

Machine: Pop!_OS 24.04, Flutter 3.50.1 (Dart 3.14.0). No local Android
emulator is used (ADR-005).

| Spike | Question | Status | Result |
|---|---|---|---|
| A · Materials | Can blurred glass bars scroll at 60 fps? | ✅ Linux · ⏳ low-end Android | Linux profile run (below): 0 missed frames at 120 Hz with blur on. Android still needs a physical phone. |
| B · FTS5 | Does SQLite FTS5 work through Drift? | ✅ Host + Linux desktop · ⏳ Windows/macOS/Android (CI) | Linux desktop via `drift_flutter`: SQLite 3.54.1, all checks pass. `test/spikes/fts5_spike_test.dart` passes: `porter unicode61 remove_diacritics 2`, bm25 column weights, `snippet()`, prefix and stemmed queries, diacritics. Per-OS check (`integration_test/fts5_platform_test.dart`) runs in `build.yml` on Linux, Windows, macOS and the CI Android emulator; Windows, macOS and Android run in `build.yml`. |
| C · Notifications | Can we schedule a single daily reminder on every OS? | ✅ Desk study (plugin source) | See below. |
| D · Motion | Do Apple-style springs + gestures feel right? | ✅ Built & tested · ⏳ hand tuning | `lib/design/motion/app_motion.dart` (AppSpring tokens, projection, rubber-band) with 11 unit tests; `lib/spikes/motion_spike.dart` (card swipe, sheet detents, image dismiss) with 9 widget tests incl. reduced motion and screen-reader actions. Needs a feel check on a real phone/trackpad: `flutter run -t lib/spikes/main_spikes.dart -d <device>`. |

## Spike A — Linux results (profile mode)

Machine: 1920×1080 @ 120 Hz (8.3 ms frame budget), Intel UHD + RTX 3050
laptop GPU. 278 frames per run: a long lesson-like list scrolled under a
blurred top bar and a floating capsule tab bar (σ 24 + saturation 1.8).

| Metric (ms) | Blur on | Blur off |
|---|---|---|
| Raster avg / p90 / p99 | 2.27 / 3.27 / 3.71 | 1.66 / 2.42 / 3.08 |
| Raster worst | 6.66 | 4.01 |
| Build avg / worst | 0.63 / 2.23 | 0.65 / 2.40 |
| Missed frames (build / raster) | 0 / 0 | 0 / 0 |

Decision: glass materials **on by default on desktop**. Blur costs about
0.6 ms of raster per frame on average. Low-end Android is still unmeasured,
so the Android default waits for a physical-device run (same command with
`-d <device-id>`). Keep the solid fallback (Reduce transparency) for all
platforms.

## Spike C — flutter_local_notifications 23.0.4 findings

| Platform | `zonedSchedule` | `cancel` | Consequence for the plan (§13) |
|---|---|---|---|
| Android | ✅ (`AndroidScheduleMode.inexactAllowWhileIdle`) | ✅ | As planned: inexact alarms, no exact-alarm permission. |
| macOS | ✅ (UNUserNotificationCenter) | ✅ | As planned. |
| Windows | ✅ OS-scheduled toast (fires with the app closed) | ⚠️ **no-op unless the app has package identity (MSIX)** | Ship Windows as **MSIX** so "cancel + reschedule one reminder" works. Unpackaged dev builds may show a stale reminder. |
| Linux | ❌ silently ignored (no Linux branch in `zonedSchedule`) | ✅ | Reminders only while the app runs (in-app timer + `show()`), as the plan already assumed. |

Windows also has no repeating notifications (`periodicallyShow` throws), which
our single-shot `ReminderPlanner` design does not need.

## Other Phase 0 findings

- **Flutter 3.50 split Material and Cupertino into packages.** The template
  depends on `material_ui`; `package:flutter/cupertino.dart` is deprecated in
  favour of `cupertino_ui`. The Apple-style components that wrap Cupertino
  widgets (switch, sliding segmented control, date picker) need
  **`cupertino_ui` — not yet approved/added** (ADR-001).
- **Linux toolchain:** `flutter doctor` reported OK, but CMake failed with
  `cannot find -lstdc++` until `libstdc++-14-dev` was installed (done).
- **Database location:** `drift_flutter` defaults to the *Documents* folder
  (`~/Documents` on Linux). Phase 2 must pass
  `DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory)` so
  the app never writes into the user's Documents.

## Still open

- Spike A on a low-end **physical** Android phone (never a local emulator):
  `flutter drive --profile -d <device-id> --driver=test_driver/perf_driver.dart --target=integration_test/blur_perf_test.dart`
- Spike B on Windows, macOS and Android: runs in `build.yml` once the repo is on GitHub.
- Spike D hand tuning: `flutter run -t lib/spikes/main_spikes.dart -d linux` (trackpad) or a phone.
