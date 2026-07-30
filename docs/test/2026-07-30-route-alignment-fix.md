# 2026-07-30 Route Alignment Fix

## Summary

Updated the runtime enemy route overlay in `scripts/main.gd` so the displayed route and the actual enemy movement route both use the same waypoint source after the fog harbor background swap.

## Why

The runtime background had already been updated to `assets/generated/runtime/fog_harbor_outer_1280x720.png`, but the path overlay and combat movement still relied on older graybox waypoint coordinates. This made the visible path feel disconnected from the new scene composition.

## Implementation

- Replaced duplicated route arrays with one shared `ENEMY_ROUTES` definition.
- Kept the anchor position in a single `ANCHOR_POSITION` constant.
- Rebound `_spawn_enemy()`, `_draw_routes()`, and `_draw_anchor()` to the shared route and anchor data.
- Adjusted the waypoint coordinates to sit more naturally inside the open center corridor of the current background.

## Validation

- `Godot_v4.7.1-stable_win64_console.exe --headless --path ... --quit-after 3 res://scenes/main.tscn`
- `Godot_v4.7.1-stable_win64_console.exe --headless --path ... --quit-after 5 -s res://tests/smoke.gd`

Result on 2026-07-30: both checks passed, and the smoke test reported `SMOKE_PASS: preparation deployment atomicity verified.`
