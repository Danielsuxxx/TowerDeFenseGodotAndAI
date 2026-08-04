# 2026-08-03 UI Occlusion Guard Trace

- Context: repeated HUD overlap regressions during graybox gameplay iteration.
- Decision: convert screenshot feedback into canonical HUD layout rectangles plus a deterministic overlap probe.
- Project change:
  - added `res://scripts/ui/hud_layout.gd` as centralized HUD layout baseline,
  - routed HUD drawing through the new layout helper,
  - added `res://tests/ui_layout_probe.gd`,
  - recorded the baseline in project and kit documentation.
- Intended effect:
  - stop reintroducing panel overlap by accident,
  - keep runtime drawing viable while final UI architecture is still deferred,
  - make screenshot review produce a reusable constraint instead of one-off visual commentary.
- Non-goal:
  - this does not introduce a full Control-based UI framework,
  - this does not solve final art integration,
  - this does not change gameplay geometry.
