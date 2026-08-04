# Project Asset Metadata Seed Notes

This file explains the first seeded asset metadata set for the current project.

## Scope

The seed covers three families first:

- battlefield units,
- battlefield enemies,
- HUD icons.

That is enough to support the next useful production loop:

- keep gameplay logic moving,
- prepare atlas generation in a structured way,
- and avoid future ambiguity during slicing and fillback.

## Seed file

Machine-readable seed:

- `resources/assets/project-asset-metadata.seed.json`

## Current assumptions

- Battlefield towers use one shared runtime scene family and differ mainly by sprite identity.
- Battlefield enemies use one shared runtime scene family, except the madness unit which already has its own intended scene target.
- HUD icons should be grouped into one small atlas family rather than mixed into unit or enemy sheets.
- Deployed units align to slot calibration points.
- Enemies align to route-entry and anchor calibration references rather than baked background art.

## Why this seed matters

This is the point where “future art” stops being vague and becomes attachable.

Each record now has:

- a stable semantic asset id,
- a target gameplay subject,
- a runtime consumer,
- an atlas family target,
- a deterministic slice key,
- and a placeholder replacement path.

## What this seed is not

It is not final art.

It is not a slicing result.

It is not proof that runtime code already consumes these files.

It is the project’s first structured bridge between gameplay semantics and future art production.

## Recommended next use

Use this seed for the next three tasks:

1. define the calibration label source of truth in scene or docs,
2. generate the first battlefield-unit atlas brief,
3. generate the first HUD icon atlas brief.
