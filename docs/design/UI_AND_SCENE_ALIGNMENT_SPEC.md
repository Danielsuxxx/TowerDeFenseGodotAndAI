# UI And Scene Alignment Spec

## Goal

This document defines how AI-generated visual output must be converted before it becomes a Godot runtime scene, editor-visible layout, or gameplay-bound battlefield element.

It exists to prevent two recurring failures:

- visual assets that look correct in a static image but break when moved into Godot,
- scene visuals that accidentally redefine gameplay geometry such as paths, slots, anchors, or hit areas.

## Core split

The project uses two separate alignment pipelines.

### 1. UI layout pipeline

Use this for:

- buttons,
- labels,
- card panels,
- HUD bars,
- modal panels,
- menus,
- overlay feedback.

UI must be converted into Godot `Control`-side concepts:

- container hierarchy,
- anchors,
- offsets,
- size flags,
- minimum sizes,
- text overflow rules,
- multi-language expansion margin,
- hit area padding,
- theme/style tokens.

AI image output is not enough by itself. A UI artifact is only considered engine-ready when its layout intent has been expressed in Godot terms.

### 2. Battlefield alignment pipeline

Use this for:

- map background,
- enemy routes,
- deploy slots,
- anchor positions,
- spawn points,
- calibration points,
- debug overlays.

Battlefield geometry must remain authoritative in world coordinates.

Scene visuals may decorate or support those coordinates, but they must never redefine:

- route shape,
- deploy legality,
- collision,
- anchor trigger position,
- navigation semantics.

## Why Godot looked empty

If a visual change is implemented through runtime drawing in `_draw()` or through runtime `add_child()` calls, Godot's editor scene tree may still look almost empty.

That means:

- the runtime can show the content,
- but the editor cannot inspect it as scene-authored content.

For development clarity, this project now distinguishes:

- runtime-authoritative logic,
- editor-visible preview and calibration.

## Required representation levels

Every meaningful visual integration should be classified into one of these levels.

| Level | Meaning | Expected Godot visibility |
|---|---|---|
| L0 Reference | brief, image sample, moodboard | file only, not scene-visible |
| L1 Runtime Only | script-drawn or dynamically spawned | visible only when running |
| L2 Editor Preview | tool-layer preview for alignment | visible in editor without play |
| L3 Scene Authored | real scene nodes and layout objects | visible, selectable, inspectable in editor |
| L4 Shippable Binding | approved runtime/editor setup with traceable asset source | fully integrated |

The previous battlefield implementation largely lived at `L1 Runtime Only`.

The new preview layer upgrades battlefield readability to `L2 Editor Preview`.

## Conversion rules

### For AI-generated UI

1. Do not bind raw absolute pixels directly to final Godot UI.
2. First normalize to a reference resolution.
3. Infer container relationships before individual widget placement.
4. Convert placement into anchors, offsets, and size policies.
5. Add text growth allowance for Chinese and future localization.
6. Validate at multiple aspect ratios before approval.

### For AI-generated battlefield visuals

1. Keep routes, slots, and anchors in canonical world-coordinate data.
2. Bind the background only as scene visual support.
3. Add an editor-visible preview layer when runtime drawing would otherwise hide structure.
4. Use the same coordinates for:
   - enemy movement,
   - route drawing,
   - calibration preview,
   - anchor preview,
   - slot preview.
5. Never eyeball-adjust route points only from screenshots.

## Godot-specific rules

### UI

- Prefer `Control` + container layout for final UI.
- Use anchors and size flags instead of hard-coded full-screen pixel placement where possible.
- Temporary `_draw()` HUD graybox is acceptable for early slices, but must not be confused with final UI integration.

### Battlefield

- Prefer `Node2D` world coordinates for gameplay geometry.
- Use `@tool` preview nodes when runtime-only drawing would hide the actual alignment state from the editor.
- Preview layers may be decorative and non-authoritative, but they must read the same geometry source.

## Validation checklist

A layout/alignment task is not complete until it answers all of the following:

- Can I see the intended result in the Godot editor without pressing play?
- Can I see the same geometry at runtime?
- Are the route, slot, and anchor coordinates shared between preview and gameplay?
- Does the visual layer avoid redefining gameplay legality?
- Is the integration traceable in IR and validation notes?

## Current project decision

For this project:

- gameplay authority remains in runtime scripts and canonical IR,
- battlefield preview is now added as an editor-visible tool overlay,
- final UI conversion into real `Control` layout is still a later step,
- future AI-generated assets must pass through this alignment split instead of being treated as direct scene truth.

## Current graybox HUD rule

While the project is still using runtime-drawn HUD graybox, HUD readability is protected by a window-coordinate baseline rather than by final UI containers.

See:

- `docs/design/HUD_OCCLUSION_BASELINE.md`
- `res://tests/ui_layout_probe.gd`

This means screenshot review is no longer the only guard. If a HUD panel drifts back into the protected board-safe or hand interaction regions, the deterministic probe should fail before the change is treated as complete.
