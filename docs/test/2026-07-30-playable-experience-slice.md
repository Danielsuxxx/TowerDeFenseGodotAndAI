# 2026-07-30 Playable Experience Slice

## Scope

This pass improves comprehension and control of the already approved P0 match loop. It does not add content, change route geometry, or claim a final art treatment.

## Player-visible changes

- Screen-rendered controls expose start-wave, continue, promote, sell, and restart actions.
- Selected cards and deployed units show damage, range, attack speed, sequence, and available next actions.
- Hovering a candidate slot previews the selected card range; selecting a deployed unit shows its range.
- During combat, clicking a live enemy sets the preferred focus target for all friendly units that can reach it.
- Phase-specific guidance, threat count, and victory/defeat overlays make the match state and outcome readable.

## Manual window observation

- Preparation: the Start Wave button was visible; promotion and sell were visibly disabled until a deployed unit was selected.
- Card selection: the selected Sailor card showed its damage, range, and attack speed in the information strip.
- Deployment: after placing the Sailor, spirit changed from 100 to 70; the unit was selected, its attack radius appeared, and promotion/sell became visibly available.
- Combat: Wave 1 entered COMBAT, enemy nodes appeared, and the HUD presented the focus instruction plus a live threat count.

## Automated validation

- `node validate-ir.mjs --kit-root .. --ir-dir ..\\ir` from `gamegen-kit/tools`: exit 0, 0 warnings.
- Godot 4.7.1 editor import: exit 0; `logs/experience-slice-import.log`.
- `tests/smoke.gd`: exit 0; `SMOKE_PASS: preparation deployment atomicity verified.`
- `tests/combat_focus_probe.gd`: exit 0; `COMBAT_FOCUS_PASS: selected target is prioritized and fallback remains nearest enemy.`

## Known limits

- The current battlefield units, deployment boxes, and background remain development placeholders or temporary assets and are not a final visual treatment.
- The combat decision layer presently consists only of target priority. New combat skills, paid actions, or additional systems require separate design approval.
