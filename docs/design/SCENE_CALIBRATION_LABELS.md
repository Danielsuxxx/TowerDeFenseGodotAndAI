# Scene Calibration Labels

This document defines the current source of truth for scene and HUD calibration labels.

## Purpose

We now have three distinct layers that must stay connected:

- gameplay authority,
- calibration authority,
- asset authority.

Gameplay decides what is legal.

Calibration decides where things are.

Asset metadata decides which visual is supposed to bind there.

This file documents the calibration layer.

## Machine-readable source

The canonical calibration file is:

- `resources/calibration/scene-calibration.v1.json`

## Coordinate system

- logical canvas: `1280 x 720`
- origin: top-left
- units: pixels

These labels are intended to match the current battlefield implementation and editor preview layer.

## World labels

### Build slots

- `CAL-SLOT-01` to `CAL-SLOT-10`

These are the deployment-center anchors for battlefield units.

### Routes

Top lane:

- `CAL-ROUTE-A-ENTRY`
- `CAL-ROUTE-A-TURN-01` to `CAL-ROUTE-A-TURN-08`

Bottom lane:

- `CAL-ROUTE-B-ENTRY`
- `CAL-ROUTE-B-TURN-01` to `CAL-ROUTE-B-TURN-08`

These route labels are the placement anchors for:

- runtime enemy movement,
- debug route overlays,
- future enemy visual validation,
- and scene-asset alignment checks.

### Anchor

- `CAL-ANCHOR-MAIN`

This is the battlefield end-point authority.

## HUD labels

- `CAL-HUD-TOP-BAR`
- `CAL-HUD-RESOURCE-ROW`
- `CAL-HUD-FEEDBACK-ROW`
- `CAL-HUD-HAND-ROW`

These are not yet final `Control` layout containers, but they provide stable semantic HUD regions for:

- icon planning,
- graybox-to-final UI migration,
- and future Godot anchor/container conversion.

## Current project use

These labels are already aligned with:

- seeded project asset metadata,
- current gameplay map geometry,
- and the logic-first production method.

That means future atlas generation can target semantic ids and calibration ids together, instead of depending on screenshots.
