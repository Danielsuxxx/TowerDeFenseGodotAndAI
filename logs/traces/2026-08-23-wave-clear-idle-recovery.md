# 2026-08-23 wave-clear idle recovery trace

## Symptom

At wave settlement, deployed characters could freeze on visibly incorrect anticipation, release, or recovery poses instead of returning to idle.

## Root cause

`TranscendentUnit.tick_attack()` owned both combat logic and the decay of `attack_flash` / `attack_windup`. The main loop stops calling that method immediately after the last enemy resolves and the session leaves `COMBAT`, so whichever action frame was active at that instant became permanent throughout `WAVE_CLEAR`.

## Repair

- Added `TranscendentUnit.settle_to_idle()` to clear presentation-only action timers and reset the idle animation clock without touching attack cooldown, combat values, or facing.
- `main._on_phase_transition()` now settles every live unit whenever the session enters a non-combat phase.
- Added `unit_idle_recovery_probe.gd` against the real main-scene phase-transition path. It verifies timer cleanup, authored idle-column selection, retained facing, and that entering combat does not erase a valid release pose.

## Evidence

- Godot 4.7.1 editor import/script registration: pass.
- `unit_idle_recovery_probe.gd`: pass.
- `combat_motion_timing_probe.gd`: pass.
- `unit_direction_visual_probe.gd`: pass.
- `smoke.gd`: pass.
- `ui_layout_probe.gd`: pass.
- `full_playthrough_probe.gd`: VICTORY, anchor 9/10.
- Module boundaries and runtime capture policy: pass.
