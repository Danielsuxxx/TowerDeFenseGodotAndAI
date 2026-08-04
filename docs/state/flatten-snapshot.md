# Project Flatten Snapshot

Generated at: 2026-08-03T10:02:40.990Z
Project root: `C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense`

## Project Status

- Project: `MyTowerDefense`
- Planning title: `失控序列：诡秘塔防`
- Status: `slice_03_grid_graybox_runtime_verified`
- Current slice: P0 grid-graybox battlefield with synchronized routes, deploy surfaces, anchor lane, and editor/runtime calibration
- Engine: `4.7.1.stable.official.a13da4feb`

## Progress Snapshot

| Dimension | Status | Summary |
| --- | --- | --- |
| Engineering stability | 72/100 | Core runtime paths, calibration sync, binding sync, and the focused graybox refactor now pass the hardened quality gates; main.gd is thinner but still not fully slimmed down. |
| Gameplay completion | 60/100 | Deployment, promotion, madness, suppression, waves, combat, victory, and defeat remain implemented, but the next gain must come from better tactical feel rather than more systems. |
| Scene blockout completion | 70/100 | The battlefield now reads as a synchronized tile-grid graybox with route cells, deploy surfaces, facing, anchor lane, and editor/runtime calibration aligned to one authority. |
| Vision realization | 44/100 | The visible battlefield language is now materially closer to the intended grid-strategy direction, but the actual fun, pressure, and sequence fantasy still need play-driven refinement. |
| Art implementation | not_started | Formal production art for battlefield units, enemies, overlays, and unified UI styling still has not started. |

## Runtime Scene Overview

- Root scene: `scenes/main.tscn`
- Scene IR: `ir/scene-ir.json`
- Root node: `Main : Node2D`

### Ext Resources

- `1_main` Script -> `res://scripts/main.gd`
- `2_preview` Script -> `res://scripts/editor/scene_preview_overlay.gd`

### Actual Scene Nodes

- `Main` (Node2D)
- `World` (Node2D)
- `World/BuildSlots` (Node2D)
- `World/BattlefieldRenderer` (Node2D)
- `World/EditorPreviewOverlay` (Node2D)
- `World/RuntimeUnits` (Node2D)
- `World/RuntimeEnemies` (Node2D)
- `World/RuntimeProjectiles` (Node2D)
- `HUD` (CanvasLayer)
- `HUD/HudRenderer` (Node2D)

### IR Runtime Containers

- `World/RuntimeUnits`
- `World/RuntimeEnemies`
- `World/RuntimeProjectiles`

### IR Runtime Instances

- `TOWER-SAILOR-S9` -> `res://scenes/towers/transcendent_unit.tscn` in `World/RuntimeUnits`
- `ENEMY-FOG-ZOMBIE` -> `res://scenes/enemies/enemy.tscn` in `World/RuntimeEnemies`

## Drift Signals

- IR-only node declarations: none
- Scene-only node declarations: none

## Architecture Boundaries

| File | Actual lines | Budget |
| --- | --- | --- |
| `scripts/services/combat_runtime_coordinator.gd` | 101 | 160 |
| `scripts/services/game_session.gd` | 316 | 320 |
| `scripts/ui/main_hud_renderer.gd` | 132 | 260 |
| `scripts/services/main_input_router.gd` | 45 | 140 |
| `scripts/services/combat_event_resolver.gd` | 38 | 180 |
| `scripts/services/combat_loop_orchestrator.gd` | 40 | 180 |
| `scripts/services/battlefield_slot_geometry.gd` | 23 | 120 |
| `scripts/services/prepare_advisor_service.gd` | 139 | 220 |
| `scripts/ui/battlefield_renderer.gd` | 177 | 220 |
| `scripts/ui/formation_overlay_renderer.gd` | 86 | 220 |
| `scripts/main.gd` | 523 | 640 |

## Active Change Contract

- Contract: `CHANGE-2026-017`
- Scope: Densify the battlefield by converting dead tiles into a mix of additional deploy decisions and explicit blocked geometry so the board reads as intentional instead of empty.
- Risk level: `medium`
- Authoritative modules: `res://scripts/config/battlefield_layout.gd`, `res://scripts/ui/battlefield_renderer.gd`, `res://resources/calibration/scene-calibration.v1.json`, `res://tests/formation_overlay_probe.gd`
- Acceptance checks: The board has fewer visually dead cells and more meaningful decision points. | Remaining non-deploy tiles are visually marked as intentional blocked geometry rather than blank filler. | Layout authority, calibration authority, input routing, and combat regressions still pass.

## Verification Entrypoints

- Contract probe: `res://tests/formation_overlay_probe.gd`
- Contract probe: `res://tests/input_routing_probe.gd`
- Contract probe: `res://tests/combat_focus_probe.gd`
- Contract probe: `res://tests/smoke.gd`
- Test script: `res://tests/anchor_reach_probe.gd`
- Test script: `res://tests/battlefield_stance_probe.gd`
- Test script: `res://tests/blocking_probe.gd`
- Test script: `res://tests/combat_focus_probe.gd`
- Test script: `res://tests/combat_resolve_probe.gd`
- Test script: `res://tests/combat_spawn_probe.gd`
- Test script: `res://tests/defeat_probe.gd`
- Test script: `res://tests/formation_overlay_probe.gd`
- Test script: `res://tests/formation_synergy_probe.gd`
- Test script: `res://tests/input_routing_probe.gd`
- Test script: `res://tests/madness_probe.gd`
- Test script: `res://tests/madness_suppression_probe.gd`
- Test script: `res://tests/pathway_enemy_duty_probe.gd`
- Test script: `res://tests/prepare_advice_probe.gd`
- Test script: `res://tests/promotion_tension_probe.gd`
- Test script: `res://tests/role_identity_probe.gd`
- Test script: `res://tests/runtime_capture_probe.gd`
- Test script: `res://tests/sequence_progression_probe.gd`
- Test script: `res://tests/smoke.gd`
- Test script: `res://tests/surface_bias_probe.gd`
- Test script: `res://tests/victory_probe.gd`
- Test script: `res://tests/wave_feedback_probe.gd`
- Test script: `res://tests/wave_preview_probe.gd`

## Next Focus

- Playtest whether the new grid board actually creates better blocking, facing, and lane-pressure decisions.
- Push the minimum slice from merely readable to tactically interesting before beginning formal art production.
- Continue slimming high-fanout runtime files without breaking the hardened gate sequence.