# 2026-07-30 Combat Feedback Slice

## Scope

This pass improves combat readability and pacing feedback for the approved P0 match loop. It does not add new units, enemies, maps, economy rules, or final art assets.

## Player-visible changes

- Waves now have a short approach beat before the first spawn instead of feeling instant and abrupt.
- Route entries pulse when enemies spawn, making the source lane easier to read.
- Floating combat text now marks hits, spirit rewards, leaks, and enemy entry.
- The battlefield now carries a stronger danger tint when anchor pressure rises.
- A dedicated wave-status panel shows spawned, alive, defeated, leaked, anchor integrity, and a post-wave summary.

## Implementation notes

- Combat feedback is presentation-only state that reads from runtime events already owned by the match loop.
- Settlement, rewards, anchor damage, and targeting authority remain in the existing gameplay path.
- Headless probes were updated to step deterministic combat time explicitly so they remain stable after the new real-time pre-spawn delay.

## Validation

- `node validate-ir.mjs --kit-root .. --ir-dir ..\\ir`: exit 0, 0 warnings.
- Godot 4.7.1 headless editor import: exit 0; `logs/2026-07-30-combat-feedback-import.log`.
- `tests/smoke.gd`: exit 0; `SMOKE_PASS: preparation deployment atomicity verified.`
- `tests/combat_spawn_probe.gd`: exit 0; `SPAWN_PROBE_PASS: combat wave enqueued and at least one enemy advanced through runtime spawn.`
- `tests/combat_resolve_probe.gd`: exit 0; `COMBAT_RESOLVE_PASS: unit killed enemy and wave settled.`
- `tests/combat_focus_probe.gd`: exit 0; `COMBAT_FOCUS_PASS: selected target is prioritized and fallback remains nearest enemy.`
- `tests/wave_feedback_probe.gd`: exit 0; `WAVE_FEEDBACK_PASS: presentation counters and summary match the resolved wave.`

## Known limits

- This remains a graybox combat-feedback pass, not a final art or FX pass.
- Enemy and ally runtime visuals are still temporary representations and do not yet reflect the new illustrated art direction.
