# 2026-08-23 Battlefield visual hierarchy trace

## Scope

Improve battlefield first-read clarity and impact without changing combat values, paths, deployment rules, target selection, blocking, economy, promotion, or wave composition.

## Screenshot findings

- Enemies shared identical route coordinates and draw depth, so valid sprites collapsed into an unreadable stack.
- Actor art had no stable friend/foe ground-shape language; color carried too much identification work.
- Empty deployment frames and persistent facing/route arrows competed with live combat actors.
- The generated ingress portal cell contained an opaque black chroma-key background.
- The right HUD repeated selected-unit text in adjacent panels. Collapsing the panel exposed older out-of-board decoration placements, proving that UI and world-layer leakage also needed containment.

## Implemented

- Added deterministic visual-only enemy formation offsets. Logical position, route progression, range, blocking, damage, and hit selection remain unchanged.
- Added foot-position `z_index` ordering for units and enemies; combat FX stays at a dedicated higher depth.
- Added hostile pointed ground markers and friendly arc markers, giving shape redundancy beyond color.
- Reduced non-interactive route-arrow, deploy-badge, and empty-slot contrast; deployment affordances regain contrast when a card is selected.
- Built runtime cutout textures for decoration cells whose generated black background acts as chroma key; ingress portals now integrate without rectangular plates.
- Replaced duplicated right-panel text with one selection/detail authority and a compact battlefield legend when nothing is selected.
- Rejected non-ingress decorative placements outside the board bounds so hidden metadata mistakes cannot leak through future HUD changes.

## Evidence

- `battlefield_visual_hierarchy_probe.gd`: pass.
- `ui_layout_probe.gd`: pass.
- `unit_direction_visual_probe.gd`: pass.
- `combat_fx_visual_probe.gd`: pass.
- Blocking, role identity, and smoke regression probes: pass.
- Full four-wave fixed-step playthrough: two consecutive identical results, VICTORY with anchor 9/10.
- Main scene headless parse/boot: pass.
- Automated runtime capture: `work/runtime-captures/latest.png`.

## Remaining limitations

- Most characters still use generated four-direction source sheets; true eight-direction transition frames and authored anticipation/recovery frames remain future art work.
- Empty slot bases are embedded in the terrain atlas, so they can be subdued but not fully transformed into contextual UI without revising the atlas contract.
- The global module-boundary gate still blocks on pre-existing budgets: `game_session.gd` 324/320, `main.gd` 705/640, and `main_input_router.gd` importing UI authority. IR and change-contract validation pass.
- Generated-art release licensing remains unresolved.
