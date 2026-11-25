# ADR-004: Commit generated content assets

- Status: Accepted (2026-11-25, owner approved recommendation D4)
- Decision: `assets/content/` is committed. It is reviewed source content for
  the app, not a build artifact. App builds therefore never need the pipeline
  toolchain or the upstream clone.
- Consequences: Upstream bumps show up as readable JSON diffs plus the content
  report. CI fails if the pipeline output drifts from the committed assets.
