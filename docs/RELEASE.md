# Releasing Sysarch

Publishing anything (a store upload, a public GitHub release) needs Jeevan's
explicit yes first.

## 1. Before a release

1. `flutter analyze && flutter test` pass, and CI is green on `main`.
2. Bump `version:` in `pubspec.yaml` (for example `1.1.0+2`; the number after
   `+` must grow for every Play upload), `appVersion` in
   `lib/core/app_info.dart`, and `msix_version` in `pubspec.yaml`.
3. Try the build on real hardware: an Android phone, plus the desktop you use.
   Check onboarding, a lesson, a review session, a reminder and notes export.

## 2. Build everything

Push a version tag. `.github/workflows/release.yml` builds every installer and
attaches them, with `SHA256SUMS`, to a **draft** GitHub release:

```bash
git tag v1.0.0
git push origin v1.0.0
```

| Platform | Files | Signed when these secrets exist |
|---|---|---|
| Android | `.aab` (Play) and per-ABI `.apk` | `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` |
| Windows | `.msix` and a portable `.zip` | `WINDOWS_CERT_BASE64`, `WINDOWS_CERT_PASSWORD`, `WINDOWS_PUBLISHER` (must match the certificate subject, e.g. `CN=…`) |
| macOS | `.dmg` (signed, notarized, stapled) | `MACOS_CERT_BASE64`, `MACOS_CERT_PASSWORD`, `MACOS_SIGN_IDENTITY`, `APPLE_ID`, `APPLE_TEAM_ID`, `APPLE_APP_PASSWORD` |
| Linux | `.deb` and `.AppImage` | not signed |

Without the secrets the builds still succeed: Android uses the debug key
(fine for testing, not for Play), Windows and macOS are unsigned and the OS
warns on first run.

Review the draft release, then publish it by hand.

## 3. Signing accounts (decision D8)

- **Android:** create an upload key once and keep it safe:
  `keytool -genkey -v -keystore upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`.
  Locally, put `storeFile`, `storePassword`, `keyAlias`, `keyPassword` in
  `android/key.properties` (git-ignored). For CI, store `base64 -w0 upload.jks`
  as `ANDROID_KEYSTORE_BASE64`. Enrol in Play App Signing.
- **macOS:** an Apple Developer account and a *Developer ID Application*
  certificate exported as `.p12`. Notarization uses an app-specific password.
- **Windows:** a code-signing certificate (`.pfx`), or upload the unsigned
  MSIX to the Microsoft Store, which signs it.

## 4. Local packaging

```bash
flutter build linux --release && packaging/linux/build_deb.sh
packaging/linux/build_appimage.sh /path/to/appimagetool-x86_64.AppImage
flutter build macos --release && packaging/macos/build_dmg.sh       # on a Mac
flutter build windows --release && dart run msix:create --build-windows false   # on Windows
flutter build appbundle --release                                   # Play upload
```

Outputs go to `installation files/` (binaries are git-ignored).

## 5. Platform notes

- **Reminders:** Android, iOS and macOS schedule them with the OS. Linux and
  Windows show them from an in-app timer while Sysarch is running.
- **Android permissions:** notifications (asked when the learner turns on
  reminders) and boot-completed (to restore the pending reminder).
- **Privacy:** no network calls. Usage events are queued only after opt-in
  and go to a no-op sink (D7). No crash reporting in v1.

## 6. After publishing

Update `installation files/README.md` and `SHA256SUMS`, the Notion project
page, and the store listings (`docs/store/listing.md`).
