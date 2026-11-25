# Sysarch

Offline-first app for learning system design, built from
[donnemartin/system-design-primer](https://github.com/donnemartin/system-design-primer)
(CC BY 4.0). Flutter for Android, Windows, macOS and Linux with an
Apple-style design system.

- Plan: [plan.md](plan.md) · Rules: [claude.md](claude.md)
- Decisions: [docs/adr](docs/adr) · Spike results: [docs/spikes](docs/spikes)
- Content pipeline: [tool/content_pipeline](tool/content_pipeline/README.md)

## Setup

```bash
git clone https://github.com/donnemartin/system-design-primer.git resource/system-design-primer
git -C resource/system-design-primer checkout "$(jq -r .upstreamCommit tool/content_pipeline/config/content.lock.json)"
flutter pub get
```

## Everyday commands

```bash
flutter analyze && flutter test
dart run tool/content_pipeline/bin/build_content.dart
flutter run -t lib/spikes/main_spikes.dart -d linux   # Phase 0 motion/blur prototypes
```

Android: test on a physical phone or in CI only — never a local emulator
(docs/adr/005).
