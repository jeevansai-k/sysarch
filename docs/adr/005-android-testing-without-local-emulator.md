# ADR-005: Android testing without a local emulator

- Status: Accepted (2026-11-25)
- Context: Android Studio virtual devices fail to load on the owner's machine
  and freeze it. Local emulators must not be used.
- Decision: Android is verified through
  1. `flutter test` (logic, widgets, goldens) on the host;
  2. a **physical phone** over adb (USB or Wireless debugging) when connected —
     `flutter run -d <device-id>`, `flutter drive -d <device-id>`;
  3. the **Android emulator job in GitHub Actions** (`build.yml`,
     `reactivecircus/android-emulator-runner`) for integration tests;
  4. Linux desktop runs for interactive UI checks.
  Never run `flutter emulators --launch`, `emulator -avd`, or target an AVD.
- Consequences: Android-only behaviour (notification permissions, predictive
  back, blur cost on low-end GPUs) is confirmed on a physical device or in CI.
