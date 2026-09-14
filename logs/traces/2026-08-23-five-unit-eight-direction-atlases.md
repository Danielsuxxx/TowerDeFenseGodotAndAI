# Five-unit authored eight-direction atlas trace

Date: 2026-08-23  
Change contract: `CHANGE-2026-035`  
Outcome: integrated with per-card legacy fallback; release license unresolved.

## Why the production contract changed

Combining the accepted four cardinal rows with separately generated diagonal rows would make the character change detail, scale, and identity while turning. Instead, each character received one coherent 4-stage x 8-direction generated master. A deterministic assembler expanded those 32 key poses into the runtime's 8-frame x 8-direction contract.

## Generated masters

OpenAI built-in ImageGen used each accepted four-direction sheet as the identity authority and the successful Sailor diagonal sample as the pixel-density/polish reference. Five distinct prompts preserved pathway identity while specifying one action language:

- Sailor: coiled harpoon wind-up and long low thrust.
- Spectator: guarded psychic concentration and projected mind-ripple cast.
- Hunter: concealed crouch and low ambush slash.
- Arbiter: squared verdict wind-up and projected scales of judgment.
- Seer: compressed divination orb and forward release with counter-spiraling robe.

All prompts required exactly 4 columns x 8 rows: idle, anticipation, release, recovery across right, down-right, down, down-left, left, up-left, up, and up-right. Full prompt template, identity invariants, paths, and hashes are stored in `assets/generated/runtime/units_8dir/unit_8dir_atlases.meta.json`.

## Alpha and grid repair

- Sailor, Hunter, Arbiter, and Spectator passed generated alpha extraction. Spectator retains colored RGB under alpha-zero pixels, which is harmless at runtime.
- Seer background extraction twice returned an opaque checkerboard. The assembler therefore flood-fills only boundary-connected bright neutral pixels, preserving enclosed face/orb highlights.
- The Seer's left-facing release orb crossed a generated stage boundary. The assembler imports the six-pixel authored spill into the release crop, then removes the abandoned tiny component from anticipation.
- No generated result writes directly to runtime. `work/imagegen/assemble_unit_8dir_atlases.py` owns all slicing, common scale, baseline, 96px cells, 8-frame expansion, hashes, and edge validation.

## Runtime integration

`UnitSpriteLibrary` first loads the new 768x768 atlas and verifies its dimensions; otherwise it falls back to the accepted 768x384 sheet. Authored atlases map the heading sector directly to rows 0-7. Legacy sheets retain the previous four-row mapping and bounded diagonal adapter.

Runtime column cadence:

1. idle A
2. idle B
3. anticipation A
4. anticipation B
5. release A
6. release B
7. recovery A
8. recovery B

## Verification

- Godot headless import: pass for five review masters and five runtime atlases.
- `unit_8dir_atlas_probe.gd`: pass; five atlases, 320 populated frames, exact sector rows, transparent margins, action-stage difference, metadata, runtime binding.
- `unit_direction_visual_probe.gd`: pass.
- `combat_motion_timing_probe.gd`: pass.
- `asset_loading_probe.gd`: pass.
- `sprite_atlas_integrity_probe.gd`: pass for all legacy fallback sheets.
- `smoke.gd`: pass.
- `full_playthrough_probe.gd`: pass; VICTORY, anchor 9/10.
- Real rendered demo capture: pass at `work/runtime-captures/latest.png`.

The aggregate quality harness reaches IR and change-contract success, then stops on three debts that predate this slice: `game_session.gd` is 324/320 lines, `main.gd` is 705/640 lines, and `main_input_router.gd` imports `res://scripts/ui/`. These are recorded as global blockers rather than attributed to the atlas change.
