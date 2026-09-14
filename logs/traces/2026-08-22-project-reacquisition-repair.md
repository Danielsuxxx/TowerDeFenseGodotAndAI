# 2026-08-22 Project reacquisition and repair trace

## Scope

Reacquired the project after the Kimi3 + WorkBuddy continuation and audited the current playable build, generated art pipeline, runtime errors, stale probes, and visible HUD containment. This repair does not change combat values, waves, economy, routes, slots, or anchor geometry.

## Baseline defects reproduced

- Title art and all five portraits used `Image.load_from_file`, which Godot 4.7.1 warned would not work after export.
- Four generated unit sources were 10x4 while the processor sliced them as 8x4; runtime sheets contained half characters and neighboring-frame fragments.
- `sequence_progression_probe.gd` asserted retired English sequence names and failed.
- `input_routing_probe.gd` referenced removed `BattlefieldLayout.action_rect` and failed to parse.
- Blocking and role probes printed PASS while emitting `get_tree()` null errors from detached nodes.
- Headless playthroughs attempted debug viewport capture and emitted dummy renderer errors.
- Five 96px-high cards extended below the 720px viewport; the existing UI probe did not assert containment.
- `ir/scene-ir.json` referenced an undefined `PLAN-022` even though the implemented title/guide/campaign shell belongs to approved full-game direction `PLAN-021`.

## Repairs

- Imported textures now load through Godot resources and are converted to `ImageTexture` only after import, preserving the CanvasLayer workaround while remaining export-pack safe.
- Sprite processing now records per-source column counts (10 or 8), extracts eight runtime columns, removes separator residue, normalizes frames, and regenerates all eleven sheets.
- Added `sprite_atlas_integrity_probe.gd` and `asset_loading_probe.gd`.
- Updated input and progression probes to current HudLayout authority and Chinese sequence names.
- `CombatFxLayer.instance_for` now rejects detached nodes before tree access.
- Runtime capture disables itself on Godot's `headless` DisplayServer.
- Cards are compacted to 190x68 and show neutral role/block metadata instead of prescribing highground/ground placement.
- UI layout probe now requires every card to remain inside both hand panel and viewport.

## Evidence

- IR validation: pass, 0 warnings.
- Change contract schema: pass (`CHANGE-2026-030`, high risk).
- Sprite atlas integrity: pass for 11 sheets x 32 frames.
- Imported asset loading: pass for title art and five portraits, no export-incompatible warnings.
- Sequence progression, input routing, UI layout, blocking, role identity, smoke: pass.
- Full four-wave playthrough: VICTORY, anchor 9/10, no headless renderer error.
- Visual capture: `work/runtime-captures/latest.png`; all five hand cards are contained and readable.

## Remaining discovered gaps

- Generated assets are materially ahead of `ir/asset-ir.json`, `ir/scene-ir.json` asset bindings, and `resources/assets/project-asset-metadata.seed.json`; the binding gate therefore cannot yet certify the current art set.
- Calibration validation still parses the retired monolithic `battlefield_layout.gd`, while geometry authority now lives in per-map packs.
- Module-boundary budgets still describe the pre-campaign structure (`main.gd` and `game_session.gd` exceed old budgets; input router intentionally delegates to HudLayout).
- Only sequence 9, 8, and 7 have explicit mechanical identity. Sequence 6 through 0 currently change names and scalar stats but do not yet provide approved tier-specific skills.
- Generated-art release licensing remains unresolved; this repair does not change that status.
