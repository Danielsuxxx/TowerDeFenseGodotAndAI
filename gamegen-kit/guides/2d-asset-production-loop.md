# 2D Asset Production Loop

## Purpose

This guide captures the practical 2D asset workflow used in project work after the kit was already capable of:

- separating `scene_visual` from `gameplay_geometry`,
- requesting missing assets through `asset-ir.json`,
- binding placeholders first,
- and re-validating after asset fillback.

It is intended as an execution guide for sprite, UI, FX, and scene-visual production during active Godot development.

## Core rule

Art production is not one event. It is a controlled loop:

```text
approved scope
-> asset request
-> placeholder-backed implementation
-> sample or candidate generation
-> review and selection
-> runtime-ready derivative preparation
-> IR fillback
-> scene binding replacement
-> affected test rerun
```

If any step is skipped, the result may look complete while still being unreliable to ship or unsafe to build on.

## Asset stages

Use these stages consistently:

- `planned`: the asset is required but not yet briefed or generated.
- `brief_ready`: the asset request is concrete enough to hand to the host generation environment.
- `generated`: files exist, but they are not yet accepted for runtime use.
- `needs_review`: files exist but fail consistency, style, runtime, or licensing confidence checks.
- `accepted`: the asset is approved for the intended runtime binding.
- `placeholder`: the fallback asset intentionally used while the real asset is absent.
- `blocked`: the asset cannot proceed because a dependency, approval, or right is missing.

## Production modes

There are two valid production modes. They should not be conflated.

### Mode A: style-validation samples

Use this before mass production when the visual language is not yet locked.

Characteristics:

- generate a small batch only,
- use one shared style revision,
- compare candidates side by side,
- approve mood, readability, and subject treatment first,
- do not pretend these are runtime-ready sprite sheets.

Typical outputs:

- map background sample,
- one friendly unit sample,
- one enemy sample,
- one UI direction sample.

### Mode B: runtime asset fillback

Use this only after the style direction is already approved for the relevant asset family.

Characteristics:

- target exact runtime dimensions, transparency, and states,
- keep the asset tied to a declared `expected_path`,
- replace an explicit placeholder binding,
- rerun affected tests after binding.

Typical outputs:

- transparent sprite sheet,
- runtime background derivative,
- UI icon atlas,
- projectile or hit FX frames.

## Required checks by asset family

### Scene visual

- Must not encode gameplay geometry.
- Must preserve readable space for code-defined overlays.
- Can be opaque.
- If cropped or resized for runtime, record the derivative as a separate accepted asset.

### Sprite or sprite sheet

- Transparent background must be verified, not assumed.
- State list must match intended runtime use.
- Runtime dimensions and sheet layout must be explicit.
- A sample image is not automatically a production sprite sheet.

### UI

- Must be checked against actual in-game readability, not just standalone appearance.
- Font, icon, and frame style must remain consistent within the same style revision.

### FX

- Must not block combat logic if missing.
- Must be replaceable by a placeholder or minimal fallback during implementation.

## Review gates

Before marking `accepted`, check all of the following:

- style direction matches the approved revision,
- dimensions match the declared target,
- transparency requirements are actually met,
- intended runtime binding is identified,
- provenance and license status are recorded,
- placeholder replacement path is clear,
- affected tests are known and ready to rerun.

## Runtime fillback discipline

When a generated asset becomes runtime-ready:

1. Update `asset-ir.json` status and metadata.
2. Keep the original placeholder entry for rollback and traceability.
3. Replace the placeholder binding in `scene-ir.asset_bindings`.
4. Replace runtime references in `.gd` or `.tscn`.
5. Rerun the affected normal, edge, and restart checks.
6. Record evidence in logs or docs.

## Common failure patterns

- Treating an approved sample as if it were already a runtime-ready asset.
- Rebinding art without rerunning tests.
- Letting a background revision silently invalidate overlays or UI contrast.
- Accepting a generated sprite without verifying transparency.
- Producing final-looking art before the playable loop is stable enough to justify polish.
- Mixing multiple style revisions inside one runtime slice without marking review debt.

## Priority rule

If the playable loop is not yet stable, prefer:

- placeholders,
- lightweight calibration,
- and minimal runtime-safe derivatives

over full polish work.

Formal aesthetic unification should follow a stable playable loop, not precede it.
