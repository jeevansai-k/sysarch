# Sysarch installation files

Locally built installers land in this folder. The binaries are **not
committed** (see `.gitignore`); this README and `SHA256SUMS` are.

Official builds come from the tag-driven release workflow and are attached to
the [releases page](https://github.com/jeevansai-k/sysarch/releases). See
[docs/RELEASE.md](../docs/RELEASE.md).

| File | Platform | How to install |
|---|---|---|
| `Sysarch-<version>-arm64-v8a.apk` | Android 7.0+ | Open it on the phone (allow "Install unknown apps"), or `adb install <file>` |
| `sysarch_<version>_amd64.deb` | Debian / Ubuntu / Pop!_OS | `sudo apt install ./sysarch_<version>_amd64.deb` |
| `Sysarch-<version>-x86_64.AppImage` | Any x86_64 Linux | `chmod +x <file> && ./<file>` |
| `Sysarch-<version>.msix` | Windows 10/11 | Double-click and choose Install |
| `Sysarch-<version>-windows-x64.zip` | Windows 10/11 | Unzip and run `sysarch.exe` (keep the DLLs and `data` folder) |
| `Sysarch-<version>.dmg` | macOS | Drag Sysarch to Applications |

## Notes

- **Signing:** without the signing secrets (decision D8) Android builds use
  the debug key, and Windows and macOS builds are unsigned, so the OS may warn
  on first run. Uninstall a differently signed Android build first.
- **Data** stays on the device (Linux: `~/.local/share/dev.sysarch.app/`).
  Nothing is sent anywhere.
- Verify downloads with `sha256sum -c SHA256SUMS`.

## Rebuilding locally

```bash
flutter build apk --release --split-per-abi
flutter build linux --release
packaging/linux/build_deb.sh
packaging/linux/build_appimage.sh /path/to/appimagetool-x86_64.AppImage
flutter build macos --release && packaging/macos/build_dmg.sh      # on a Mac
```

Content: original Sysarch course material. The books it builds on are cited
by chapter for further reading; Sysarch is not affiliated with their authors
or publishers.
