# Runtime Refactor and Bug Audit

Status: implemented and runtime-verified for the covered paths.

Scope: restore a parseable authority layer, isolate HUD presentation from the scene coordinator, and make headless combat probes deterministic. No gameplay rule, combat value, route, map geometry, or asset binding was changed.

## Changes

- Rebuilt `GameSession` as the single authority for phase, economy, hand, slots, promotion, suppression, and settlement state. Broken string literals that prevented script parsing were removed.
- Extracted HUD drawing into `scripts/ui/main_hud_renderer.gd`.
- Kept `scripts/main.gd` as the scene coordinator: input dispatch, runtime instance ownership, combat orchestration, and world drawing.
- Replaced dynamic dictionary-dot access in the coordinator's high-risk result/request paths with explicit keyed access.
- Converted anchor-reach and defeat probes from real-frame waiting to fixed simulation steps.

## Verification

- Godot 4.7.1 editor import completed without script errors: `logs/2026-07-31-refactor-import.log`.
- Main scene headless startup completed: `logs/2026-07-31-final-main-headless.log`.
- Session smoke passed: `logs/2026-07-31-final-smoke.log`.
- Spawn, combat resolution, focus targeting, feedback counters, madness spawn, and madness suppression probes passed in the first suite.
- Anchor reach, defeat, and full victory probes passed after deterministic-step repair: `logs/2026-07-31-rerun-anchor_reach_probe.log`, `logs/2026-07-31-rerun-defeat_probe.log`, `logs/2026-07-31-final-victory.log`.

## Remaining Constraint

The project IR and the kit task-routing JSON still contain legacy encoding/JSON hygiene issues. The gameplay runtime is verified independently, but the full IR validator cannot currently complete until that separate governance-data repair is approved and performed.
