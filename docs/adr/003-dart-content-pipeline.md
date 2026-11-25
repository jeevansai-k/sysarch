# ADR-003: Content pipeline as a Dart CLI

- Status: Accepted (2026-11-25)
- Context: Upstream content is Markdown, raw HTML, Jupyter notebooks and Anki
  `.apkg` (zip + SQLite). It must become app-ready JSON + images at build time,
  deterministically.
- Decision: A separate Dart package `tool/content_pipeline` (one language for
  the whole project). It uses `markdown`, `html`, `archive`, `sqlite3`,
  `yaml`, `crypto`, `path`, `highlight` (pipeline only, never shipped) and the
  external `cwebp`/`dwebp` CLIs. Topic splitting is driven by reviewed YAML
  maps, not heuristics. The upstream commit is pinned in
  `config/content.lock.json`.
- Consequences: `dart run tool/content_pipeline/bin/build_content.dart --check`
  in CI proves the committed assets are reproducible. Image bytes depend on
  the `cwebp` version, so `--check` compares image *source hashes*, not WebP
  bytes.
