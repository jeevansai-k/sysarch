# Sysarch installation files

Built installers for Sysarch 1.0.0 (commit `c4d5971`: Phase 2 + Block icon + fixes + Linux freeze fix + slide-in Contents). The binaries themselves
are **not committed** to git (see `.gitignore`); this README is.

| File | Platform | How to install |
|---|---|---|
| `Sysarch-1.0.0.apk` | Android 7.0+ (arm64, armv7, x86_64) | Copy to the phone and open it (allow "Install unknown apps"), or `adb install Sysarch-1.0.0.apk` |
| `sysarch_1.0.0_amd64.deb` | Debian / Ubuntu / Pop!_OS (x86_64) | `sudo apt install ./sysarch_1.0.0_amd64.deb` — then open **Sysarch** from the app menu |
| `Sysarch-1.0.0-x86_64.AppImage` | Any modern x86_64 Linux | `chmod +x Sysarch-1.0.0-x86_64.AppImage && ./Sysarch-1.0.0-x86_64.AppImage` |
| `Sysarch-1.0.0-windows-x64.zip` | Windows 10/11 (x64) | Unzip, open the `Sysarch` folder and run `sysarch.exe` (keep the DLLs and `data` folder next to it) |

## Notes

- **Android signing:** the APK is signed with the development (debug) key so
  it installs for testing. A Play Store build needs a real signing key
  (Phase 6, decision D8). Uninstall it before installing a differently signed
  build.
- **Windows:** this is a portable build from CI (GitHub Actions, `build.yml`).
  It is not code-signed, so SmartScreen may warn on first run. A setup
  installer (and MSIX, needed for reliable reminders) comes in Phase 6.
- **Linux .deb** installs to `/opt/sysarch` with a `sysarch` command and a
  menu entry. Remove with `sudo apt remove sysarch`.
- **Data:** lessons are bundled; progress is stored locally (Linux:
  `~/.local/share/dev.sysarch.app/`). Nothing is sent anywhere.
- Verify downloads with `sha256sum -c SHA256SUMS`.

## Rebuilding

```bash
flutter build apk --release
flutter build linux --release
packaging/linux/build_deb.sh
packaging/linux/build_appimage.sh /path/to/appimagetool-x86_64.AppImage
```

Windows: download the `sysarch-windows` artifact from the latest successful
Build run on GitHub Actions.

Content: *The System Design Primer* by Donne Martin, CC BY 4.0. Sysarch is not
affiliated with or endorsed by the original author.
