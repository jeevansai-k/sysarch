# CLAUDE.md

## Project

System Design Primer Learning App.

Build an offline-first learning application based on the open-source
`donnemartin/system-design-primer` repository.

Target platforms:
- Android (APK/AAB)
- Windows
- macOS
- Linux

The app must work fully offline for lessons, images, flashcards, progress,
bookmarks, notes, search, and local reminders.

## Tech stack

- Flutter for all user interfaces
- Dart for application logic
- Riverpod for state management and dependency injection
- go_router for navigation
- Drift over SQLite for local persistence
- SQLite FTS5 for offline full-text search
- flutter_local_notifications for scheduled reminders
- Apple-style design system in `lib/design` (tokens, springs, materials,
  components) on a `MaterialApp.router` host; Cupertino widgets where they
  fit; no Material ripple or Material look
- flutter_test, mocktail, and integration_test for testing
- GitHub Actions for CI

Do not add a Rust backend unless the user explicitly requests cloud sync,
accounts, server push notifications, or a shared backend service.

## Source content

Since 2026-12-02 the curriculum follows four books (see `docs/CURRICULUM.md`):
*Designing Data-Intensive Applications*, *System Design Interview* Vol. 1 and
Vol. 2, and *Software Engineering at Google*. The System Design Primer is being
phased out (its content stays in the app until Content v2 replaces it).

Content rules:
- **Hard rule: never copy or closely paraphrase text, figures, tables, code or
  problem write-ups from the books into the app or the repo.** Lessons, cards,
  quizzes, exercises and diagrams are original Sysarch work. Books are cited
  only as "Go deeper" references (book, chapter, title, page).
- Book PDFs and any text extracted from them stay outside the repo and are
  never committed.
- Lesson sources live in `content/` as original Markdown/YAML; the pipeline
  converts them into bundled JSON (schema and IDs as before).
- Bundle lessons, images, and flashcards with the app; no network at runtime.
- Store a content schema/version so future content updates can migrate safely.

## Architecture

Use this layering:

UI widgets
  -> Riverpod controllers/notifiers
  -> Repositories
  -> Drift database and bundled assets

Rules:
- Keep UI independent from database and business logic.
- Keep spaced-repetition logic in a pure Dart service.
- Use repositories for all database access.
- Use immutable models where practical.
- Do not put SQL, Drift queries, or file-system logic directly in widgets.
- Use stable content IDs/slugs, not Markdown line numbers, for user data.

## Core domain model

- Topic: a major learning unit, such as scalability, caching, or load balancing
- Section: a subsection within a topic
- Resource: image, diagram, link, or external reference
- Flashcard: question/answer card linked to a topic
- Review: spaced-repetition state and history for a card
- QuizQuestion: interactive practice question
- Progress: per-topic and overall completion state
- Bookmark: user-saved content reference
- Note: user-created note linked to content
- SearchIndex: FTS5-indexed searchable content

## Progress rules

Track both topic and overall progress.

Topic progress must consider:
- Lessons/sections completed
- Flashcards mastered or reviewed
- Quiz score
- Exercises completed

Suggested weighting:
- 40% lessons
- 30% flashcards
- 20% quizzes
- 10% exercises

Never mark a topic complete solely because the user opened it.

## Spaced repetition

Use SM-2 or a compatible spaced-repetition algorithm.

Required review actions:
- Again
- Hard
- Good
- Easy

Store:
- due date
- interval
- ease factor
- repetition count
- review history
- last reviewed timestamp

Keep scheduling logic pure and unit-testable. Do not couple it to Flutter
widgets, Drift, or notification code.

## UI requirements

- Support phone, tablet, and desktop layouts.
- Use responsive breakpoints based on available width.
- Use bottom navigation below 600 logical pixels.
- Use a navigation rail or sidebar for wider layouts.
- Support System, Light, and Dark themes.
- Do not rely on color alone to communicate progress or correctness.
- Ensure text remains readable when system font scaling is increased.
- Add semantic labels to custom controls, progress indicators, and images.
- Support keyboard navigation on desktop.
- Test with TalkBack, VoiceOver, Narrator, and Orca where applicable.
- Use only `lib/design` tokens in features: no raw `Color`, font size,
  `Duration`, or `Curve`.
- Gesture-driven motion must use `AppMotion` springs, start from the current
  value, and inherit release velocity. Never block input during a transition.
- Respect Reduce motion (cross-fade) and Reduce transparency (solid materials).
- Keep native window controls, system back, and platform shortcut modifiers.

## Search

Implement offline search using SQLite FTS5.

Search across:
- Topic titles
- Section headings
- Lesson body text
- Glossary terms
- Flashcard fronts and backs
- Image captions
- User notes
- Bookmarks

Debounce search input. Show matched terms and allow filtering by content type.

## Notifications

Use local scheduled notifications for the first version.

- Let users choose a daily reminder time.
- Remind users only when reviews are due.
- Do not notify users who completed the day’s review.
- Handle Android notification permissions and battery optimization.
- Do not implement server push notifications unless explicitly requested.

## Analytics and privacy

- Analytics must be opt-in.
- Do not upload notes, flashcard contents, or full progress histories.
- Use pseudonymous IDs, not names or email addresses.
- Queue analytics events locally and send only after consent.
- Add crash reporting only with clear privacy disclosure.

## Testing

Before considering work complete, run:

```bash
flutter analyze
flutter test
```

For database, repository, or UI changes, also run relevant tests:

```bash
flutter test test/path/to/file_test.dart
```

For integration tests:

```bash
flutter test integration_test
```

Required test coverage:
- Content parsing and migration
- Progress calculation
- SM-2 scheduling
- Drift database operations
- Search indexing
- Critical user flows

## Git conventions

Use Conventional Commits:

- feat: add spaced repetition review screen
- fix: correct topic progress calculation
- refactor: extract flashcard repository
- test: add SM-2 scheduling tests
- docs: update content pipeline instructions
- chore: update Flutter dependencies

Do not commit generated build artifacts, secrets, API keys, or local databases.

## Completion workflow (every phase or step)

1. Finish the work and verify it (`flutter analyze`, `flutter test`, and the
   pipeline checks when content changed).
2. Show Jeevan the result and **wait for explicit approval**. Never commit
   or push before that.
3. After approval, commit with Conventional Commits and push to `main` of
   https://github.com/jeevansai-k/sysarch. Never force-push.
4. Then update the Notion project page with anything that changed (phase
   status, decisions, open items, changelog with commit hashes):
   https://app.notion.com/p/4237e7127275816da848e72c4849af2c

## Working with Claude

- Ask before adding a new dependency.
- Prefer small, incremental changes.
- Do not invent repository content; use the cloned source content.
- If requirements are ambiguous, ask before implementing.
- When changing data models, include a Drift migration.
- When changing user-facing features, add or update tests.
- Keep this file short; move detailed implementation plans to `plan.md`.
- Detailed design specs live in `plan.md` §9–§11.