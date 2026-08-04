# Atlas Generation and Slicing Spec

This spec defines how this project should generate atlas-ready art and slice it back into runtime assets without losing semantic identity.

## Goal

We want one reliable pipeline:

```text
semantic asset planning
-> regularized atlas generation
-> deterministic slicing
-> runtime fillback
```

not:

```text
generate a pretty collage
-> guess which piece is which
-> manually drag files around
```

## Scope

This spec applies to:

- battlefield unit sheets,
- enemy sheets,
- icon sheets,
- UI ornament atlases,
- small FX sheets,
- and other repeatable runtime-ready 2D asset families.

It does not apply to:

- full-scene backgrounds,
- one-off card illustration finals,
- large splash art,
- or fonts.

## Core rule

One atlas should serve one semantic family.

Good:

- one unit atlas family,
- one enemy atlas family,
- one HUD icon atlas family.

Bad:

- mixing card portraits, deployed sprites, UI buttons, and route decals inside one sheet.

## Layout rules

Atlas generation should use a regular structure:

- fixed cell width and height,
- explicit row and column count,
- explicit margin and padding,
- transparent background where needed,
- deterministic reading order.

Preferred order:

- left to right, top to bottom

unless a runtime frame order requires another declared order.

## Naming rules

Each atlas should have:

- an `atlas_id`
- a `family`
- a `style_revision`
- a `cell_spec`
- a `slice_manifest`

Each exported slice should have a semantic key, not a visual guess label.

Preferred examples:

- `TOWER-SAILOR-S9_idle_down_0`
- `ENEMY-FOG-ZOMBIE_walk_left_1`
- `HUD-SPIRIT-ICON_default`
- `UI-FRAME-CARD-RARE_corner_tl`

Avoid:

- `sheet_final_2`
- `good_one`
- `crop_07`

## Generation rules

When preparing an atlas brief:

1. Start from approved asset ids.
2. Group only assets that share runtime family and style revision.
3. Declare target cell size before generation.
4. Keep subjects arranged in a predictable grid.
5. Reserve empty cells explicitly rather than shifting layout ad hoc.
6. Do not bake labels into the art unless the slice is meant to contain text.

## Cutting rules

Slicing should be reproducible from metadata alone.

Minimum slicing inputs:

- source atlas path,
- cell width,
- cell height,
- margin,
- padding,
- rows,
- columns,
- slice manifest.

Each slice manifest row should map:

- semantic `slice_key`
- grid position
- optional frame/state tag
- output path

## Battlefield-unit recommendation

For battlefield units and enemies, prefer:

- one subject per row or one subject per declared block,
- frame/state naming aligned with runtime state names,
- transparent background,
- enough negative space to avoid cut-off silhouettes,
- and a consistent baseline height so units read cleanly on the map.

## UI atlas recommendation

For UI ornament or icon sheets, prefer:

- symmetric packing,
- clean padding to avoid bleeding,
- consistent visual weight across icons,
- and versioned style revision ids tied to the active art baseline.

## Calibration alignment rule

Atlas metadata should not decide world placement by itself.

World placement remains owned by:

- scene calibration points,
- IR-defined route and slot data,
- node transforms,
- and runtime layout rules.

The atlas spec only defines how art is packaged and identified so that it can be attached to those authoritative placements.

## Fillback rule

After slicing:

1. Update the asset metadata record.
2. Keep `asset_id` stable.
3. Record `atlas_ref` and `slice_key`.
4. Update runtime binding path.
5. Re-run affected gameplay and presentation checks.

## Current project recommendation

For this project, start with:

- a battlefield-unit atlas family,
- an enemy atlas family,
- a small HUD/icon atlas family,
- and keep card portraits outside the runtime atlas path.

That separation keeps the card-facing 2D illustration style and the battlefield-readable simplified render in one identity system without forcing them into the same file structure.
