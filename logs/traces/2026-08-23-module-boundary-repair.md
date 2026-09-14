# 2026-08-23 module-boundary repair trace

## Scope

Resolved the three debts that blocked the shared quality harness: `main.gd` over budget, `game_session.gd` over budget, and `main_input_router.gd` importing the UI layer. No HUD rectangles, input meanings, player-facing text, gameplay values, routes, waves, economy, combat, art, or scene geometry changed.

## Structural changes

- Added `scripts/config/hud_geometry.gd` as the dependency-neutral HUD rectangle authority. `scripts/ui/hud_layout.gd` remains the compatibility-facing UI class and inherits the same geometry; input routing reads config directly.
- Added `scripts/ui/main_hud_state_builder.gd` and moved HUD presentation-state assembly out of the runtime coordinator. Public probe hooks in `main.gd` remain as thin delegates.
- Moved stance/cooperation recalculation into `BattlefieldStanceService`, where placement and formation modifiers already belong.
- `main.gd`: 705 -> 600 validator lines (budget 640).
- `game_session.gd`: 324 -> 294 validator lines (budget 320).

## Evidence

- IR validation: pass, 0 warnings.
- Change contract: pass (`CHANGE-2026-036`, high risk).
- Module boundaries: pass.
- Godot 4.7.1 editor import and script-class registration: pass.
- Input routing: pass.
- UI layout and render/hit geometry equality: pass.
- Battlefield stance: pass.
- Preparation/deployment smoke: pass.
- Deterministic four-wave playthrough: VICTORY, anchor 9/10.
- Runtime capture policy: pass.

## Newly reached historical gates

The combined harness now passes the three repaired stages and reaches two pre-existing governance issues already recorded on 2026-08-22:

- `validate-calibration-sync.mjs` only parses constants from the retired monolithic single-map `battlefield_layout.gd`; runtime authority now comes from `MapCatalog` and per-map packs.
- Generated runtime assets are ahead of `ir/asset-ir.json`, so binding synchronization cannot yet certify the art set.

These are outside the runtime/module repair and require a separate project-metadata reconciliation; the reusable kit itself was not modified in this change.
