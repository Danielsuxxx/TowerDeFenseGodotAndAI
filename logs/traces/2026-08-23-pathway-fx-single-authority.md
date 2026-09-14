# 2026-08-23 pathway FX single-authority trace

## Symptom

The old code-drawn pathway skill presentation was still visible after the authored 4x5 pathway VFX atlas had been integrated. In combat, both systems rendered on the same attack, creating oversized pillars, rings, tracers, and burst clutter.

## Root cause

`CombatFxLayer.spawn_pathway_attack()` always called `_spawn_atlas_burst()` and then unconditionally executed the legacy pathway `match`. The earlier trace described code-drawn effects as a safe fallback, but the implementation treated them as an additional layer.

## Repair

- `_spawn_atlas_burst()` now reports whether it successfully enqueued an authored burst.
- A successful atlas burst ends presentation dispatch for that attack.
- The original procedural effects moved behind `_spawn_legacy_pathway_attack()` and run only when the atlas or pathway mapping is unavailable.
- The combat FX probe now fails if any legacy bolt, beam, ring, or spark is stacked while the atlas is valid, and separately proves the fallback still works without the atlas.

## Evidence

- Godot 4.7.1 editor import/parse: pass.
- Authored-atlas/legacy-fallback exclusivity probe: pass for all five pathways.
- Combat motion and wave-clear idle recovery: pass.
- Smoke and deterministic full playthrough: VICTORY, anchor 9/10.
- Module boundaries and runtime capture policy: pass.
- Live OpenGL capture: `work/runtime-captures/latest.png`; legacy verdict pillar/ring stacking is absent.
