# Project Flatten Snapshot

Generated at: 2026-08-23T15:10:18.539Z
Project root: `C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense`

## Project Status

- Project: `MyTowerDefense`
- Planning title: `失控序列：诡秘塔防`
- Status: `playable_two_map_combat_audiovisual_polish`
- Current slice: Two-map four-wave playable build with five authored eight-direction actor atlases, five pathway VFX and attack-audio languages, an occult music loop, campaign shell, and sequence promotion
- Engine: `4.7.1.stable.official.a13da4feb`

## Progress Snapshot

| Dimension | Status | Summary |
| --- | --- | --- |
| Engineering stability | 86/100 | Core loop, authored actor atlases, motion timing, idle recovery, pathway FX, modular audio direction, input/UI geometry, formation behavior, smoke, capture policy, and deterministic full playthrough probes pass. Audio uses a bounded eight-voice pool and fails safely without a device. The aggregate harness still stops at two older governance drifts in per-map calibration validation and generated-asset metadata reconciliation. |
| Gameplay completion | 72/100 | Deployment, blocking, focus fire, promotion, madness, suppression, economy, four waves, victory/defeat, tutorial, map selection, and two maps are playable. Sequence 9 to 7 has distinct mechanics; sequence 6 to 0 still lacks approved tier-specific skill evolution. |
| Scene blockout completion | 89/100 | The 8x5 tile battlefield, two map packs, Manhattan routes, deploy surfaces, facing, actor foot-depth, world/HUD containment, editor preview, and runtime rendering are implemented. |
| Vision realization | 81/100 | The occult grid-strategy direction now has authored eight-direction identities, single-source pathway effects, distinct attack timbres for five pathways, ritual music, audible promotion/madness/suppression/result causality, deterministic idle recovery, and readable friend/foe shapes. Tactical discovery is still weakened by shallow late-sequence skills and a generous default strategy result. |
| Art implementation | 74/100 | Terrain atlas, title art, five portraits, six enemy sheets, five 64-frame authored eight-direction unit atlases, a 4x5 pathway VFX atlas, one 32-second music loop, and thirteen gameplay SFX are integrated. Visual release licensing, final micro-animation polish, enemy-art parity, final composed audio replacement, and asset-registry reconciliation remain open. |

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
- `11_audio` Script -> `res://scripts/audio/audio_director.gd`

### Actual Scene Nodes

- `Main` (Node2D)
- `AudioDirector` (Node)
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
- Scene-only node declarations: none

## Architecture Boundaries

| File | Actual lines | Budget |
| --- | --- | --- |
| `scripts/services/combat_runtime_coordinator.gd` | 110 | 160 |
| `scripts/services/game_session.gd` | 294 | 320 |
| `scripts/ui/main_hud_renderer.gd` | 241 | 260 |
| `scripts/services/main_input_router.gd` | 46 | 140 |
| `scripts/services/combat_event_resolver.gd` | 38 | 180 |
| `scripts/services/combat_loop_orchestrator.gd` | 40 | 180 |
| `scripts/services/battlefield_slot_geometry.gd` | 23 | 120 |
| `scripts/services/prepare_advisor_service.gd` | 177 | 220 |
| `scripts/ui/battlefield_renderer.gd` | 176 | 220 |
| `scripts/ui/formation_overlay_renderer.gd` | 86 | 220 |
| `scripts/main.gd` | 624 | 640 |

## Active Change Contract

- Contract: `CHANGE-2026-039`
- Scope: Add a first production-oriented audio layer: one seamless occult battlefield music loop, bounded causal gameplay SFX, independent audio buses, and event integration without changing simulation outcomes.
- Risk level: `high`
- Authoritative modules: `res://scripts/audio/audio_director.gd`, `res://scenes/main.tscn`, `res://scripts/main.gd`, `res://scripts/entities/transcendent_unit.gd`, `res://assets/audio/`, `res://resources/audio/audio-manifest.r1.json`, `res://work/audio/generate_audio_assets.py`, `res://tests/audio_runtime_probe.gd`
- Acceptance checks: A project-authored 32-second stereo occult battle loop loads, loops, and plays through a dedicated Music bus. | Thirteen project-authored mono SFX cover UI, deployment, wave start, pathway attacks, sequence tension, suppression, victory, and defeat through a bounded voice pool. | Master, Music, and SFX volume controls are independent and attack sounds are rate-limited. | Missing audio resources fail silently without changing gameplay, and deterministic four-wave result remains identical.

## Verification Entrypoints

- Contract probe: `res://tests/audio_runtime_probe.gd`
- Contract probe: `res://tests/asset_loading_probe.gd`
- Contract probe: `res://tests/combat_fx_visual_probe.gd`
- Contract probe: `res://tests/unit_idle_recovery_probe.gd`
- Contract probe: `res://tests/smoke.gd`
- Contract probe: `res://tests/full_playthrough_probe.gd`
- Contract probe: `res://tests/runtime_capture_probe.gd`
- Test script: `res://tests/anchor_reach_probe.gd`
- Test script: `res://tests/asset_loading_probe.gd`
- Test script: `res://tests/audio_runtime_probe.gd`
- Test script: `res://tests/battlefield_stance_probe.gd`
- Test script: `res://tests/battlefield_visual_hierarchy_probe.gd`
- Test script: `res://tests/blocking_probe.gd`
- Test script: `res://tests/board_metadata_probe.gd`
- Test script: `res://tests/combat_focus_probe.gd`
- Test script: `res://tests/combat_fx_visual_probe.gd`
- Test script: `res://tests/combat_motion_timing_probe.gd`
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
- Test script: `res://tests/sailor_diagonal_sample_probe.gd`
- Test script: `res://tests/sailor_sprite_probe.gd`
- Test script: `res://tests/sequence_progression_probe.gd`
- Test script: `res://tests/smoke.gd`
- Test script: `res://tests/sprite_atlas_integrity_probe.gd`
- Test script: `res://tests/surface_bias_probe.gd`
- Test script: `res://tests/tactical_feel_probe.gd`
- Test script: `res://tests/ui_layout_probe.gd`
- Test script: `res://tests/unit_8dir_atlas_probe.gd`
- Test script: `res://tests/unit_direction_visual_probe.gd`
- Test script: `res://tests/unit_idle_recovery_probe.gd`
- Test script: `res://tests/victory_probe.gd`
- Test script: `res://tests/wave_feedback_probe.gd`
- Test script: `res://tests/wave_feedback_readability_probe.gd`
- Test script: `res://tests/wave_preview_probe.gd`
- Test script: `res://tests/wave_strategy_legibility_probe.gd`
- Test script: `res://tests/wave_tactical_intent_probe.gd`

## Next Focus

- Play all five authored eight-direction characters at normal speed and tune only cadence, scale, or effect overlap that remains hard to read.
- Bring enemy animation density and attack readability closer to the new player-character quality without changing wave logic.
- Design and approve distinct sequence 6-to-0 skill evolution for all five pathways without replacing strategy with prescribed answers.
- Reconcile generated runtime assets across asset-ir, scene-ir, and project asset metadata, then update the calibration gate for per-map authority.
- Run human playtests for dominant strategy, difficulty, readable causation, and map-specific decision quality before adding a third map.