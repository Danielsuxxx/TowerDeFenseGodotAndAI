# Canonical JSON IR Templates

This directory contains the canonical JSON templates used to seed a GameGen project.

- `plan-index.json` keeps `PLAN-*` mappings and source references.
- `gameplay-ir.json` records confirmed gameplay objects and invariants.
- `scene-ir.json` is the Godot projection of gameplay IR.
- `asset-ir.json` and `style-rules.json` govern visual assets, not gameplay geometry.
- `test-ir.json` defines normal, edge, and restart validation.
- `traceability.json` links evidence back to plans, files, and tests.
- `change-contract.json` records executable change boundaries and required probes.
- `project-state.json` records the live project state and the five-dimension progress snapshot.

After copying templates into a real project, replace all sample values and validate them with:

```powershell
node tools/validate-ir.mjs --kit-root . --ir-dir <project-ir-dir>
```
