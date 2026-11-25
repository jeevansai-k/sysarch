# ADR-002: One Drift database, separate content and user tables

- Status: Accepted (2026-11-25)
- Context: v1 of the plan kept SRS fields on the flashcard row, so a content
  update would wipe review history. FTS5 must search lesson text and notes
  together.
- Decision: One SQLite database. `content_*` tables are dropped and reimported
  in one transaction whenever `contentVersion` changes. `user_*` tables are
  versioned with Drift migrations and never dropped. User rows reference
  content only by stable string IDs; `id_aliases` rewrites renamed IDs.
  Progress is computed from facts (reads, card states, attempts), not stored.
- Consequences: Safe content upgrades and simple FTS joins. Orphaned user rows
  (content removed upstream) are kept and shown as "no longer available".
