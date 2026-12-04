# Sysarch — full project context (updated 2026-12-02)

Everything a new session (human or Claude) needs to continue. Mirrors the
"Full context dump" section on the Notion project page.

## 1. What Sysarch is

- Offline-first app for learning system design. **Since 2026-12-02** the
  curriculum follows four books (DDIA; System Design Interview Vol. 1 + 2;
  Software Engineering at Google) — see `docs/CURRICULUM.md`. Lessons are
  original Sysarch writing; books are cited by chapter/page only (hard rule: no
  copied book text or figures). Until Content v2 lands, the app still ships the
  System Design Primer content (CC BY 4.0, © 2017 Donne Martin).
- One Flutter codebase → Android, Windows, macOS, Linux. Apple-style design.
- Repo: `github.com/jeevansai-k/sysarch` (private, branch `main`).
  Local: `~/sys-des-app`. App ID `dev.sysarch.app`, Dart package `sysarch`.
- Notion project page: "Sysarch — Project Context" (private, in Jeevan's workspace).

## 2. Working rules (also in claude.md + Claude memory)

1. After every phase/step: verify → show result → **wait for Jeevan's approval**
   → commit (Conventional Commits) + push to `main` (never force-push)
   → update the Notion page.
2. **Never run an Android emulator/AVD locally** (freezes the machine).
   Android testing = physical phone over adb, CI emulator job, or host tests.
3. Ask before adding any dependency not already approved.
4. Deploying/publishing/force-pushing need explicit yes in chat.
5. Pace: stop for approval after each phase.

## 3. Decisions (D1–D10 and later)

| # | Decision | Answer |
|---|---|---|
| D1 | Derived cards/quizzes from repo text | Yes (prunable via `derived_exclude.yaml`) |
| D2 | Hand-written alt text | No — caption fallback "Diagram: …" |
| D3 | Vendor imgur-only images | No — 3 refs caption-only |
| D4 | Commit generated `assets/content/` | Yes (ADR-004) |
| D5 | Languages v1 | English only |
| D6 | Name / ID | Sysarch / `dev.sysarch.app` |
| D7 | Analytics | Consent + local queue + no-op sink (Phase 5) |
| D8 | Signing accounts | Needed in Phase 6 (APK currently debug-key signed) |
| D9 | Native window materials | Optional, Phase 6 |
| D10 | Dependencies | Approved (list below) |
| — | App icon | **Block · Lighter** (isometric block: server-rack face + network face, navy blueprint grid) |
| — | Linux display backend | Prefer X11/XWayland, fall back to Wayland (see §8) |

**Approved dependencies.** App: material_ui, cupertino_ui, cupertino_icons,
flutter_riverpod 3, go_router, drift + drift_flutter, flutter_local_notifications,
timezone, flutter_timezone, path_provider, url_launcher, super_sliver_list,
share_plus, file_selector. Dev: build_runner, drift_dev, mocktail, msix,
flutter_lints, integration_test. Pipeline only: markdown, html, archive, sqlite3,
yaml, crypto, path, highlight (+ external `cwebp`/`dwebp`/`webpinfo`).
Fonts (OFL): Inter 4.1, JetBrains Mono 2.304 (`assets/fonts`, checksums in SOURCES.md).

## 4. Phase status

| Phase | Scope | Status |
|---|---|---|
| 0 | Decisions, spikes, scaffolding, CI | ✅ (`a544894`) |
| 1 | Content pipeline | ✅ (`6ae232e`) |
| 2 | Design system, DB/import, Today, Learn, Reader, Settings | ✅ (`bdd285a`) + follow-ups `ec15085`, `6a5f316`, `c4d5971` |
| 2b | Notes: highlights, notes, saved figures, recall mode | ✅ built 2026-12-02 (awaiting approval) |
| 2c | Course engine (course tab, checks, quizzes, exercises, exams, coverage) | ⏳ **Next** |
| C1–C8 | Course content: 336 lessons covering every section of the four books | after 2c, one part per phase |
| 3 | Active learning: SM-2 review, quizzes, Practice exercises | — |
| 4 | FTS search UI, bookmarks, notes export | — |
| 5 | Reminders, streaks, insights, onboarding, privacy | — |
| 6 | Polish, a11y audit, packaging (MSIX, signing, notarization), release | — |

Detailed plan: `plan.md` (§16 phases/tasks, §8 algorithms, §9–§11 design specs).

## 5. Architecture

```
Flutter UI (lib/features/*)  →  Riverpod providers (lib/app/providers.dart)
  →  Repositories (lib/data/repositories)  +  pure services (lib/domain/services)
  →  Drift DB (lib/data/db)  ←  ContentImporter  ←  assets/content (generated)
                                               ←  tool/content_pipeline (Dart CLI)
                                               ←  resource/system-design-primer (pinned, git-ignored)
```

Key folders:
- `lib/design/` — tokens (`app_colors`, `app_typography`, `app_metrics`), theme
  (`AppDesign` ThemeExtension, `context.colors/text/reduceMotion`), `materials/glass.dart`,
  `motion/app_motion.dart` (AppSpring: damping ratio + response → stiffness/damping;
  GesturePhysics: projection 0.998, rubber-band), components (Pressable, AppButton,
  AppIconButton, TintedIcon, ProgressRing, AppSegmented, EmptyState, InsetSection,
  ListRow, SwitchRow, overlays: `showToast`, `showPanel` incl. `sideSheet`),
  layout (`AppPage` large-title page, `SizedPane`, `AdaptiveNavScaffold`).
- `lib/features/` — shell, today, learn, reader (block views, section view,
  reading session, image viewer), settings/about, common (links, text utils, icons).
- `lib/data/db/` — `tables.dart` (content + user tables), `search.drift` (FTS5 +
  note triggers), `app_database.dart` (schemaVersion 1).
- `lib/app/startup.dart` — DB in app-support folder, licenses, error handlers.
- `tool/content_pipeline/` — see §6. `packaging/linux/` — deb/AppImage scripts,
  desktop file, icon. `design/` — icon sources & concept boards.
- `docs/adr/001–005`, `docs/spikes/phase0-spikes.md`.

Layout breakpoints: <600 floating glass tab bar; 600–1023 rail; ≥1024 sidebar +
Learn split view (list 340 + reader). Tabs now: Today, Learn, Notes (+ Settings).

**Notes (Phase 2b).** `lib/features/notes/` (highlights.dart, note_editor.dart,
note_widgets.dart, notes_screen.dart), `NotesRepository`, `domain/models/note.dart`.
- Highlights: every text block's `RichRuns` (with a `blockId`) wraps its text in a
  `SelectionListener` and registers in `SelectionRegistry`; the reader's
  selection menu (Highlight / Add Note first, then Copy…) collects per-block
  ranges as `TextAnchor{blockId,start,end,text}`. Rendering re-finds the range
  by offsets, falling back to the stored text. Desktop: ⌘/Ctrl+Shift+H.
- Figures: image viewer "Add to Notes", or "Add figure" in the editor; bytes are
  copied to `<app support>/note_media/` so notes survive content changes.
- Notes tab: grouped by lesson (course order), search, filters, recall mode
  (blurred until tapped). DB schema v2 (`onUpgrade` adds the note columns).

## 6. Content pipeline

- Run: `dart run tool/content_pipeline/bin/build_content.dart` (`--check` in CI,
  `--force-images`, `--update-lock`). Needs `resource/system-design-primer` at the
  locked commit `ae9bbd7` and webp tools. Report: `build/content_report.md`.
- Config: `content.lock.json`, `topic_map.yaml` (7 tracks, 24 topics),
  `exercises.yaml` (8 system + 6 OOD), `image_map.yaml` (imgur → local, camo decoded),
  `card_overrides.yaml`, `derived_exclude.yaml`, `id_aliases.yaml`.
- Output (committed): 147 sections, 56 Anki + 61 derived cards, 43 quiz questions,
  40 glossary terms, 54 WebP images (~2.6 MB), `ids.json`, `attribution.json`.
- Deterministic; fails on broken links, unmapped cards, duplicate/removed IDs.

## 7. Data model & rules

- Content tables re-imported when `contentVersion` changes; user tables
  (card_states, review_log, section_reads, topic_visits, quiz_attempts,
  exercise_progress, bookmarks, notes, daily_activity, recent_searches, settings,
  analytics_queue) never dropped. FTS5 `search_index` (porter unicode61).
- Progress (pure `ProgressCalculator`): lessons .4 / cards .3 / quiz .2 /
  exercises .1, renormalized over present components; completed = ≥90% + all
  sections read + quiz ≥70%. Overall = mean over 16 core topics.
- Read rule (`ReadingRule`/`ReadingSession`): end of section on screen AND time ≥
  min(60 s, 30% of reading time @200 wpm); manual Mark as read/unread too.
  Opening alone never counts. Study day rolls over at 04:00.
- Section counts shown = sections that count for progress (not further-reading/empty).

## 8. Known issues & gotchas

- **Linux/COSMIC freeze (fixed in 6a5f316):** Flutter's native Wayland path stops
  producing frames after the first one on COSMIC (hybrid Intel + NVIDIA RTX 3050,
  driver 595). `linux/runner/main.cc` calls `gdk_set_allowed_backends("x11,wayland")`.
  `GDK_BACKEND=wayland` still overrides (and freezes). Windows launched from Claude's
  shell under Wayland also got no frames — use Xephyr (`:5`) + python-xlib XTest
  driver for UI checks; screenshots via `import`.
- **Flutter 3.50**: Material/Cupertino are packages (`material_ui`, `cupertino_ui`);
  template uses them. App must wrap in `DefaultTextStyle` (done) or text shows
  yellow underlines.
- **Riverpod 3**: never use `ref` in `dispose` (cache repos in fields).
- **Android build**: compileSdk 37 + core library desugaring (flutter_local_notifications).
  Local JDK 21 (Android Studio JBR); CI uses Java 21.
- **CI**: `ci.yml` (format, analyze, tests excl. golden, pipeline --check) passes.
  `build.yml`: builds all platforms, uploads artifacts before tests; integration
  steps time-limited (15 min) and non-blocking. e2e passes on Linux + Windows;
  **times out on macOS and Android emulator — open**.
- Goldens (`test/goldens`) are a local visual check; excluded in CI.
- drift_flutter defaults to Documents — we pass app-support dir explicitly.
- Windows notifications need MSIX for cancel; Linux can't schedule (Phase 5).
- Scratch folder may be wiped; appimagetool must be re-downloaded
  (sha256 `e8c1169c4af66c3184d7ee110713d4be04befe671fa358e2c1591ee840553b03`).

## 9. Quality status

- 90 Dart tests (domain, repositories, notes, importer on real content, widget
  flows, accessibility guidelines, goldens) + 30 pipeline tests + 2 integration tests.
- `flutter analyze` clean; `dart format` clean.

## 10. Installers (`installation files/`, binaries git-ignored)

From commit `c4d5971`: `Sysarch-1.0.0.apk` (63.8 MB, debug-key signed, Android 7+),
`sysarch_1.0.0_amd64.deb` (11.9 MB), `Sysarch-1.0.0-x86_64.AppImage` (14.5 MB),
`Sysarch-1.0.0-windows-x64.zip` (17.5 MB, from CI, unsigned). `SHA256SUMS` + README
committed. Rebuild: `flutter build apk --release`, `flutter build linux --release`,
`packaging/linux/build_deb.sh`, `packaging/linux/build_appimage.sh <appimagetool>`;
Windows from the `sysarch-windows` CI artifact.

## 11. Commit history

| Commit | Summary |
|---|---|
| a544894 | Scaffold, Phase 0 spikes, ADRs, CI |
| 6ae232e | Content pipeline + generated content |
| 567bc7a | Completion workflow in claude.md |
| bdd285a | Phase 2: design system, offline reading, Today, Settings |
| ec15085 | Block icon on all platforms, 4 package-test fixes, CI hardening |
| 6a5f316 | Linux: render through XWayland (freeze fix) |
| c4d5971 | Slide-in Contents side sheet, e2e test fix, AppImage script guard |
| f828123 | Installers README + checksums |

## 12. Next steps

0. **Course** (needs approval): Phase 2c course engine, then C1–C8 content
   per `docs/CURRICULUM.md` (336 lessons, full coverage of all four books).
1. **Phase 3** (needs approval to start): SM-2 scheduler + review session UI
   (reveal, Again/Hard/Good/Easy with interval previews, swipe accelerators, undo),
   Review tab, quizzes, Practice tab with guided 4-step exercises, full progress.
2. Investigate e2e timeouts on macOS + Android emulator CI.
3. Try the APK on a physical Android phone; blur performance on a low-end phone.
4. Hand-tune motion springs; review `build/content_report.md` derived items.
5. Phase 6 prerequisites: signing key (Play), Apple Developer (notarization),
   Windows code signing / MSIX.
