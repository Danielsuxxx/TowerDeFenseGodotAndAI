# Asset Metadata Minimum Schema

This document defines the smallest asset metadata contract we should keep for this project.

It is intentionally small. Its job is not to describe every art nuance. Its job is to keep one stable semantic bridge between:

- gameplay objects,
- scene calibration targets,
- code or IR bindings,
- generated atlas files,
- and final sliced runtime assets.

## Why this exists

We are using a logic-first production order:

- gameplay loop first,
- lightweight scene calibration in Godot,
- placeholders or direct-draw graybox visuals during implementation,
- final art generation and atlas slicing later.

That approach only stays reliable if every future art output can be matched back to the exact thing it is meant to replace.

## Minimum record shape

Each asset record should answer:

- what it is,
- what it represents,
- where it binds,
- which style revision it belongs to,
- whether it is placeholder or accepted art,
- and, if it comes from an atlas, which atlas slice is authoritative.

## Required fields

| Field | Meaning |
| --- | --- |
| `asset_id` | Stable semantic asset id used across IR, docs, and runtime fillback |
| `family` | Asset family such as `scene_visual`, `unit`, `enemy`, `ui`, `fx`, `icon`, `font`, `placeholder` |
| `presentation_mode` | Visual usage mode such as `battlefield_unit`, `battlefield_enemy`, `card_portrait`, `hud`, `scene_overlay`, `debug_calibration` |
| `subject_ref` | Gameplay object id, UI role id, or scene semantic role |
| `binding_targets` | Runtime consumers that should use this asset |
| `style_revision` | Approved art baseline revision |
| `source_kind` | `standalone_file`, `atlas`, `procedural_placeholder`, or `font` |
| `status` | `planned`, `placeholder`, `generated`, `needs_review`, `accepted`, or `blocked` |

## Strongly recommended fields

| Field | Meaning |
| --- | --- |
| `calibration_refs` | Scene or window-coordinate labels this asset visually aligns with |
| `expected_runtime_path` | Planned runtime asset path |
| `atlas_ref` | Atlas id if the asset comes from a sheet |
| `slice_key` | Deterministic slice identity inside the atlas |
| `frame_grid` | Optional runtime frame grid information |
| `replaces_placeholder` | Placeholder asset id being replaced |
| `license_status` | Release confidence and redistribution note |

## Binding target format

Each binding target should be explicit enough that a later model does not need to guess.

Recommended shape:

```json
{
  "binding_id": "BIND-SAILOR-SPRITE-SHEET",
  "consumer": "res://scenes/towers/transcendent_unit.tscn",
  "node_path": "Sprite2D",
  "usage": "battlefield_unit_runtime"
}
```

## Calibration reference format

If placement matters, do not rely only on screenshots. Use calibration labels.

Recommended examples:

- `CAL-ROUTE-TOP-ENTRY`
- `CAL-ROUTE-BOT-TURN-02`
- `CAL-ANCHOR-MAIN`
- `CAL-SLOT-07`
- `CAL-HUD-HAND-ROW`

## Atlas usage rule

If `source_kind` is `atlas`, the record should also carry:

- `atlas_ref`
- `slice_key`

And it should only become `accepted` when those two point to one deterministic runtime result.

## Relationship to existing IR

This schema is the project-minimum layer under:

- `ir/asset-ir.json`
- `ir/scene-ir.json`
- scene calibration data
- and future atlas manifests

It does not replace those files. It stabilizes the vocabulary shared between them.

## File

The machine-readable minimum schema lives at:

- `resources/assets/asset-metadata.min.schema.json`
