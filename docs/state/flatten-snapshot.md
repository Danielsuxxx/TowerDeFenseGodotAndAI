# Project Flatten Snapshot

Generated at: 2026-08-05T06:36:06.264Z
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
- `3_tileboard` Script -> `res://scripts/editor/tile_board_painter.gd`
- `4_overlay` Script -> `res://scripts/ui/battlefield_overlay_node.gd`
- `5_deco` Script -> `res://scripts/ui/board_decorations.gd`
- `6_hudcanvas` Script -> `res://scripts/ui/hud_canvas.gd`
- `7_fx` Script -> `res://scripts/ui/combat_fx_layer.gd`
- `8_mapselect` Script -> `res://scripts/ui/map_select_layer.gd`
- `9_guide` Script -> `res://scripts/ui/guide_layer.gd`
- `10_title` Script -> `res://scripts/ui/title_layer.gd`

### Actual Scene Nodes

- `Main` (Node2D)
- `World` (Node2D)
- `World/TileBoard` (TileMapLayer)
- `World/BoardDecorations` (Node2D)
- `World/BuildSlots` (Node2D)
- `World/BattlefieldRenderer` (Node2D)
- `World/EditorPreviewOverlay` (Node2D)
- `World/RuntimeUnits` (Node2D)
- `World/RuntimeEnemies` (Node2D)
- `World/RuntimeProjectiles` (Node2D)
- `HUD` (CanvasLayer)
- `HUD/HudRenderer` (Node2D)
- `MapSelect` (CanvasLayer)
- `MapSelect/MapSelectRenderer` (Node2D)
- `Guide` (CanvasLayer)
- `Guide/GuideRenderer` (Node2D)
- `Title` (CanvasLayer)
- `Title/TitleRenderer` (Node2D)

### IR Runtime Containers

- `World/RuntimeUnits`
- `World/RuntimeEnemies`
- `World/RuntimeProjectiles`

### IR Runtime Instances

- `TOWER-SAILOR-S9` -> `res://scenes/towers/transcendent_unit.tscn` in `World/RuntimeUnits`
- `ENEMY-FOG-ZOMBIE` -> `res://scenes/enemies/enemy.tscn` in `World/RuntimeEnemies`

## Drift Signals

- IR-only node declarations: none
- Scene-only node declarations: `Guide`, `Guide/GuideRenderer`, `MapSelect`, `MapSelect/MapSelectRenderer`, `Title`, `Title/TitleRenderer`, `World/BoardDecorations`, `World/TileBoard`

## Architecture Boundaries

| File | Actual lines | Budget |
| --- | --- | --- |
| `scripts/services/combat_runtime_coordinator.gd` | 101 | 160 |
| `scripts/services/game_session.gd` | 324 | 320 |
| `scripts/ui/main_hud_renderer.gd` | 212 | 260 |
| `scripts/services/main_input_router.gd` | 46 | 140 |
| `scripts/services/combat_event_resolver.gd` | 38 | 180 |
| `scripts/services/combat_loop_orchestrator.gd` | 40 | 180 |
| `scripts/services/battlefield_slot_geometry.gd` | 23 | 120 |
| `scripts/services/prepare_advisor_service.gd` | 177 | 220 |
| `scripts/ui/battlefield_renderer.gd` | 166 | 220 |
| `scripts/ui/formation_overlay_renderer.gd` | 86 | 220 |
| `scripts/main.gd` | 710 | 640 |

## Active Change Contract

- Contract: `CHANGE-2026-001`
- Scope: Repair the session authority parse failure, extract HUD presentation from the main scene coordinator, and stabilize core runtime probes without changing approved gameplay values or map geometry.
- Risk level: `high`
- Authoritative modules: `res://scripts/services/game_session.gd`, `res://scripts/main.gd`, `res://scripts/ui/main_hud_renderer.gd`
- Acceptance checks: The main scene starts without script parse errors. | Deployment, victory, defeat, and anchor-reach runtime probes pass. | HUD presentation is owned by a separate renderer module.

## Verification Entrypoints

- Contract probe: `res://tests/anchor_reach_probe.gd`
- Contract probe: `res://tests/victory_probe.gd`
- Contract probe: `res://tests/defeat_probe.gd`
- Contract probe: `res://tests/smoke.gd`
- Test script: `res://tests/anchor_reach_probe.gd`
- Test script: `res://tests/battlefield_stance_probe.gd`
- Test script: `res://tests/blocking_probe.gd`
- Test script: `res://tests/board_metadata_probe.gd`
- Test script: `res://tests/combat_focus_probe.gd`
- Test script: `res://tests/combat_resolve_probe.gd`
- Test script: `res://tests/combat_spawn_probe.gd`
- Test script: `res://tests/defeat_probe.gd`
- Test script: `res://tests/formation_overlay_probe.gd`
- Test script: `res://tests/formation_synergy_probe.gd`
- Test script: `res://tests/full_playthrough_probe.gd`
- Test script: `res://tests/grid_route_probe.gd`
- Test script: `res://tests/grid_step_motion_probe.gd`
- Test script: `res://tests/hud_message_priority_probe.gd`
- Test script: `res://tests/input_routing_probe.gd`
- Test script: `res://tests/madness_action_probe.gd`
- Test script: `res://tests/madness_probe.gd`
- Test script: `res://tests/madness_suppression_probe.gd`
- Test script: `res://tests/pathway_enemy_duty_probe.gd`
- Test script: `res://tests/prepare_advice_probe.gd`
- Test script: `res://tests/pressure_tactics_probe.gd`
- Test script: `res://tests/promotion_tension_probe.gd`
- Test script: `res://tests/role_identity_probe.gd`
- Test script: `res://tests/route_state_report_probe.gd`
- Test script: `res://tests/runtime_board_capture.gd`
- Test script: `res://tests/runtime_capture_probe.gd`
- Test script: `res://tests/sailor_sprite_probe.gd`
- Test script: `res://tests/sequence_progression_probe.gd`
- Test script: `res://tests/smoke.gd`
- Test script: `res://tests/surface_bias_probe.gd`
- Test script: `res://tests/tactical_feel_probe.gd`
- Test script: `res://tests/ui_layout_probe.gd`
- Test script: `res://tests/victory_probe.gd`
- Test script: `res://tests/wave_feedback_probe.gd`
- Test script: `res://tests/wave_feedback_readability_probe.gd`
- Test script: `res://tests/wave_preview_probe.gd`
- Test script: `res://tests/wave_strategy_legibility_probe.gd`
- Test script: `res://tests/wave_tactical_intent_probe.gd`

## Next Focus

- Playtest whether the new grid board actually creates better blocking, facing, and lane-pressure decisions.
- Push the minimum slice from merely readable to tactically interesting before beginning formal art production.
- Continue slimming high-fanout runtime files without breaking the hardened gate sequence.