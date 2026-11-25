# ADR-001: Apple-style design system on a Material host

- Status: Accepted (2026-11-25)
- Context: The owner wants an Apple-style look and feel on Android, Windows,
  macOS and Linux. Flutter 3.50 ships Material and Cupertino as separate
  packages (`material_ui`, `cupertino_ui`); `package:flutter/cupertino.dart`
  is deprecated.
- Decision: Build our own design system in `lib/design` (tokens, typography,
  `AppSpring` motion, glass materials, components). `MaterialApp.router`
  (from `material_ui`) is only the app host (localizations, text selection,
  overlays). No ripples (`NoSplash`). Cupertino widgets (switch, segmented
  control, date picker) come from `cupertino_ui` **once that dependency is
  approved** (not yet added).
- Consequences: Full control over the Apple feel on every OS; more component
  work in Phase 2. Native window controls, system back and shortcut modifiers
  stay platform-native (plan.md §9.1, Familiarity). SF Pro is used only on
  macOS (license); Inter elsewhere.
