# Project Flatten Snapshot

The flatten snapshot is a lightweight, project-local engineering overview for LLM work.

Its job is not to replace IR or source files. Its job is to give the model a compact, current, machine-readable and human-readable map of:

- current project status
- progress dimensions
- actual scene tree shape
- runtime containers
- active change contract
- verification entrypoints
- module budget signals
- obvious drift between scene IR and the real scene file

## Why it exists

Game projects fail when the model sees only one file at a time and loses the shape of the project.

The flatten snapshot reduces that failure mode by creating a repeatable overview before or alongside implementation work.

## What it is not

- It is not a replacement for `scene-ir.json`.
- It is not a replacement for `project-state.json`.
- It is not an approval artifact by itself.
- It does not authorize implementation.

## Recommended usage

1. Refresh the snapshot after meaningful scene, architecture, or contract changes.
2. Read the snapshot before editing runtime scene coordination files.
3. Use it to orient the model quickly when the project has become structurally complex.

## Default output

- Project-local output path: `docs/state/flatten-snapshot.md`
- Generator: `gamegen-kit/tools/render-flatten-snapshot.mjs`

## When it is most valuable

- when the main scene owns multiple runtime containers
- when a task touches both scene structure and runtime scripts
- when tests still depend on legacy fields or compatibility bridges
- when the project is under active refactor
- when a new model or a resumed task needs rapid re-orientation
