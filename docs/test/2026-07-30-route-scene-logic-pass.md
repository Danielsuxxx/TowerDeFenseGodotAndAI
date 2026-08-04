# 2026-07-30 Route Scene Logic Pass

## Purpose

This pass keeps the accepted fog-harbor background and reworks the route presentation so it reads as a ground-attached guide instead of a suspended structural lane.

## Diagnosis

- Route data and rendered route were previously synchronized, but the visual language still behaved like a separate graybox corridor.
- The background was doing atmosphere only, while the overlay was introducing a second architectural statement.
- The result was technically consistent but visually illogical.

## Presentation rules used in this pass

- Enemy movement still follows the confirmed waypoint routes.
- The route guide is now drawn as a faint ground-level cue with narrow lines and embedded ritual markers.
- Spawn entries remain readable, but they no longer dominate the left edge as solid blocks.
- The anchor remains authoritative and unchanged.

## Files

- `scripts/main.gd`
- `ir/gameplay-ir.json`
- `ir/scene-ir.json`

## Validation

- Main scene headless startup passed on 2026-07-30.
- Smoke test passed on 2026-07-30 with `SMOKE_PASS: preparation deployment atomicity verified.`
