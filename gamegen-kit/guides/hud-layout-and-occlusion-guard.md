# HUD Layout And Occlusion Guard

## When to use this

Use this guide when a project is still in graybox or mixed runtime-drawn HUD mode, but already needs reliable gameplay readability.

This is the common middle stage where:

- gameplay is evolving quickly,
- final art and final Control layout are not done,
- runtime drawing is still acceptable,
- UI overlap bugs begin to damage playability.

## Core idea

Do not wait for final UI architecture before protecting playability.

Instead, define a small set of protected interaction rectangles and make overlap failures automatic.

## Minimum layout contract

A graybox HUD should define:

- header rect,
- action/button rects,
- wave/status rect,
- message/feedback rect,
- hand/deck rect,
- board-safe interaction rect.

These should live in one helper module instead of being repeated across drawing code, input routing, and screenshot review notes.

## Guard rules

At minimum, enforce:

1. message strip does not cover board-safe interaction space,
2. message strip does not cover the hand row,
3. wave/status panel does not cover the hand row,
4. top HUD band stays outside the board-safe interaction region,
5. input hit rectangles stay synced with the rendered button rectangles.

## Why screenshots are not enough

A screenshot can help spot issues, but it is not a rule system.

AI-assisted game development often fails here because the model can "see" a screenshot but still not convert that observation into a stable constraint. The fix is to translate visual feedback into explicit layout rectangles and a deterministic probe.

## Recommended implementation pattern

1. Create a small HUD layout helper with canonical window-coordinate rectangles.
2. Read those rectangles from the runtime HUD renderer.
3. If input uses rect-based hit testing, keep those rects synchronized with the same source.
4. Add a deterministic layout probe that fails on overlap.
5. Record the rule in the project design spec so the next change does not silently undo it.

## What this is not

This is not a replacement for:

- final Control/container architecture,
- real responsive UI layout,
- editor-authored polished menus,
- broader UX review.

It is a lightweight guardrail for the stage where the team must keep shipping gameplay changes without letting HUD clutter break the slice.
