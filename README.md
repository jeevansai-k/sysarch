# Sysarch

Offline-first system design course: 337 original lessons in 9 parts, built on
*Designing Data-Intensive Applications*, *System Design Interview* Vol. 1 and
Vol. 2 and *Software Engineering at Google* (cited by chapter; no book text is
copied). Spaced-repetition reviews, quizzes, design exercises, notes, search,
streaks and reminders. Flutter for Android, Windows, macOS and Linux with an
Apple-style design system.

- Plan: [plan.md](plan.md) · Rules: [claude.md](claude.md) · Context: [docs/CONTEXT.md](docs/CONTEXT.md)
- Course: [docs/CURRICULUM.md](docs/CURRICULUM.md) · Decisions: [docs/adr](docs/adr)
- Releasing: [docs/RELEASE.md](docs/RELEASE.md) · Store text: [docs/store/listing.md](docs/store/listing.md)

## Setup

```bash
flutter pub get
```

## Everyday commands

```bash
flutter analyze && flutter test
(cd tool/content_pipeline && dart run bin/build_course.dart)   # rebuild course content
flutter run -d linux
```

Android: test on a physical phone or in CI only, never a local emulator
(docs/adr/005).
