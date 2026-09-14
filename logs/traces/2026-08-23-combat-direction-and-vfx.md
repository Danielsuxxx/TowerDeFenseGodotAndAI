# 2026-08-23 Combat direction and VFX trace

## Scope

Improve the first-read impact and directional credibility of battlefield characters and skills without changing combat numbers, wave composition, routes, deployment rules, economy, promotion risk, or anchor health.

## Reproduced causes

- `TranscendentUnit` rendered the static deployment-facing row even after acquiring a moving target.
- The attack pose selected one fixed sprite column and immediately returned to a frozen idle frame.
- A full-distance debug-like line was drawn from unit to target, so source, travel, and impact did not read as separate events.
- Five pathway effects used different colors, but several shared the same ring/spark silhouette and remained too small at 1280x720.
- Generated VFX output contained a painted checkerboard rather than real alpha and could not be bound directly.

## Implemented

- Unit rendering now eases toward its live target direction during tracking and snaps precisely on the firing frame. Gameplay-facing cones remain player-authored and unchanged.
- Sprite playback uses a quiet two-frame idle and three-stage attack recovery, plus a small directional recoil and source flash.
- Removed the long unit-to-target debug line. Combat presentation is now source cue -> pathway travel/cast cue -> target impact cue.
- Added five silhouette-distinct VFX languages: storm spear, psychic eye link, gunfire tracer, verdict pillar, and divination star field.
- Generated and postprocessed a 4x5 RGBA atlas at `assets/generated/runtime/fx/pathway_skill_fx_atlas.png`; code-drawn effects remain the safe fallback.
- Added a sidecar metadata record with grid semantics, pathway row mapping, hashes, consumer, postprocess path, and unresolved release-license status.
- Made the full-playthrough probe genuinely fixed-step by disabling inherited automatic processing; previously every `await process_frame` injected a machine-speed-dependent second simulation delta.

## Evidence

- Godot 4.7.1 editor import/parse: pass.
- `unit_direction_visual_probe.gd`: pass.
- `combat_fx_visual_probe.gd`: pass.
- Asset loading, blocking, role identity, smoke: pass.
- Four-wave fixed-step playthrough: two consecutive runs matched exactly, VICTORY with anchor 9/10.
- Automated live capture: `work/runtime-captures/latest.png`; target-facing characters and multiple pathway effects are visible in combat.
- Change-contract and IR gates: pass.

## Known gate debt outside this slice

- The shared quality harness default Windows `kitRoot` path resolves as `C:\\C:\\...`; explicit `--kit-root` is required.
- The module-boundary gate stops on pre-existing budgets: `game_session.gd` 324/320, `main.gd` 710/640, and `main_input_router.gd` importing the UI authority. These files were not changed by this visual slice.
- Generated-art release licensing remains unresolved; the atlas stays `needs_review`.
