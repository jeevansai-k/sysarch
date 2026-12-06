# Sysarch — full project context (updated 2026-12-06)

Everything a new session (human or Claude) needs to continue. Mirrors the
Notion project page "Sysarch — Project Context".

## 1. What Sysarch is

- Offline-first system design course: 337 original lessons in 9 parts and
  57 modules, built on four books (*Designing Data-Intensive Applications*;
  *System Design Interview* Vol. 1 and 2; *Software Engineering at Google*).
  Books are cited by chapter only. Hard rule: no copied book text, figures or
  close paraphrase (checked with an 8-word overlap tool). Every book section
  is covered (`content/coverage.yaml`, enforced by the build).
- One Flutter codebase for Android, Windows, macOS and Linux, Apple-style design.
- Repo `github.com/jeevansai-k/sysarch` (private). Day-to-day branch
  `wip/course-content`; `main` is fast-forwarded after approval.
  Local `~/sys-des-app`. App ID `dev.sysarch.app`, Dart package `sysarch`.

## 2. Working rules (also in claude.md and Claude memory)

1. After every phase/step: verify, show the result, **wait for Jeevan's
   approval**, then Conventional Commit and push to `main` (never force-push),
   then update the Notion page changelog.
2. No Claude co-author lines in commits.
3. **No Android emulators.** Jeevan tests Android on a physical phone. Use
   host tests and the Linux desktop build otherwise.
4. Ask before adding any dependency not already approved (see §3).
5. Deploying, publishing and force-pushing need an explicit yes in chat.

## 3. Decisions

| # | Decision | Answer |
|---|---|---|
| D5 | Languages v1 | English only |
| D6 | Name / ID | Sysarch / `dev.sysarch.app` |
| D7 | Analytics | Consent (off by default) + local queue + no-op sink. **No crash reporting in v1.** |
| D8 | Signing accounts | Needed for signed releases: Play upload key, Apple Developer ID, Windows cert (see docs/RELEASE.md) |
| D9 | Native window materials | Optional, not done |
| — | Reminders | One pending reminder: due cards, or a study nudge if nothing is due and you have not studied today |
| — | App icon | Block · Lighter |
| — | Linux display backend | Prefer X11/XWayland, fall back to Wayland (§8) |

D1–D4 concerned the retired System Design Primer content.

**Approved dependencies.** App: material_ui, cupertino_ui, cupertino_icons,
flutter_riverpod 3, go_router, drift + drift_flutter, flutter_local_notifications,
timezone, flutter_timezone, path_provider, url_launcher, super_sliver_list,
share_plus, file_selector. Dev: build_runner, drift_dev, mocktail, msix,
flutter_lints, integration_test. Pipeline: markdown, html, archive, sqlite3,
yaml, crypto, path, highlight. Fonts (OFL): Inter, JetBrains Mono.

## 4. Status

| Area | Status |
|---|---|
| Course content | ✅ 337/337 lessons, 57 quizzes, 24 exercises, 100% book coverage |
| Reader, notes, course engine, SM-2 reviews, quizzes, exams | ✅ |
| Search (Ctrl/Cmd+K), saved lessons | ✅ |
| Streaks, reminders, Insights | ✅ (real-device reminder delivery on Android/macOS unverified) |
| Onboarding, privacy consent, reminder ask after first review | ✅ |
| Notes export (Markdown) and swipe-delete with undo | ✅ |
| Release prep: Android signing + splash, MSIX, DMG script, `release.yml`, docs | ✅ configured; signed builds wait on D8 |
| Screen-reader audit, device performance profiling | ⏳ needs people/devices |

Detailed plan and checkboxes: `plan.md` §16.

## 5. Architecture

```
Flutter UI (lib/features/*)  →  Riverpod providers (lib/app/providers.dart)
  →  Repositories (lib/data/repositories)  +  pure services (lib/domain/services)
  →  Drift DB (lib/data/db, schema v3)  ←  ContentImporter  ←  assets/content (generated)
                                                            ←  tool/content_pipeline ← content/
```

- `lib/design/` — tokens, theme, glass, motion, components (`showToast` with an
  optional action button, `showPanel`), layout (`AppPage`).
- `lib/features/` — shell, onboarding, today (streak card), learn, reader,
  review, practice (quizzes, exams, exercises, coverage), notes (export,
  swipe-delete), search (search, saved), insights, settings.
- `lib/app/` — providers, startup, `reminders.dart` (`ReminderScheduler`:
  `LocalReminderScheduler` for the app, `NoopReminderScheduler` for tests;
  `ReminderSync` re-plans on start, resume, reviews and settings changes).
- `lib/domain/services/` — `reading_rule` (study day, 04:00 rollover), `sm2`,
  `course_progress`, `streaks`, `reminder_planner`, `notes_markdown`.
- Routes outside the tab shell: `/onboarding` (first launch), `/search`,
  `/saved`, `/insights`, `/settings`.
- Layout: <600 floating tab bar; 600–1023 rail; ≥1024 sidebar + split view.

## 6. Content pipeline

- Sources: `content/course.yaml`, `content/modules/*.yaml`, `content/lessons/<module>/*.md`,
  `content/coverage.yaml`. Output (committed): `assets/content/`.
- Build: `cd tool/content_pipeline && dart run bin/build_course.dart`
  (`--check` in CI). Lints: ≥700 prose words, ≥2 checks and ≥6 quiz questions
  per lesson/module, prereqs only to earlier lessons, refs use coverage names.
- Originality: `dart run bin/check_originality.dart <booktext dir>` (book text
  extracts are never committed).

## 7. Data model and rules

- Content tables are rebuilt when content changes; user tables (card_states,
  review_log, section_reads, topic_visits, quiz_attempts, exercise_progress,
  bookmarks, notes, daily_activity, recent_searches, settings, analytics_queue)
  are never dropped. FTS5 `search_index`.
- Read rule: end of section seen and time ≥ min(60 s, 30% of reading time at
  200 wpm), or manual mark. Study day rolls over at 04:00.
- Streak: a day counts with a review, a section read, a quiz answer or a
  finished exercise (`daily_activity`).
- Settings live in the `settings` key/value table. A fresh install (empty
  table) is not onboarded; older installs with saved settings skip onboarding.
- Analytics: events only after consent, coarse props only, withdrawing clears
  the queue and install ID. Sink is a no-op.

## 8. Known issues and gotchas

- **Linux/COSMIC:** native Wayland stalls after one frame; `linux/runner/main.cc`
  prefers X11. For UI checks from Claude's shell use Xephyr `:5`, python-xlib
  XTest clicks and `import -window root` screenshots, with `HOME` pointed at a
  scratch folder for a fresh install.
- **Reminders:** Android/iOS/macOS use OS scheduling (inexact on Android).
  Linux and Windows use an in-app timer while the app runs; the plugin does
  not support launch details there (handled).
- **Riverpod 3:** never use `ref` in `dispose`/`onDispose`.
- **Android:** compileSdk 37 + desugaring; JDK 21. Release signing reads
  `android/key.properties` or `SYSARCH_KEYSTORE_*` env vars, else the debug key.
- **CI:** `ci.yml` (format, analyze, tests, content check) and `build.yml`
  (all four platform builds plus desktop integration tests). The Android
  emulator job was removed on 2026-12-06. Goldens are local only.
- Scratch folders can be wiped; re-download appimagetool when needed.

## 9. Quality

- 185 Dart tests (domain, repositories, widget flows, accessibility guidelines
  on every screen, goldens) + pipeline tests + 2 integration tests.
- `flutter analyze` and `dart format` clean.

## 10. Installers

`release.yml` builds AAB/APKs, deb/AppImage, MSIX/zip and DMG into a draft
GitHub release on a `v*` tag. See `docs/RELEASE.md`. Local outputs go to
`installation files/` (binaries git-ignored).

## 11. Next steps

1. Install on a physical Android phone: onboarding, a lesson, reviews, a
   reminder firing, notes export through the share sheet.
2. Screen-reader passes (TalkBack, VoiceOver, Narrator, Orca) and device
   profiling (startup, scroll).
3. D8 accounts, then a first tagged release (needs Jeevan's yes to publish).
4. Optional: glossary content, native window materials (D9), Windows OS
   scheduling for reminders in the MSIX build.
