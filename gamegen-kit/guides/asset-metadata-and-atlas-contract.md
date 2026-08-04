# Asset Metadata and Atlas Contract

## Purpose

This guide defines the minimum contract between gameplay implementation, scene calibration, asset generation, atlas slicing, and runtime fillback.

Use it when the team chooses the logic-first workflow:

- implement the playable loop with placeholders or direct-draw graybox visuals,
- keep gameplay authority in IR and scene calibration data,
- generate final 2D art later,
- and still avoid losing the semantic link between art, code, and scene placement.

## Why this contract exists

Without a contract, AI-assisted production tends to fail in one of four ways:

- art is generated before the runtime target is stable,
- a beautiful sheet is produced but nobody knows which slice binds to which gameplay object,
- scene coordinates and art coordinates drift apart,
- or a later model cannot tell whether a given image belongs to a unit, a slot, a route overlay, a panel, or a debug marker.

This contract prevents that by making the asset system explicit before the asset files are final.

## Core rule

Every runtime visual must be traceable through four layers:

```text
semantic asset id
-> intended gameplay or UI meaning
-> binding target in scene/code/calibration
-> concrete runtime file or atlas slice
```

If any of those layers is missing, the asset is not ready to be treated as production-safe.

## Recommended production order

1. Confirm gameplay authority in IR.
2. Confirm scene calibration points in window or scene coordinates.
3. Bind placeholders or graybox visuals to semantic asset ids.
4. Generate atlas-ready art against declared asset ids, not against vague screenshots.
5. Slice and name outputs deterministically.
6. Fill back accepted slices into runtime bindings.
7. Re-run affected gameplay and presentation validation.

## Minimum semantic units

At minimum, each declared asset must answer:

- What is this visual for?
- Which gameplay or UI subject does it represent?
- Which scene binding consumes it?
- Which style revision does it belong to?
- Is it a standalone file or part of an atlas?
- If part of an atlas, which slice or cell is authoritative?

## Coordinate discipline

Asset metadata does not replace scene calibration. It references it.

Use scene or window coordinates for:

- route entry,
- route turn points,
- anchor point,
- build slots,
- interaction hotspots,
- HUD anchors.

Use asset metadata for:

- which visual belongs to which calibrated target,
- what file layout it expects,
- how it should be sliced,
- and how the runtime should consume the result.

Never let a painted background become the authoritative source of route or slot geometry.

## Minimum metadata schema expectations

The minimum schema should support:

- project and style revision identity,
- per-asset semantic id,
- asset family and presentation mode,
- target gameplay object or UI role,
- binding target references,
- placeholder and fillback status,
- atlas membership,
- slice coordinates or frame naming rules,
- provenance and approval status.

The schema may stay small, but these meanings must exist somewhere explicit.

## Required fields for each asset record

- `asset_id`: stable semantic identifier.
- `family`: one of scene visual, unit, enemy, ui, fx, icon, font, placeholder, or another approved family.
- `presentation_mode`: such as `card_portrait`, `battlefield_unit`, `battlefield_enemy`, `hud`, `scene_overlay`, `debug_calibration`.
- `subject_ref`: gameplay object id, UI role id, or scene semantic role.
- `binding_targets`: one or more explicit consumers in IR, scene bindings, node paths, or code-owned render roles.
- `style_revision`: approved style baseline revision.
- `source_kind`: standalone file, atlas, procedural placeholder, or font.
- `status`: planned, placeholder, generated, needs_review, accepted, blocked.

Optional but strongly recommended:

- `calibration_refs`
- `expected_runtime_path`
- `atlas_ref`
- `slice_key`
- `frame_grid`
- `license_status`
- `replaces_placeholder`

## Atlas contract

When generating atlases or regularized art sheets:

- use a deterministic grid,
- keep one atlas family per semantic purpose,
- keep transparent padding rules explicit,
- never mix card portraits and battlefield sprites in the same runtime atlas,
- and do not require manual visual guessing to determine slice identity.

Each atlas should declare:

- atlas id,
- target usage family,
- export resolution,
- cell width and height,
- column and row count,
- padding and margin,
- naming order,
- background transparency rule,
- and slice manifest.

## Slice manifest rule

Every sliced runtime element must be identifiable without reopening the source prompt history.

Valid identifiers include:

- grid address such as `r01_c03`,
- semantic frame name such as `idle_down_0`,
- or deterministic compound key such as `TOWER-SAILOR-S9_idle_down_0`.

Avoid ambiguous labels like:

- `final_1`,
- `new_export`,
- `blue_unit_fixed`,
- `sheet_v3_reallyfinal`.

## Fillback discipline

When an atlas slice is approved:

1. Keep the semantic asset id unchanged.
2. Update the asset metadata record with atlas and slice information.
3. Update the project IR binding to the accepted runtime path.
4. Preserve the placeholder relationship for rollback and traceability.
5. Re-run affected tests.

## Minimal acceptance gate

Do not mark an atlas-backed asset accepted until:

- the slice identity is deterministic,
- the consuming binding target is known,
- transparency and dimensions are verified,
- style revision matches the active baseline,
- and runtime replacement does not silently move gameplay geometry.

## Anti-patterns

- Using screenshots as the only source of asset placement truth.
- Generating large collage sheets with no slicing order.
- Naming files by appearance instead of semantic role.
- Letting code reference a direct file path when the asset still has no stable semantic id.
- Baking route, slot, or anchor authority into background art.
- Mixing multiple style revisions inside one atlas family without explicit review debt.

## Output expectation

For a project using this contract, the repo should eventually contain:

- a project-facing minimal asset metadata schema,
- a project-facing atlas generation and slicing spec,
- asset IR entries aligned with those rules,
- and scene or window-coordinate calibration references for bindings that depend on spatial placement.
