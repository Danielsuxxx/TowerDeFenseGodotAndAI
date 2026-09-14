# 2026-08-23 Combat motion timing trace

## Scope

Make character direction and skill delivery feel less mechanical without changing combat outcomes or regenerating the accepted character art.

## Asset finding

- The five accepted unit sheets are 8 columns by 4 rows at 96px per cell.
- Rows provide only down, left, right, and up source views. Columns provide subtle pose variants.
- Therefore the current assets cannot honestly support a final authored eight-direction claim. Direct batch regeneration would risk identity and style consistency across all five characters.

## Implemented

- Added a deterministic eight-sector heading adapter. Cardinal sectors use their authored rows; diagonal sectors use the nearest side row plus a bounded lean and vertical bias.
- Added a pre-fire anticipation state during the final portion of the existing cooldown. It changes pose and source cue but never delays or advances damage.
- Split animation columns into anticipation, release, early recovery, late recovery, and idle phases.
- Strengthened directional release recoil and made the source flash readable on the first release frame.
- Added a 45ms target-local visual hit stop. Enemy animation freezes and the sprite recoils, while path movement and all combat logic continue.
- Applied the same eight-sector pose adapter to enemies so diagonal path segments do not snap at one four-direction threshold.

## Evidence

- `combat_motion_timing_probe.gd`: pass; covers eight sectors, bounded diagonal adjustment, four distinct motion phases, unchanged cooldown boundary, and visual-only hit stop.
- `unit_direction_visual_probe.gd`: pass.
- Blocking, role identity, pathway FX, and smoke probes: pass.
- Fixed-step full playthrough: two identical VICTORY results, anchor 9/10.
- Automated combat capture: `work/runtime-captures/latest.png`; scene hierarchy and actor silhouettes remain clear under active effects.

## Remaining limitations

- Runtime diagonal adaptation improves transitions but does not replace real diagonal source art.
- The next art-safe step is one character sample: generate and review four diagonal rows plus anticipation/release silhouettes before expanding the atlas contract to all characters.
- A still screenshot verifies composition but not cadence; cadence is currently covered by deterministic state probes and still needs human normal-speed play review.
- The global module-boundary gate remains blocked by pre-existing `game_session.gd`, `main_input_router.gd`, and `main.gd` debt.
