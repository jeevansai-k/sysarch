# Plan: System Design Primer Learning App (v2, detailed)

> **Update 2026-12-02:** the content source changes from the System Design
> Primer to a complete course covering every section of four books: 9 parts,
> 57 modules, 337 lessons, quizzes, exercises and exams. See
> `docs/CURRICULUM.md` (syllabus, learning design, rollout phases 2c and C1–C8).
> Phase 2b (Notes: highlights, notes, saved figures, recall mode) is built.
> Notes moved forward from Phase 4; Phase 4 keeps search, bookmarks and export.
>
> v2 of this plan builds on `plan.v1.md` (the original, kept unchanged).
> Status (2026-11-25): Phase 0 done except device-dependent spike runs
> (docs/spikes/phase0-spikes.md); Phase 1 done (tool/content_pipeline).
> It adds: what the source repo really contains, an Apple-style design system
> for Flutter, screen-by-screen specs, exact algorithms, and phased tasks with
> exit criteria. Section 3 lists the decisions that still need your call.

---

## 1. Summary

An offline-first learning app that turns `donnemartin/system-design-primer`
into **lessons, spaced-repetition flashcards, quizzes, and guided interview
exercises**. It runs on Android, Windows, macOS and Linux from one Flutter
codebase and has the calm, tactile feel of an Apple app: translucent chrome,
spring physics, clear type, and no wasted motion.

| Area | Decision |
|---|---|
| UI framework | Flutter. `MaterialApp.router` is only the host. On top sits our own Apple-style design system (`lib/design/`), using Cupertino widgets where they fit. No Material ripples and no Material look. |
| State / DI | Riverpod 3 (no code generation) |
| Navigation | go_router with `StatefulShellRoute` (each tab keeps its own stack) |
| Storage | One Drift (SQLite) database with two groups of tables: **content** tables, reimported when content changes, and **user** tables, migrated and never dropped |
| Search | SQLite FTS5 (`porter unicode61`), ranked with bm25 |
| Content | A Dart CLI pipeline turns Markdown, Anki and notebooks into versioned JSON and WebP assets at build time |
| SRS | SM-2 with the four Anki buttons, in a pure Dart service |
| Reminders | Local notifications, planned ahead from known due dates. No backend. |

---

## 2. What the source repo actually contains

Surveyed from `resource/system-design-primer` at upstream commit
`ae9bbd7` (2026-03-20). These facts drive the pipeline design.

| Source | Contents | What it means for the app |
|---|---|---|
| `README.md` (110 KB) | 172 headings, about 39 images, tables, code blocks, emoji shortcodes (`:+1:`) | Main lesson source. Topics are H2s and sections are H3/H4s. Images sit in raw HTML `<p align="center"><img><i><a>Source</a></i></p>` blocks, so the pipeline must turn them into **figure + caption + source credit**. |
| `images/` | 36 files (31 PNG, 5 JPG), **8.5 MB**. The largest is 1.9 MB. | Must be re-encoded to WebP and capped in size. None has real alt text (all are "Imgur"). |
| `solutions/system_design/` | 8 solved designs (plus a `template` folder to skip). Each README follows a 4-step structure. 22 PNGs (3.5 MB), referenced in the READMEs as **remote imgur URLs**. | These become **Practice exercises**. Imgur IDs must be mapped to the local PNGs. |
| `solutions/object_oriented_design/` | 6 problems (hash table, LRU cache, call center, deck of cards, parking lot, online chat) as `.py` and `.ipynb` files | Become OOD exercises with code solutions |
| `resources/flash_cards/*.apkg` | **56 Anki notes**: System Design 42, Exercises 8, OO Design 6. Fields are heavy inline-styled HTML copied from GitHub. Notes have stable `guid`s. | The HTML must be cleaned into our block format. **45 images are remote imgur URLs. 31 map to local files and 14 have no local copy** (see decision D3). Card IDs come from the Anki `guid`. |
| "Study guide" section | Short, medium and long timelines, each with recommended activities | Becomes a **Study plan** choice during onboarding. This is real source content, not invented. |
| "How to approach a system design interview question" | A 4-step framework | Becomes the scaffold of every guided exercise |
| `README-ja`, `-zh-Hans`, `-zh-TW` | Full translations | Possible later localization (D5) |
| `LICENSE.txt` | **CC BY 4.0**, © 2017 Donne Martin | Requires attribution, a license link, and a notice of changes. See §15. |

**Notable gaps.** The repo has **no quiz questions, no glossary, and no alt text**.
The 42 SD flashcards have **long answers** (whole README sections), which makes
for weak spaced repetition. Decisions D1 and D2 cover how to fill these gaps
without inventing content.

---

## 3. Decisions needed from you

Each item has a recommendation. Reply with the number and your choice.

| # | Decision | Recommendation |
|---|---|---|
| **D1** | **Quiz questions and extra flashcards.** The repo has none. | Generate them **deterministically from the repo's own structure**. No made-up facts. (a) Atomic cards: "What is *X*?", answered by the section's first paragraph. (b) "Disadvantages of *X*?" from the "Disadvantage(s)" lists. (c) Multiple choice: match a definition to its term, with distractors taken from sibling headings (for example cache-aside, write-through, write-behind, refresh-ahead). (d) Numeric questions from the latency-numbers and powers-of-two tables. Everything is tagged `derived`, listed in a review report for you to approve, and users can hide it. |
| **D2** | **Alt text** for about 58 images | Write short human descriptions in `alt_text.yaml`. This is accessibility metadata, not lesson content, and you review it. Until then, fall back to "Diagram: ⟨section⟩ — ⟨caption⟩". |
| **D3** | **14 flashcard images that exist only on imgur** | Download them **once, at pipeline-authoring time**, into `tool/content_pipeline/vendor/` with checksums and source URLs, then commit them. The app never fetches anything. Alternative: drop those images and show the caption only. |
| **D4** | Commit the generated `assets/content/`? | **Yes, commit it.** Diffs on upstream bumps stay reviewable, and app builds don't need the pipeline toolchain (`cwebp`). CI checks that the pipeline still reproduces it byte for byte. |
| **D5** | Languages in v1 | English only. The pipeline schema carries `locale`, so ja/zh can come later. |
| **D6** | App name and application ID | Your call. Avoid suggesting endorsement, for example "Primer Study — System Design". Add "Not affiliated with the original author" to About. |
| **D7** | Analytics and crash reporting provider | v1 ships **consent UI + a local event queue + a no-op sink**. Choose a provider later. Without one, nothing ever leaves the device. |
| **D8** | Signing accounts | You will need an Apple Developer account (macOS notarization), a Play Console account (AAB), and optionally a Windows code-signing certificate. Needed by Phase 6. |
| **D9** | Native window materials (macOS vibrancy, Windows 11 Mica) | Optional Phase 6 polish through a plugin. Our own blur materials work everywhere without it. |
| **D10** | Dependencies | See §18. CLAUDE.md requires your approval before any are added. |

---

## 4. Goals, non-goals, success criteria

**Goals**
1. Learn every primer topic offline, as structured lessons with diagrams.
2. Retain knowledge through daily SM-2 review that takes under 10 minutes.
3. Practice interviews with guided, step-by-step exercises.
4. Show honest progress: opening a topic never counts as progress.
5. Feel native-quality: instant feedback, interruptible motion, accessible.

**Non-goals (v1):** accounts, sync, a backend, server push, social features,
AI explanations, live GitHub fetching, iOS (Flutter makes it cheap to add later).

**Success criteria**
- Cold start under 2 s on a mid-range Android device; first-launch content import under 1.5 s.
- Scrolling and gestures hold 60 fps (120 on ProMotion and high-refresh Android) with translucent bars.
- Android APK (per ABI) under 25 MB; desktop installers under 60 MB.
- Zero accessibility guideline failures in widget tests; manual pass with
  TalkBack, VoiceOver, Narrator and Orca.
- Text at 200% scale: no clipped or overflowing text on any screen.

---

## 5. Architecture

```text
┌───────────────────────── Flutter UI (lib/features/*) ─────────────────────────┐
│  Screens & widgets → only lib/design components + Riverpod providers           │
└───────────────┬───────────────────────────────────────────────────────────────┘
                ▼
     Riverpod Notifiers / AsyncNotifiers (lib/features/*/controllers)
                ▼
     Repositories (lib/data/repositories)  ◄──  Pure services (lib/domain/services)
                ▼                                 Sm2Scheduler · ProgressCalculator
     Drift DB (lib/data/db)                       ReminderPlanner · StreakCalculator
       ├─ content_* tables  ◄── ContentImporter ◄── assets/content (generated)
       ├─ user_* tables     (Drift migrations)       ▲
       └─ search_index FTS5                          │ build time only
                                         tool/content_pipeline (Dart CLI)
                                                     ▲
                                         resource/system-design-primer (pinned)
```

Rules (extending CLAUDE.md):
- Pure services take a `Clock` (injected) and plain models. They never import Flutter or Drift.
- Widgets never call repositories directly. They go through providers.
- `lib/features/*` may not use raw colors, `Duration`s, `Curve`s or font sizes.
  Those come only from `lib/design` tokens. A custom lint or test enforces this.

### Project structure

```text
sys-des-app/
├─ CLAUDE.md · plan.md · plan.v1.md
├─ resource/system-design-primer/        # upstream clone (pinned, not bundled)
├─ tool/content_pipeline/                # separate Dart package (not shipped)
│  ├─ bin/build_content.dart             # `dart run tool/content_pipeline/bin/build_content.dart [--check]`
│  ├─ lib/{readme,anki,solutions,images,derive,validate,emit}/
│  ├─ config/  topic_map.yaml · card_topic_map.yaml · exercise_topic_map.yaml
│  │           image_map.yaml · alt_text.yaml · content.lock.json
│  ├─ vendor/                            # D3: one-time vendored images + checksums
│  └─ test/                              # parser + golden-output tests
├─ assets/
│  ├─ content/ content_manifest.json · topics/*.json · cards/*.json
│  │           exercises/*.json · quizzes/*.json · glossary.json
│  │           attribution.json · images/*.webp
│  └─ fonts/   Inter (variable, OFL) · JetBrains Mono (OFL)
├─ lib/
│  ├─ main.dart · app.dart · router.dart
│  ├─ core/        clock, result, logging, platform helpers, keyboard shortcuts
│  ├─ design/      tokens/ theme/ typography/ motion/ materials/ components/ layout/
│  ├─ domain/      models/ (immutable) · services/ (pure Dart)
│  ├─ data/        db/ (tables, daos, migrations, fts) · content_import/ · repositories/
│  └─ features/    onboarding/ today/ learn/ reader/ review/ practice/
│                  saved/ search/ settings/ about/ insights/ debug_gallery/
├─ test/ (unit, widget, golden, a11y)   integration_test/
├─ android/ windows/ macos/ linux/
└─ .github/workflows/ ci.yml · build.yml · release.yml
```

---

## 6. Content pipeline

A deterministic Dart CLI. The same input always produces byte-identical
output: sorted keys, no timestamps, and the upstream commit date as the
"generated" date.

### 6.1 Steps

1. **Pin.** `content.lock.json` records the upstream commit SHA. The pipeline
   refuses to run if the clone's `HEAD` differs, unless `--update-lock` is passed.
2. **Parse the README** with the `markdown` package into an AST, then into our **block schema**:
   - `heading{level, text, anchor}` · `paragraph{spans[]}` · `list{ordered, items[[blocks]]}`
   - `code{lang, tokens[]}`. Tokens are pre-highlighted at build time, so the app needs no highlighter.
   - `table{header[], rows[][], align[]}`. `:+1:` becomes `✓` with the semantic label "Yes".
   - `figure{imageId, caption, sourceTitle, sourceUrl}`, built from the HTML `<p align=center>` blocks and `![Imgur](...)`.
   - `callout{kind: tradeoffs}` for "Disadvantage(s)" headings.
   - `furtherReading{links[]}` for "Source(s) and further reading". Shown collapsed.
   - Inline `span`s: `text · strong · em · code · link{internal anchor | external url}`.
3. **Split into topics and sections** using `topic_map.yaml`, an explicit and
   reviewed mapping from heading anchors to track, topic and section (table in §6.3).
   Stable IDs are GitHub-style anchors (`load-balancer`, `layer-7-load-balancing`).
4. **Solutions.** System-design READMEs become exercises with `steps[]`
   (Step 1 to Step 4 plus "Additional talking points"). Imgur image URLs map to
   local PNGs through `image_map.yaml`. For OOD, the notebook markdown cells
   become the problem statement and the code becomes code blocks (`.py` is canonical).
5. **Anki import.** Unzip the `.apkg`, read `collection.anki2` → `notes.flds`
   (split on `\x1f`), and parse the HTML with the `html` package. **Strip all
   inline styles** and map to the same block schema. Card ID = `anki:<guid>`.
   Topics come from `card_topic_map.yaml` (most SD card fronts already match
   README headings one to one, e.g. "Latency vs throughput").
6. **Images.** Compute a content hash. Dedupe README, solution, Anki and vendored
   images. Re-encode with `cwebp`: diagrams lossless if smaller, otherwise q90.
   Cap width at 2048 px. Record `width/height` (prevents layout jumps) and the
   average color (used as the placeholder). Expected total: about 4 MB, down from 12 MB.
7. **Derived content (if D1 is approved).** Atomic cards, quizzes and the glossary
   (term = heading, definition = the section's first sentence). Each item carries
   `origin: derived` and `sourceSectionId`.
8. **Validate. The build fails on:** an unresolved internal link; a missing image;
   a duplicate ID; an empty section; a card or exercise with no topic; a missing
   attribution; schema violations; an ID removed without an `id_aliases` entry.
9. **Emit** the JSON and WebP files plus `content_manifest.json`:
   `{schemaVersion, contentVersion (hash of all outputs), upstreamCommit, counts, locale}`.
10. **Report.** Write `build/content_report.md` with counts, warnings, a derived-items
    list and images without alt text. You review it on every upstream bump.
11. **`--check` mode** (run in CI) regenerates into a temp folder and diffs it
    against `assets/content/`.

### 6.2 Tracks and topics (draft `topic_map.yaml`)

| Track (tint) | Topics (from README H2s) | Counts toward progress |
|---|---|---|
| Start here (gray) | System design topics: start here · Study guide | No |
| Foundations (indigo) | Performance vs scalability · Latency vs throughput · Availability vs consistency (CAP) · Consistency patterns · Availability patterns | Yes |
| Building blocks (blue) | Domain name system · Content delivery network · Load balancer · Reverse proxy · Application layer | Yes |
| Data (teal) | Database (RDBMS, replication, federation, sharding, denormalization, SQL tuning, NoSQL ×4, SQL or NoSQL) · Cache · Asynchronism | Yes |
| Communication & security (orange) | Communication (HTTP, TCP, UDP, RPC, REST) · Security | Yes |
| Interview (purple) | How to approach a system design interview question (+ back-of-the-envelope) | Yes |
| Reference (gray) | Powers of two · Latency numbers · Additional interview questions · Real world architectures · Company architectures · Engineering blogs | No (reference only) |

Practice tab: **8 system-design exercises** (Pastebin/Bit.ly, Twitter timeline
and search, Web crawler, Mint.com, Social network data structures, Key-value
store for a search engine, Amazon sales rank, Scaling on AWS) and **6 OOD
exercises**.

---

## 7. Data model (Drift)

Changes from v1: content and user state are now **separate**. v1 stored SRS fields on the flashcard row, so a content update would have wiped reviews. Progress is now **computed from facts** instead of stored as a percentage.

**Content tables** (dropped and reimported in one transaction when `contentVersion` changes)

```text
content_meta(key PK, value)                       -- schemaVersion, contentVersion, upstreamCommit
tracks(slug PK, title, order_index, icon, tint)
topics(slug PK, track_slug, title, summary, order_index, est_minutes, word_count, is_core)
sections(slug PK, topic_slug, parent_slug?, title, level, order_index, body_json, plain_text, word_count)
resources(id PK, topic_slug, section_slug?, type[image|link], asset_path?, url?, caption, alt_text,
          source_title?, source_url?, width?, height?, avg_color?)
cards(id PK, deck, topic_slug, section_slug?, front_json, back_json, front_text, back_text,
      origin[anki|derived], order_index)
quiz_questions(id PK, topic_slug, kind[mcq|numeric], prompt_json, options_json, answer, source_section_slug, origin)
exercises(slug PK, kind[system|ood], title, problem_json, steps_json, solution_json, code_json, related_topics)
glossary(term_slug PK, term, definition_text, section_slug)
id_aliases(old_id PK, new_id)                     -- rewrites user references after renames
```

**User tables** (versioned with Drift `schemaVersion` and `MigrationStrategy`, never dropped)

```text
card_states(card_id PK, state[new|learning|review|relearning], due_at, interval_days, ease_factor,
            repetitions, lapses, last_reviewed_at, suspended)
review_log(id PK, card_id, reviewed_at, rating[again|hard|good|easy], prev_interval, new_interval,
           prev_ease, new_ease, duration_ms)
section_reads(section_slug PK, read_at, source[auto|manual])
quiz_attempts(id PK, topic_slug, started_at, completed_at, score, answers_json)
exercise_progress(exercise_slug PK, status[not_started|in_progress|completed], step_notes_json,
                  self_rating?, completed_at?)
bookmarks(id PK, target_type[topic|section|card|exercise|image], target_id, created_at)
notes(id PK uuid, target_type?, target_id?, quote_text?, body, created_at, updated_at)
daily_activity(day PK, reviews, new_cards, sections_read, quiz_answers, study_seconds)
recent_searches(query PK, last_used_at)
settings(key PK, value)
analytics_queue(id PK, name, props_json, created_at)   -- written only after consent
```

**Search**: `search_index` is a FTS5 virtual table:
`(title, body, content_type UNINDEXED, ref_id UNINDEXED, topic_slug UNINDEXED)`
with `tokenize='porter unicode61 remove_diacritics 2'`.
- Content rows (topics, sections, cards, glossary, image captions, exercises) are rebuilt on import.
- Note rows are kept current by `AFTER INSERT/UPDATE/DELETE` triggers on `notes`.
- Searching bookmarks means the same search filtered to bookmarked `ref_id`s.
- Ranking: `bm25(search_index, 10.0, 1.0)` (title weighted ×10). Results show `snippet()` with highlight markers.
- Query builder (pure): tokenize the input, quote each token (so FTS syntax errors are impossible), add prefix `*` on the last token, and pass the type filters as a parameter.

**Content import**: runs in a background isolate (`Isolate.run`) and inside one
transaction. It applies `id_aliases` to user tables, then keeps any user rows
whose target disappeared and marks them "Content no longer available". A
"Preparing lessons…" screen appears only if the import takes more than 400 ms.

---

## 8. Domain logic (pure Dart, fully unit-tested)

### 8.1 SM-2 scheduler (`Sm2Scheduler`)

Four-button SM-2 in the Anki style. Constants live in one place and are fixed by table-driven tests.

| Button | Card in learning (new or relearning) | Card in review |
|---|---|---|
| **Again** | requeue in session (10 min), reps=0 | lapses+1, reps=0, EF −0.20, → relearning (10 min), next interval = 1 d |
| **Hard** | 1 d | interval × 1.2 (min +1 d), EF −0.15 |
| **Good** | reps 0→1 d, reps 1→6 d | interval × EF |
| **Easy** | 4 d, graduate | interval × EF × 1.3, EF +0.15 |

- EF starts at 2.5 and never drops below 1.3. Intervals are capped at 365 d.
- Each button shows its next interval in advance ("<10m", "2d", "4d", "9d").
- **Day boundary**: local time, rolling over at **04:00**, shared by SRS, streaks and reminders.
- Daily limits (adjustable in settings): 10 new cards, 100 reviews.
- Optional ±5% fuzz on intervals over 7 days, seeded by `cardId + day` so tests stay deterministic.
- **Undo** reverts the last rating (from the stored `review_log` row plus the previous state).

### 8.2 Progress (`ProgressCalculator`)

```text
P_topic = Σ wᵢ·sᵢ / Σ wᵢ   over the components the topic actually has
          w: lessons .40 · cards .30 · quiz .20 · exercises .10   (renormalized when one is missing)

s_lessons   = sections read / sections in topic
s_cards     = mean over topic cards of { unseen 0 · seen & interval<21d 0.5 · mature (≥21d) 1.0 }
s_quiz      = best quiz score (0–1)
s_exercises = completed related exercises / related exercises (from exercise_topic_map.yaml)

status: Not started (no activity) · In progress · Completed (P ≥ 0.90 AND every section read
        AND quiz best ≥ 0.70 if a quiz exists)
overall = mean P_topic over core topics (Reference and Start here excluded)
```

**A section counts as "read"** when its last block has been on screen **and**
the time spent in it is at least min(60 s, 30% of reading time at 200 wpm).
Users can also tap "Mark as read" or "Mark as unread" to correct it. Opening a
section alone never counts.

### 8.3 Streaks (`StreakCalculator`)

A day counts if it has at least one *meaningful* action: a finished review
(≥1 card), a section read, or a finished quiz or exercise. The day boundary is
04:00. The calculator returns current streak, best streak, and the last 7 days
for the week dots.

### 8.4 Reminder planner (`ReminderPlanner`)

Due dates are deterministic and nothing changes while the app is closed, so the
next useful reminder can be **computed exactly when the app is open**:

```text
input:  now, reminderTime, cardStates (due dates), dailyLimits, todayDone?
output: next (DateTime, dueCount) or none
rule:   first day D ≥ today where dueCount(D at reminderTime) > 0
        and not (D == today && (now > reminderTime || dueNow == 0))
```

Keep exactly **one** pending notification. Cancel and reschedule on: app start
or resume, end of a review session, settings change, time-zone change. This
covers "remind only when reviews are due" and "don't notify after today's
review is done" with no background code.

---

## 9. Design system: Apple-style for Flutter

Source: the `apple-design` skill (WWDC *Designing Fluid Interfaces*, *UI
Typography*, *Principles of Great Design*), translated to Flutter.

### 9.1 Principles to apply in this app

| Principle | What it means here |
|---|---|
| **Response** | Pressed states appear on *pointer-down* (scale 0.97 plus a dimmed fill within 100 ms). No ripples (`splashFactory: NoSplash.splashFactory`). The search debounce is short (120 ms) because FTS is local. |
| **Direct manipulation** | Cards, sheets and the image viewer follow the finger 1:1 and keep the grab offset. |
| **Interruptibility** | All gesture-driven motion uses `AnimationController.animateWith(SpringSimulation)` starting from the **current value**. Input is never locked during a transition. |
| **Velocity handoff** | Release velocity (`DragEndDetails.velocity`) feeds the spring. It is normalized by distance when the controller runs from 0 to 1. |
| **Momentum projection** | Flick targets use `projected = pos + (v/1000)·0.998/(1−0.998)` and then snap to the nearest detent. |
| **Rubber-banding** | Sheets, card swipes and the image viewer resist past their bounds with `x·d·0.55 / (d + 0.55·|x|)`. |
| **Spatial consistency** | Things leave the way they came in: the image viewer returns to the inline image, sheets go back down, the Cmd/Ctrl+K palette scales from the search field. |
| **Purpose / Simplicity** | One primary action per screen (Today → "Start review"). Advanced settings sit one level deeper. |
| **Familiarity / Flexibility** | Apple visual language, but **host-platform conventions win**: native window controls on Windows and Linux (no fake traffic lights), the Android system and predictive back gesture, Ctrl shortcuts on non-mac and Cmd on macOS. |
| **Agency** | Undo for ratings, deletes and mark-as-read. Confirmation dialogs only for "Reset all progress". |

### 9.2 Color: semantic, dynamic, high-contrast aware

Use `CupertinoColors` dynamic colors (they resolve light, dark and
high-contrast automatically), wrapped in an `AppColors` `ThemeExtension`.

| Token | Light | Dark | Use |
|---|---|---|---|
| `tint` | systemBlue #007AFF | #0A84FF | Interactive elements, selection, focus ring |
| `background` | systemGroupedBackground #F2F2F7 | #000000 (phone) / #1C1C1E (desktop) | Screen background |
| `surface` | secondarySystemGroupedBackground #FFFFFF | #1C1C1E / #2C2C2E | Inset-grouped cells, cards |
| `label` / `secondaryLabel` / `tertiaryLabel` | #000 / 60% / 30% of #3C3C43 | #FFF / 60% / 30% of #EBEBF5 | Text hierarchy |
| `separator` | #3C3C43 @ 29% | #545458 @ 60% | Hairlines (`1/devicePixelRatio`) with a leading inset |
| `again` / `hard` / `good` / `easy` | systemRed / Orange / Green / Blue | dark variants | Rating buttons, **always with an icon and a word** |
| Track tints | indigo, blue, teal, orange, purple, gray | dark variants | Tinted icon squares only (decoration; never the only cue) |

Light/dark changes animate over 300 ms (`AnimatedTheme`), with no sudden
brightness jumps. The theme follows the system by default; users can pick
System, Light or Dark in settings.

### 9.3 Typography

- **Font**: macOS uses the system font (SF Pro, which brings its own optical
  sizing). Android, Windows and Linux bundle **Inter (variable, OFL)**. SF Pro
  must not be bundled on non-Apple platforms because of its license. Code uses
  JetBrains Mono, or SF Mono on macOS.
- **Tracking depends on size.** Inter uses its published dynamic-metrics formula
  `tracking(em) = −0.0223 + 0.185·e^(−0.1745·size)`, which gives ≈ −0.013 em at
  17 px and ≈ −0.022 em at 34 px. SF on macOS uses its built-in tracking.
- **Scale** (touch layouts follow iOS sizes; desktop chrome is one step smaller):

| Style | Touch (size/leading, weight) | Desktop chrome | Used for |
|---|---|---|---|
| largeTitle | 34/41 bold | 26/32 bold | Tab root titles ("Today") |
| title1 | 28/34 bold | 22/28 bold | Topic title |
| title2 | 22/28 bold | 17/22 bold | Section headings (H2 in lessons) |
| title3 | 20/25 semibold | 15/20 semibold | H3 in lessons, card group titles |
| headline | 17/22 semibold | 14/20 semibold | List row titles, buttons |
| body (UI) | 17/22 regular | 14/20 regular | Controls, rows |
| **reading** | **17/27 regular, max 68 ch** | **16/26, max 72 ch** | Lesson text: looser leading for long-form reading |
| callout | 16/21 | 13/18 | Callouts, captions in Practice |
| subheadline | 15/20 | 12/16 | Row subtitles |
| footnote | 13/18 | 12/16 | Figure captions, metadata |
| caption | 12/16 | 11/14 | Badges, tab labels |

- Hierarchy comes from **weight + size + leading together**. Emphasis uses weight, not color.
- Respect `MediaQuery.textScalerOf` up to 200% (in-app minimum 85%). Spacing
  scales with text where it frames text. At large sizes, layouts switch to
  stacked forms: rating buttons become a 2×2 grid, and row trailing accessories
  move below the title.

### 9.4 Spacing, shape and elevation

- 4-pt grid: `4 · 8 · 12 · 16 · 20 · 24 · 32 · 44`. Layout margins: phone 16
  (20 at ≥ 390 wide), tablet 24, desktop 32.
- **Continuous corners (squircle)** through `RoundedSuperellipseBorder` /
  `ClipRSuperellipse`. Radii: controls 8, buttons 12 (primary buttons are
  capsules), cards and cells 16, review card 24, sheets 28 (top corners), app icon squircle.
- Elevation comes from **layered backgrounds, not shadows**. Only floating
  surfaces (review card, palette, popovers, floating tab bar) get a soft shadow:
  `0 8 24 rgba(0,0,0,.12)` in light mode, and in dark mode a 0.5-px light inner stroke plus a deeper shadow.
- Minimum hit target is 44×44, or 48×48 on Android through padding.

### 9.5 Materials (translucency and depth)

`GlassMaterial` widget = `BackdropFilter(ImageFilter.compose(blur σ=24,
saturation ×1.8))` + a semi-transparent fill + a 0.5-px bright top or bottom edge.

| Material | Fill (light / dark) | Used for |
|---|---|---|
| `bar` | white 72% / #1C1C1E 70% | Floating capsule tab bar, nav bar once content scrolls under it, bottom toolbar |
| `sidebar` (heavier) | #F2F2F7 80% / #1C1C1E 82% | Desktop sidebar |
| `popover` | white 92% / #2C2C2E 92% | Menus and popovers. Nearly opaque, because a light material is **never stacked on another light one**. |

- **Scroll edge effect instead of dividers**: the nav bar is transparent while
  the large title shows. It fades into the `bar` material and a soft edge mask
  only when content scrolls under it.
- **Materialize, don't fade**: blur sigma and scale animate together (0.96 → 1)
  on enter and exit.
- **Modal vs parallel**: modal tasks (review session on phone, delete
  confirmation) use a dimming scrim and push the background back. Parallel
  panels (notes inspector on desktop) have no scrim.
- **Reduce transparency** (settings toggle, switched on automatically when
  `MediaQuery.highContrast` is set) makes every material solid. It is also the
  fallback when the performance spike finds blur too slow on a device class.

### 9.6 Motion tokens

Apple's (damping ratio, response) converted to a Flutter `SpringDescription`
with mass 1: **stiffness = (2π/response)²**, **damping = 4π·ζ/response**.

| Token | ζ | response | stiffness / damping | Used for |
|---|---|---|---|---|
| `spring.default` | 1.0 | 0.35 | 322.3 / 35.9 | Most UI: reveal answer, list insert, palette |
| `spring.quick` | 1.0 | 0.25 | 631.7 / 50.3 | Press release, toggles, bookmark state |
| `spring.move` | 1.0 | 0.40 | 246.7 / 31.4 | Image viewer return, card re-centering |
| `spring.sheet` | 0.8 | 0.30 | 438.6 / 33.5 | Sheets and detents after a drag |
| `spring.momentum` | 0.8 | 0.40 | 246.7 / 25.1 | Card fling-off and swipe commits. Bounce **only** after a flick. |
| `fade.reduced` | — | 200 ms easeOut | — | Replaces all of the above when motion is reduced |

- `AppMotion.of(context)` returns reduced variants when
  `MediaQuery.disableAnimationsOf(context)` is set or the in-app "Reduce motion"
  setting is on. Reduced means cross-fades only, with no slide, scale, overshoot or parallax.
- Page transitions: Cupertino slide on phone (keeping Android predictive back).
  On desktop, the content pane cross-fades with a slight 0.98 → 1 scale (desktop apps don't slide pages).
- X and Y run on independent springs for 2D drags (image viewer, card swipe).

### 9.7 Haptics (utility only)

`HapticFeedback.selectionClick` when a swipe crosses its commit threshold or a
segmented control changes. `lightImpact` when a rating is committed.
`mediumImpact` when a session completes. Each fires on the **same frame** as the
visual change. There are no sounds in v1.

### 9.8 Components to build (`lib/design/components`)

`Pressable` (scale/dim on down, hover fill, focus ring) · `AppButton` (filled
capsule / tinted / plain) · `GlassMaterial` · `LargeTitleScaffold` (collapsing
large title, scroll-edge bar, optional search field) · `FloatingTabBar` ·
`AppSidebar` · `AppRail` · `InsetGroupedList` + `ListRow` (icon square, title,
subtitle, trailing value or chevron or ring) · `ProgressRing` (with % text and
semantics) · `SegmentedControl` (wraps `CupertinoSlidingSegmentedControl`) ·
`AppSheet` (detents, momentum, rubber-band, velocity handoff) · `UndoToast` ·
`Callout` · `Figure` + `ImageViewer` · `CodeBlock` · `ContentTable` ·
`EmptyState` · `Badge` · `KeyHint` (shows "⌘K" or "Ctrl K" per platform) ·
`FocusRing` (2-px tint ring, 2-px offset, continuous corners).

Every component gets a **debug gallery** entry (`/debug/gallery`, debug builds
only) for tuning springs interactively, plus golden tests in light, dark, high
contrast and 2× text.

---

## 10. Information architecture and navigation

### 10.1 Sections (specific labels, not "Home")

| Tab | Purpose |
|---|---|
| **Today** | What to do now: due reviews, continue reading, streak, overall progress |
| **Learn** | Tracks → topics → lesson reader |
| **Review** | SRS hub: due count, per-topic decks, forecast, start session |
| **Practice** | Guided interview exercises (system + OOD) and quizzes |
| **Saved** | Bookmarks and notes |

Search is always one step away: a search field under the large title on Today,
Learn and Saved; the sidebar search field on desktop; and the global
**Cmd/Ctrl+K** palette. Settings sits in Today's toolbar on phone and at the
bottom of the sidebar on desktop (also Cmd/Ctrl+,).

### 10.2 Adaptive layouts (width breakpoints)

```text
< 600  (compact)     Floating glass capsule tab bar · single column · sheets for notes
600–1023 (medium)    Icon+label rail (glass) · list/detail where space allows
≥ 1024 (expanded)    Sidebar (260) │ list column (320) │ content (flex) [│ notes inspector 320, ≥1280]
```

Desktop expanded (Learn):

```text
┌──────────────┬──────────────────┬───────────────────────────────────────┐
│ 🔍 Search ⌘K │ Building blocks  │ Load balancer                    ☆ ✎ │
│ ◉ Today      │ ─────────────────│ ───────────────────────────────────── │
│ ▣ Learn      │ ◼ DNS        80% │ Load balancers distribute incoming    │
│   Foundations│ ◼ CDN        45% │ client requests to computing ...      │
│   Building … │ ◼ Load bal.  20% │  ┌─────────── figure ───────────┐     │
│ ↻ Review  12 │ ◼ Reverse p.  0% │  └──────────────────────────────┘     │
│ ✎ Practice   │ ◼ App layer   0% │  Source: Scalable system design …     │
│ ★ Saved      │                  │  ## Layer 4 load balancing            │
│ ⚙ Settings   │                  │                     [Mark as read ✓]  │
└──────────────┴──────────────────┴───────────────────────────────────────┘
```

### 10.3 Routes (go_router)

```text
/onboarding
/today
/learn · /learn/:topic · /learn/:topic/:section          (deep links to sections)
/review · /review/session?topic=…                         (session = full-screen on phone)
/practice · /practice/system/:slug · /practice/ood/:slug · /practice/quiz/:topic
/saved/bookmarks · /saved/notes · /saved/notes/:id
/search?q=…&type=…
/settings · /settings/about · /settings/licenses
/image/:resourceId                                         (modal viewer)
```

`StatefulShellRoute.indexedStack` keeps each tab's stack and scroll position.
Notification taps open `/review`.

### 10.4 Keyboard (desktop; Cmd on macOS, Ctrl elsewhere)

| Keys | Action |
|---|---|
| ⌘1…⌘5 | Switch section |
| ⌘K / ⌘F | Search palette / find in lesson |
| ⌘, | Settings |
| Space · 1–4 · ⌘Z | Reveal answer · Again/Hard/Good/Easy · Undo rating |
| ⌘D · ⌘⇧N | Bookmark · New note for the current section |
| ⌘[ / ⌘] · ⌥↑/⌥↓ | Back / forward · Previous / next section |
| ⌃⌘S (mac) / Ctrl+\\ | Toggle sidebar |
| Tab / Shift-Tab, arrows, Enter, Esc | Full focus traversal; Esc closes sheets and the palette |

On macOS, the same commands appear in a native menu bar (`PlatformMenuBar`):
File, Edit, View, Go, Review, Window, Help.

---

## 11. Screen specs

**Onboarding (first launch, 3 short steps)**
1. Welcome: app icon, title, and three feature rows with icons (Learn offline · Review daily · Practice interviews). Primary button: "Continue".
2. Study plan, taken from the README study guide: Short / Medium / Long timeline. This sets the recommended order and how many exercises are suggested.
3. Privacy: "Your notes and progress stay on this device." An optional analytics toggle that is **off by default**.
- The notification permission is **not** requested here. It is asked after the first review session ends: "Want a reminder when cards are due?" (responsibility principle: ask at the right moment).

**Today**
- Large title "Today" with the date as subtitle. Search field.
- *Review card* (the primary action): "12 cards due · about 6 min", **Start review** button, a mini 7-day forecast. Empty state: "All caught up — next cards due tomorrow".
- *Continue reading*: the last section, with topic progress ring and "4 min left".
- *Streak*: "5-day streak" with Mon–Sun dots. Each dot has a filled/empty shape and a label, not just color.
- *Progress*: overall ring with "6 of 16 topics complete", linking to Insights.
- *Up next*: the next topic for the chosen study plan.

**Learn**
- Inset-grouped list by track. Each row: tinted icon square, title, "5 sections · 12 min", and a trailing `ProgressRing` with %.
- Swipe (phone) or right-click (desktop) on a row: Bookmark, Mark all read/unread.

**Lesson reader**
- Collapsing large title. Toolbar actions: Bookmark ☆, Note ✎, Contents (outline menu), Text size "Aa" (popover: reading size, plus "Reading width" on desktop).
- All sections of a topic in one lazy scroll. The outline jumps to any section and the current section is highlighted. Requires `super_sliver_list` for reliable jumps; see §18.
- Blocks: figures run full-bleed on phone with a 16-radius squircle, a footnote-style caption, and "Source: ⟨title⟩ ↗". Tap to zoom. Trade-off callouts get an ⚠︎ icon on a tinted surface. "Further reading" is a collapsed disclosure group; external links show ↗ and open in the system browser.
- Tables scroll horizontally with a sticky first column. Code blocks scroll horizontally and have a Copy button.
- Text selection uses `SelectionArea`. Its context menu offers **Add note** (stores the quoted text) and Copy.
- End of each section: **Mark as read ✓** (it turns into "Read ✓" automatically once the rule in §8.2 is met) and "Next: ⟨section⟩ →".
- End of topic: "Review 6 cards from this topic" and "Take the quiz (8 questions)".

**Image viewer**
- Hero transition from the inline figure (the same path back out). Pinch or double-tap to zoom (`InteractiveViewer`).
- Drag down to dismiss: follows 1:1, the background dims in proportion, and the release is projected (dismiss vs spring back with `spring.move`, carrying velocity). Rubber-band at the zoom limits.
- VoiceOver/TalkBack read the alt text. "Close" is always reachable.

**Review session**

```text
┌─────────────────────────────────┐
│ ✕            3 of 12     ⋯      │   progress: "3 of 12" + thin bar (text, not color alone)
│ ┌─────────────────────────────┐ │
│ │ Load balancer               │ │   topic chip
│ │ What does a layer 7 load    │ │   front (title3)
│ │ balancer look at?           │ │
│ │ ─────────────────────────── │ │
│ │ (answer appears here,       │ │   reveal: spring.default, fade + 8px rise;
│ │  scrolls if long)           │ │   card height animates with a spring
│ └─────────────────────────────┘ │
│  [ ↺ Again ][ ◔ Hard ][ ✓ Good ][ ★ Easy ]   each shows next interval: <10m · 2d · 4d · 9d
└─────────────────────────────────┘
```

- Before reveal there is one capsule button, "Show answer" (Space). The rating bar appears after reveal.
- **Swipe accelerators** (after reveal): drag the card 1:1 and tilt slightly. The Good (right) and Again (left) labels fade in as you drag (hinting the outcome). A projected flick past the threshold commits with `spring.momentum`. Otherwise the card springs back. Rubber-band beyond 40% of the width. Screen readers get the same actions through `customSemanticsActions`.
- **Undo**: a toast for 5 s, plus ⌘Z.
- Session end: summary (cards reviewed, % Good/Easy, time, next due, streak update) and **Done**.

**Review hub**: due today, new today, per-topic decks with counts, 14-day
forecast bars (labeled numbers), "Custom session" (a topic, or bookmarked cards).

**Practice**
- Segmented control: *System design · Object-oriented · Quizzes*. Rows show difficulty and estimated time from the source when available, plus status.
- **Guided exercise flow**, following the README 4-step framework:
  1. Problem statement.
  2. For each step (use cases and constraints → high-level design → core components → scale): a prompt, a scratch-notes field (saved), then **Reveal the solution's step**.
  3. Self-assessment (Missed a lot / Partly / Nailed it), which marks the exercise complete and adds to the related topics' exercise score.
- Quizzes: one question per screen. Instant feedback marks the right option with ✓ and the word "Correct", and the chosen wrong one with ✕. A link goes to the source section. A results screen follows.

**Saved**: segmented *Bookmarks · Notes*. Notes are listed by last edit, show
a context chip ("Load balancer › Layer 7"), and can be searched. The editor is
a sheet on phone and an inspector panel on desktop, with plain text and
autosave. Swipe to delete, with undo. "Export notes" writes a Markdown file.

**Search (screen + palette)**
- Scopes: All · Lessons · Cards · Images · Notes · Bookmarks. Results are grouped
  by type with snippets. Matched terms are **bold + tinted background**, not color
  alone. Recent searches appear when the field is empty. The empty state suggests
  glossary terms.
- The previous results stay visible while the next query runs (no flashing).
- Palette (desktop): centered, 640 wide, `popover` material. Arrow keys move
  through results, Enter opens one, Esc closes. It scales in from the search
  field (spatial consistency).

**Settings** (inset grouped)
- Appearance: System / Light / Dark · Reading text size · Reduce motion (System / On) · Reduce transparency.
- Study: Study plan · New cards per day · Max reviews per day.
- Reminders: Daily reminder toggle · Time (`CupertinoDatePicker`, time mode) · On Android, a "Notification permissions" status row with a fix-it link.
- Privacy: Share anonymous usage (off) · Crash reports (off) · "What's collected" explainer.
- Data: Export notes · Reset progress (destructive; confirmation names exactly what will be erased).
- About: version, content version and upstream commit, attribution (CC BY 4.0), open-source licenses, "Not affiliated with the original author".

**Insights**: activity for the last 30 days, review retention (% Good/Easy on
review cards), topic progress breakdown (lessons, cards, quiz, exercises as
labeled bars), and the due forecast.

---

## 12. Accessibility plan

- `Semantics` on every custom control. Examples: ring "Load balancer, 45 percent,
  in progress"; rating "Good, next review in 4 days"; figure → alt text; streak dot "Tuesday, studied".
- Swipe-only actions always have button and `customSemanticsActions` equivalents.
- `SemanticsService.announce` on answer reveal, quiz feedback and session end.
- Focus: visible ring, logical traversal order (`FocusTraversalGroup` per pane), no keyboard traps.
- Contrast: CupertinoDynamicColor high-contrast variants when `MediaQuery.highContrast` is set. `textContrastGuideline` runs in tests.
- Text scaling to 200% (goldens at 1.0, 1.5 and 2.0). Bold Text is respected (`MediaQuery.boldTextOf`).
- Reduced motion and reduced transparency as in §9.5 and §9.6. No slow looping animations.
- Manual passes: TalkBack (Android), VoiceOver (macOS), Narrator (Windows), Orca (Linux. Flutter's Linux a11y support is limited; see risks).

---

## 13. Notifications plan

| Platform | Approach | Notes |
|---|---|---|
| Android | `flutter_local_notifications` `zonedSchedule` with **`inexactAllowWhileIdle`** | Avoids the exact-alarm permission (Android 14 denies it by default; Play policy). Request `POST_NOTIFICATIONS` (13+) at the right moment. Reschedule on boot (the plugin's receiver plus our planner on next launch). **Do not** request a battery-optimization exemption (Play policy). Detect OEM restrictions and show help instead. |
| macOS | `zonedSchedule` (UNUserNotificationCenter) | Works with the app closed. Permission prompt at the right moment. |
| Windows | `zonedSchedule` (OS-scheduled toast, fires with the app closed) | Spike C: `cancel` only works for apps with package identity, so **ship Windows as MSIX**. No repeating notifications (not needed). |
| Linux | `show()` only (Spike C: `zonedSchedule` is silently ignored on Linux) | Notifications only while the app runs (in-app timer). Document the limitation. |

Notification text: "12 cards due — about 6 minutes." Tapping it deep-links to
`/review`. Time-zone handling uses `timezone` + `flutter_timezone`.

---

## 14. Privacy and analytics

- Nothing leaves the device by default. There are no network calls at all in v1
  except opening external links in the browser.
- Consent: off by default. Events are queued in `analytics_queue` **only after
  consent**, and they hold only coarse events (`session_completed{cards:12}`,
  `topic_completed{topic}`). Never note text, card text, or full history.
- A pseudonymous random install ID that resets when consent is withdrawn.
  Withdrawing consent clears the queue.
- Sink interface with a no-op implementation (D7). Crash reporting is added only
  with a clear disclosure and opt-in.

---

## 15. Licensing and attribution

- CC BY 4.0 notice in About and in `attribution.json`: "Content adapted from
  *System Design Primer* by Donne Martin, licensed CC BY 4.0 (link). Changes:
  converted to app format, split into lessons, images re-encoded, derived
  questions generated." Plus the upstream commit.
- Every figure keeps the original "Source: …" credit from the README.
- A "Source" footer on every lesson links to the upstream heading.
- Fonts: OFL notices for Inter and JetBrains Mono through Flutter's `LicenseRegistry`.
- Risk: some primer diagrams credit third-party sites, so their licenses may not be CC BY. Keep the credits, list them in the content report, and be ready to exclude any on request.

---

## 16. Phases, tasks and exit criteria

Size: S < M < L (relative effort). Each phase ends with `flutter analyze` and
`flutter test` green and a demo on all four platforms.

### Phase 0: Decisions, spikes, scaffolding (S)
- [x] Resolve D1–D10. Record ADRs in `docs/adr/` (001 Apple-style design system on a Material host · 002 split content/user tables · 003 Dart pipeline · 004 commit generated content).
- [x] Update CLAUDE.md (see §22).
- [x] `flutter create` for android, windows, macos and linux, with the app ID from D6. Set up lints.
- [~] **Spike A, materials performance** (Linux ✓, 0 missed frames at 120 Hz; low-end physical Android phone pending): two blurred bars over a long lesson on a low-end Android device and on Linux (software and GPU). Decide default transparency per platform.
- [~] **Spike B, FTS5** (host and Linux desktop ✓; Windows/macOS/Android run in CI) through `drift_flutter` on all four platforms and in `flutter test` on CI.
- [x] **Spike C, notifications**: scheduled delivery with the app closed on each platform.
- [~] **Spike D, motion prototype** (built and tested; hand tuning on a real phone/trackpad pending): review card swipe, sheet with detents, and image viewer dismiss, tuned on a real phone and a trackpad.
- [x] CI: `ci.yml` (format, analyze, test) on PRs.
- **Exit**: decisions recorded, spike results written up, empty app builds for all four targets in CI.

### Phase 1: Content pipeline (M) → "Content you can trust"
- [x] Tool package, lock file, block schema with `schemaVersion` 1.
- [x] README parser, including the HTML-figure and emoji handling. `topic_map.yaml`.
- [x] Solutions parser (SD steps, OOD notebooks and code), `image_map.yaml` for imgur→local.
- [x] Anki importer (HTML cleaner, guid-based IDs, camo URL decoding, `card_overrides.yaml`). No vendoring (D3 declined): 3 image references are caption-only.
- [x] Image optimizer (`cwebp`), dimensions and average color, dedupe by hash.
- [x] Derived content (D1) with `derived_exclude.yaml` for review pruning, glossary. Alt text uses the caption fallback (D2 declined).
- [x] Validator, emitter, content report, `--check` mode in CI.
- [x] Tests: each parser on fixture snippets, plus a golden snapshot of the full output.
- **Exit**: two runs produce identical output; 0 validation errors; you have reviewed `content_report.md`.

### Phase 2: Foundation, design system, reading (L) → Milestone 1 "Readable offline app"
- [x] Design tokens, theme (light, dark, high contrast), typography with the tracking function, `AppMotion` springs, `GlassMaterial`, core components (§9.8), debug gallery.
- [x] Adaptive shell: floating tab bar, rail, sidebar. Router. Keyboard shortcuts. macOS menu bar and transparent title bar.
- [x] Drift DB (content and user tables), `ContentImporter` in an isolate, `id_aliases` handling.
- [x] Learn list and lesson reader with every block renderer, figure, image viewer, tables and code.
- [x] Section-read tracking, basic `ProgressCalculator` (lessons only), Today v1.
- [x] Settings: appearance, text size, reduce motion and transparency. About and attribution.
- **Exit**: every topic readable offline on all four platforms; opening a topic doesn't move progress; goldens pass for light, dark, HC and 2× text.

### Phase 2b–2c and C1–C8: Notes, course engine and course content (docs/CURRICULUM.md §7)
- [x] 2b Notes: schema v2 (notes.kind, topic/section, anchors, color, image), `NotesRepository` (images copied to app-support `note_media/`), highlight rendering via `SelectionListener` per text block, selection menu (Highlight / Add Note), editor side sheet, Notes tab, recall mode, figure save. Tests: 11 unit + 8 widget.
- [x] 2c Course engine: Course tab (parts → modules → lessons), check-yourself blocks, module quizzes and summaries, design-exercise screen, part exams, book-coverage screen, pacing and finish date on Today; pipeline v3 (`content/parts/…`, `coverage.yaml` must cover every book section); Part 0.
- [x] C1–C8 content phases, one per course part (24, 25, 56, 45, 53, 55, 72 and 4 lessons), each with a factual review, the no-copy check and the coverage check. The primer is removed when C1 ships.

### Phase 3: Active learning (L) → Milestone 2
- [x] `Sm2Scheduler` and tests (table-driven, edge cases: EF floor, lapses, caps, day rollover, undo).
- [x] Card repositories, daily queue (limits), review session UI (reveal, rating bar, interval previews, swipe accelerators, keyboard, undo, summary).
- [x] Review hub with forecast. Topic-scoped sessions.
- [x] Quizzes (D1) and the Practice tab: guided exercises with scratch notes, reveal, self-assessment.
- [x] Full `ProgressCalculator` (weights, renormalization, completion rule) and topic status everywhere.
- **Exit**: a user can review cards, take quizzes and do exercises, and progress updates correctly (unit-tested formulas plus an integration test).

### Phase 4: Personal workspace (M) → Milestone 3
- [x] FTS index build and triggers, `SearchQueryBuilder` (sanitized, prefix, scopes), result snippets.
- [x] Search screen and Cmd/Ctrl+K palette. Recent searches.
- [x] Bookmarks (toolbar toggle with a `spring.quick` "pop" and a haptic), Saved tab.
- [x] Notes (done early, Phase 2b): highlights from a selection (5 colors), notes on a highlight or lesson, figures saved from the image viewer or attached in the editor, autosave, Notes tab with search, filters and recall mode.
- [x] Notes leftovers: Markdown export, swipe-delete with undo, notes in the Cmd/Ctrl+K palette.
- **Exit**: search finds lessons, cards, captions, glossary terms and notes within 50 ms on the reference Android device; notes and bookmarks survive a content update.

### Phase 5: Habit (M) → Milestone 4
- [x] `ReminderPlanner` and `StreakCalculator` with tests (DST change, time-zone change, 04:00 rollover).
- [~] Notification service per platform (results of Spike C), permission flow after the first session, Android permission status row. (built and unit/widget-tested; Linux in-app reminder checked in the release app; delivery on a real Android phone and macOS still to verify)
- [x] Streak UI, Insights screen.
- [x] Consent UI, analytics queue and no-op sink, crash-report decision (D7).
- **Exit**: reminders fire only when cards are due and never after the day's review is done (verified on Android and macOS; documented on Windows and Linux).

### Phase 6: Polish, accessibility, release (L) → Milestone 5
- [~] Accessibility audit with all four screen readers. Fix the issues found. (automated tap-target, label and contrast checks on every screen pass; real screen-reader passes need people and devices)
- [~] Performance pass: startup, scroll jank (DevTools), APK size, image memory (`cacheWidth`). (images decode at display size; release APK 24–27 MB per ABI; device profiling pending)
- [x] App icon (squircle, platform variants) and native splash.
- [ ] Optional native window materials (D9).
- [~] Packaging: Android AAB and APK (signed), Windows MSIX or installer, macOS DMG (signed and notarized, D8), Linux AppImage and/or Flatpak. (configured: AAB/APK signing from secrets, MSIX, DMG script with notarization, deb and AppImage; signed builds wait on D8 accounts)
- [x] `build.yml` (matrix artifacts) and `release.yml` (on tag, signing from secrets). Store listings and release docs.
- **Exit**: signed artifacts for all four platforms from CI; Definition of Done (§21) met for every feature.

---

## 17. Testing strategy

| Layer | What | How |
|---|---|---|
| Pipeline | Parsers, Anki HTML cleaner, image map, validator, determinism | `dart test` in `tool/content_pipeline`, golden output snapshot, `--check` in CI |
| Unit | SM-2, progress, streak, reminder planner, search query builder, content import mapping | Table-driven, injected `Clock` |
| Database | DAOs, FTS ranking and snippets, triggers, content reimport, `id_aliases`, **Drift migrations** | `NativeDatabase.memory()`; `drift_dev schema dump` + `SchemaVerifier` for every schema version |
| Widget | Each screen and component in light, dark, HC, 2× text and reduced motion; empty states | `flutter_test`, `mocktail` fakes for repositories |
| Golden | Design components and key screens | Run on Linux CI only, with the bundled Inter font |
| A11y | `textContrastGuideline`, `labeledTapTargetGuideline`, `androidTapTargetGuideline`, `iOSTapTargetGuideline` | In widget tests for every screen |
| Integration | First launch and import · read and complete a section · review a card · quiz · exercise · bookmark · note · search · content upgrade keeps user data | `integration_test` on Linux desktop (CI) and an Android emulator |

---

## 18. Dependencies (need your approval, per CLAUDE.md)

**App runtime**

| Package | Why | Status |
|---|---|---|
| `flutter_riverpod` | State and DI | Already named in CLAUDE.md |
| `go_router` | Navigation | Already named in CLAUDE.md |
| `drift`, `drift_flutter` | DB. `drift_flutter` bundles SQLite with FTS5 on all platforms. | Already named in CLAUDE.md |
| `flutter_local_notifications` | Reminders | Already named in CLAUDE.md |
| `timezone`, `flutter_timezone` | Correct `zonedSchedule` times | **New** |
| `url_launcher` | Open external "further reading" links | **New** |
| `super_sliver_list` | Reliable jump-to-section in long lazy lessons | **New** (optional; fallback is one route per section) |
| `share_plus` (Android) + `file_selector` (desktop) | Export notes | **New** (Phase 4) |
| `cupertino_icons` | Icon set (comes with `flutter create`) | Default |
| `material_ui` | Material host (`MaterialApp.router`). Flutter 3.50 moved Material into this package. | Default (template) |
| `cupertino_ui` | Cupertino switch, segmented control and date picker. Flutter 3.50 moved Cupertino here. | **New, needed for Phase 2** |
| `flutter_acrylic` or `macos_window_utils` | Native vibrancy and Mica | **Optional**, Phase 6 (D9) |

**Dev**: `build_runner`, `drift_dev`, `mocktail`, `flutter_lints` (`integration_test` and `flutter_test` come with the SDK).
**Pipeline only** (not shipped): `markdown`, `html`, `archive`, `sqlite3`, `yaml`, `crypto`, `path`, `highlight`; external CLI `cwebp`.
**Assets**: Inter and JetBrains Mono font files (OFL).

---

## 19. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Upstream Markdown changes | Pinned commit, explicit `topic_map.yaml`, validator, `id_aliases`, content report on every bump |
| Long Anki answers make for poor SRS | Derived atomic cards (D1). Long answers render collapsed with "Show more". |
| 14 images exist only on imgur | One-time vendoring with checksums (D3), or captions only |
| Third-party diagram licensing | Keep credits, list them in the report, be able to exclude |
| Blur cost on low-end Android and Linux | Spike A; per-platform default transparency; solid fallback; `RepaintBoundary` around blurred bars |
| "Apple look" feels foreign on Windows, Linux and Android | Keep native window controls, back behavior and shortcuts. Apple-style *content and motion*, not imitation chrome. |
| SF Pro or SF Symbols licensing | SF only on macOS through the system font; Inter elsewhere; `CupertinoIcons` instead of SF Symbols |
| Scheduled notifications unreliable on Windows and Linux | Spike C, in-app fallback, documented limits |
| Flutter Linux screen-reader support is limited | Test early with Orca; document known gaps |
| Desktop feels like a stretched phone app | Three-pane layout, menu bar, keyboard map, hover and focus states, desktop type scale |
| Accessibility regressions | Guideline tests on every screen; goldens at 2× text |
| Privacy | No network in v1, opt-in only, no content in events |

---

## 20. Deferred (not in v1)

Accounts · cloud sync · Rust backend · server push · social features · AI
explanations · live GitHub fetching · cross-device sync · iOS target ·
ja/zh-Hans/zh-TW localization (pipeline-ready) · sound effects.

---

## 21. Definition of done (per feature)

Works offline · has tests at the right layer · `flutter analyze` and `flutter test`
pass · follows the layering · uses design tokens only (no raw colors, sizes or
durations) · light, dark and high contrast · 2× text without overflow · reduced
motion and reduced transparency respected · keyboard-operable on desktop ·
semantic labels · keeps existing user data and migrations · attribution intact.

---

## 22. Proposed CLAUDE.md changes (apply after your OK)

- **Tech stack**: replace "Material 3 for UI and theming" with
  "Apple-style design system in `lib/design` (tokens, springs, materials,
  components) on a `MaterialApp.router` host. Use Cupertino widgets where they
  fit. No Material ripple or Material look."
- **UI requirements**, add:
  - Use only `lib/design` tokens in features: no raw `Color`, font size, `Duration` or `Curve`.
  - Gesture-driven motion must use `AppMotion` springs, start from the current
    value, and inherit release velocity. Never block input during a transition.
  - Respect Reduce motion (cross-fade) and Reduce transparency (solid materials).
  - Keep native window controls, system back and platform shortcut modifiers.
- **Working with Claude**, add: "Detailed design specs live in plan.md §9–§11."
