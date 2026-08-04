# HUD Occlusion Baseline

## Goal

This baseline protects the player's core interaction space while the project is still using lightweight graybox HUD drawing.

It exists because runtime screenshots alone are not enough. A layout can look "roughly fine" and still hide a click target, deployment row, or mid-combat readout.

## Protected regions

The current battlefield has three protected regions:

- header/action band,
- board-safe interaction region,
- hand interaction region.

The board-safe interaction region is not the same as the full board rectangle.

It starts below the top HUD band and below the wave/message strip, so the protected area represents the part of the board where tactical reading and targeting must remain visually clear.

## Current baseline

- Header: `HudLayout.HEADER_RECT`
- Action buttons: `HudLayout.action_rect(...)`
- Wave panel: `HudLayout.WAVE_PANEL_RECT`
- Message strip: `HudLayout.MESSAGE_RECT`
- Hand: `HudLayout.HAND_RECT`
- Board-safe interaction region: `HudLayout.board_safe_rect()`

These values are window-coordinate based and are treated as runtime-authoritative for the current graybox HUD.

## Rules

1. The message strip must not overlap the board-safe interaction region.
2. The message strip must not overlap the hand region.
3. The wave panel must not overlap the hand region.
4. The header/action band must stay above the board-safe interaction region.
5. If action hit areas are used for input routing, they must remain coordinate-synced with the rendered button rectangles.

## Why this matters

This rule is intentionally small.

It does not solve final UI architecture, but it blocks a common failure mode in AI-assisted game development:

- layout drawn in one place,
- input routed from another place,
- screenshots reviewed without explicit overlap criteria,
- clutter reintroduced during unrelated gameplay changes.

## Validation

Use `res://tests/ui_layout_probe.gd` as the deterministic gate for this baseline.

If the probe fails, the fix should happen in layout coordinates first, not by moving gameplay geometry to make the overlap disappear.
