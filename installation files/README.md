# Sysarch installation files

Installers for **Sysarch 1.0.0**. The binaries are **not committed** to git
(see `.gitignore`); this README and `SHA256SUMS` are. The same files are
attached to the [v1.0.0 release](https://github.com/jeevansai-k/sysarch/releases/tag/v1.0.0).

| File | Platform | How to install |
|---|---|---|
| `Sysarch-1.0.0-arm64-v8a.apk` | Android 7.0+, most phones | Open it on the phone (allow "Install unknown apps"), or `adb install <file>` |
| `Sysarch-1.0.0-armeabi-v7a.apk` | Android 7.0+, older 32-bit phones | Same as above |
| `Sysarch-1.0.0-x86_64.apk` | Android on x86_64 (Chromebooks) | Same as above |
| `Sysarch-1.0.0-universal.apk` | Any Android 7.0+ device | Same as above (larger download) |
| `sysarch_1.0.0_amd64.deb` | Debian / Ubuntu / Pop!_OS | `sudo apt install ./sysarch_1.0.0_amd64.deb` |
| `Sysarch-1.0.0-x86_64.AppImage` | Any x86_64 Linux | `chmod +x <file> && ./<file>` |
| `Sysarch-1.0.0.msix` | Windows 10/11 | See the Windows note below |
| `Sysarch-1.0.0-windows-x64.zip` | Windows 10/11 | Unzip and run `sysarch.exe` (keep the DLLs and `data` folder) |
| `Sysarch-1.0.0.dmg` | macOS | Open it and drag Sysarch to Applications |

Verify downloads with `sha256sum -c SHA256SUMS`.

## Signing (decision D8)

No signing accounts are set up yet, so:

- **Android** APKs are signed with the development (debug) key. They install
  and update each other fine; uninstall them before installing a Play build.
- **Windows** MSIX is signed with the `msix` tool's test certificate, which
  Windows does not trust by default, so it may refuse to install it. Use the
  portable zip instead, or trust the certificate first. SmartScreen may warn
  on first run of `sysarch.exe`: choose *More info → Run anyway*.
- **macOS** DMG is not signed or notarized: right-click Sysarch in
  Applications and choose *Open* the first time.

## Where each file comes from

- Android, `.deb` and AppImage: built locally from commit `9bbd02f`
  (`flutter build apk --release`, `packaging/linux/*.sh`).
- MSIX, Windows zip and DMG: built by the release workflow on GitHub Actions
  from the same app code (Windows and macOS cannot be built on Linux).

## Rebuilding

```bash
flutter build apk --release --split-per-abi && flutter build apk --release
flutter build linux --release
packaging/linux/build_deb.sh
packaging/linux/build_appimage.sh /path/to/appimagetool-x86_64.AppImage
```

Windows and macOS: run the **Release** workflow on GitHub Actions (or push a
`v*` tag) and download its `release-windows` and `release-macos` artifacts.
See [docs/RELEASE.md](../docs/RELEASE.md).

Data stays on the device (Linux: `~/.local/share/dev.sysarch.app/`). Nothing
is sent anywhere.
