# Plan: System Design Primer Learning App

## Goal

Build an offline-first, cross-platform learning app for the System Design
Primer repository.

The app will help users learn system design through structured topics,
diagrams, flashcards, quizzes, progress tracking, search, notes, bookmarks,
and daily review reminders.

## Product principles

1. Offline first: all core learning features work without internet.
2. Local-first: user progress and notes are stored on device.
3. Simple content pipeline: repository content is preprocessed at build time.
4. Progressive enhancement: cloud sync and server notifications come later.
5. Privacy respecting: analytics and diagnostics require consent.
6. Accessible and responsive: usable on phones and desktops.

## Platforms

| Platform | Deliverable |
|---|---|
| Android | APK for testing, AAB for Play Store |
| Windows | Windows desktop executable/installer |
| macOS | macOS app bundle |
| Linux | Linux desktop build, optionally AppImage/Snap/Flatpak |

## Architecture

```text
Flutter UI
   ↓
Riverpod controllers
   ↓
Repositories
   ↓
Drift / SQLite
   ↓
Bundled content assets
```

### Why this architecture

- Flutter provides one UI codebase for Android, Windows, macOS, and Linux.
- Drift provides typed SQLite persistence, migrations, and offline storage.
- Riverpod separates UI state from business logic and makes testing easier.
- SQLite FTS5 provides fast offline search.
- Local notifications avoid the need for a backend in version 1.

## Content pipeline

### Input

Clone:

```bash
git clone [https://github.com/donnemartin/system-design-primer.git](https://github.com/donnemartin/system-design-primer.git)
```

### Processing

Create a content pipeline that converts repository content into:

- Topic metadata
- Section content
- Images and diagrams
- Flashcards
- Quiz questions
- Search index entries
- Content version metadata

### Output

Generate:

```text
assets/content/content_manifest.json
assets/content/topics/*.json
assets/content/images/*
assets/content/flashcards/*.json
```

The app imports this content into Drift on first launch or after a content
version upgrade.

### Rules

- Do not scrape GitHub web pages.
- Do not fetch content at app runtime.
- Validate all internal links and image paths during the pipeline.
- Optimize images for app size and rendering.
- Preserve source attribution and licensing.
- Make the pipeline deterministic and repeatable.

## Data model

### Topics

```text
id
slug
title
summary
content
order_index
parent_id
content_version
```

### Resources

```text
id
topic_slug
type // image, diagram, link
path_or_url
caption
alt_text
```

### Flashcards

```text
id
deck_id
topic_slug
front
back
tags
due_at
interval_days
ease_factor
repetitions
last_reviewed_at
```

### Reviews

```text
id
flashcard_id
reviewed_at
quality
interval_days
ease_factor
```

### Progress

```text
id
topic_slug
status
percent_complete
lessons_completed
flashcards_mastered
quiz_score
exercises_completed
updated_at
```

### Bookmarks and notes

```text
id
content_id
title
body
created_at
updated_at
```

### Search index

```text
id
content_type
topic_slug
title
body
```

Use SQLite FTS5 to index searchable text.

## Feature plan

### Phase 1: Foundation

- Create Flutter project.
- Configure Riverpod, go_router, Drift, and Material 3.
- Create app navigation shell.
- Build topic list and topic detail screens.
- Display bundled Markdown-derived content.
- Display images and diagrams.
- Add basic local progress persistence.

### Phase 2: Learning experience

- Import flashcards from the repository’s Anki decks.
- Build flashcard review screen.
- Implement SM-2 scheduling.
- Add daily review queue.
- Add quiz questions and exercises.
- Add topic completion rules.

### Phase 3: User productivity

- Add SQLite FTS5 search.
- Add bookmarks.
- Add notes.
- Add recent searches.
- Add filters for topics, flashcards, images, and notes.
- Add content export for notes.

### Phase 4: Engagement

- Add local scheduled notifications.
- Add daily reminder settings.
- Add streak tracking.
- Add notification permission flows.
- Add opt-in analytics.
- Add crash reporting.

### Phase 5: Quality and release

- Add unit, widget, database, and integration tests.
- Add GitHub Actions CI.
- Add Android, Windows, macOS, and Linux build workflows.
- Add app icons, splash screens, and platform-specific packaging.
- Add accessibility testing.
- Prepare app-store/release documentation.

## Milestones

### Milestone 1: Readable offline app

Deliverable:
- User can browse topics and lessons offline.
- User can view images.
- User can see basic topic and overall progress.

### Milestone 2: Active learning

Deliverable:
- User can review flashcards with spaced repetition.
- User can complete quizzes and exercises.
- Progress updates automatically.

### Milestone 3: Personal learning workspace

Deliverable:
- User can search all content.
- User can bookmark topics.
- User can create and search notes.

### Milestone 4: Habit formation

Deliverable:
- User receives local reminders.
- User can maintain a study streak.
- User can see retention and progress insights.

### Milestone 5: Multi-platform release

Deliverable:
- Android APK/AAB.
- Windows, macOS, and Linux desktop builds.
- Tested, accessible, and production-ready app.

## Testing plan

### Unit tests

- Markdown parsing
- Content migration
- Progress calculation
- SM-2 scheduling
- Search query building
- Bookmark and note repository logic

### Widget tests

- Topic list
- Topic detail
- Progress bar
- Flashcard review controls
- Dark mode
- Empty states
- Search results

### Integration tests

- First launch and content import
- Complete a lesson
- Review a flashcard
- Bookmark a topic
- Create a note
- Search for content
- Update progress

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| Markdown structure changes upstream | Use a versioned content schema and migration pipeline |
| Large image assets increase app size | Optimize, compress, and selectively bundle images |
| Anki deck import complexity | Import card content into a simple custom schema |
| Notification reliability varies by platform | Use local notifications and test per platform |
| Desktop UI feels mobile-like | Use adaptive layouts and desktop navigation patterns |
| Accessibility regressions | Add semantic labels and automated accessibility checks |
| Privacy concerns with analytics | Make analytics opt-in and minimize collected data |

## Deferred decisions

Do not implement these in version 1 unless requirements change:

- User accounts
- Cloud sync
- Rust backend
- Server push notifications
- Social features
- AI-generated explanations
- Live GitHub scraping
- Cross-device progress sync

## Definition of done

A feature is complete when:

- It works offline.
- It has appropriate tests.
- It passes `flutter analyze`.
- It passes `flutter test`.
- It follows the project architecture.
- It supports light and dark themes.
- It is accessible and responsive.
- It does not break existing user progress or content migrations.
- It includes necessary attribution for third-party or repository content.