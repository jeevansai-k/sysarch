# Sysarch content pipeline

Turns the pinned `system-design-primer` clone into the app's offline content
(`assets/content/`). Design: plan.md §6, ADR-003, ADR-004.

## Run

```bash
# from the project root (needs resource/system-design-primer at the locked commit and `webp` tools)
dart run tool/content_pipeline/bin/build_content.dart            # build + report
dart run tool/content_pipeline/bin/build_content.dart --check    # CI: committed assets reproducible?
dart run tool/content_pipeline/bin/build_content.dart --force-images   # re-encode all WebP
dart run tool/content_pipeline/bin/build_content.dart --update-lock    # accept a new upstream HEAD
```

Review `build/content_report.md` after every run that changes content.

## Inputs (`config/`)

| File | Purpose |
|---|---|
| `content.lock.json` | Upstream repo + pinned commit |
| `topic_map.yaml` | Tracks → topics (README anchors), ignored headings, anchor redirects |
| `exercises.yaml` | System-design and OOD exercises, in README order |
| `image_map.yaml` | Remote imgur IDs → local repo files; known-unavailable images |
| `card_overrides.yaml` | Links for Anki cards whose front matches no heading |
| `derived_exclude.yaml` | Derived cards/quiz questions/glossary pruned after review |
| `id_aliases.yaml` | Renamed or removed stable IDs (protects user data) |

## Outputs (`assets/content/`)

`content_manifest.json` (schema/content version, upstream commit, counts),
`tracks.json`, `topics/*.json`, `cards/{system-design,exercises,ood,derived}.json`,
`exercises/*.json`, `quizzes/*.json`, `glossary.json`, `images.json` +
`images/*.webp`, `attribution.json` (CC BY 4.0), `ids.json` (stable IDs).

The build fails on unresolved links, missing topics, unmapped cards,
duplicate IDs, or a stable ID that disappears without an alias.

## Test

```bash
cd tool/content_pipeline && dart test
```
