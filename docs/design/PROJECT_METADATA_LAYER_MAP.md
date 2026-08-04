# Project Metadata Layer Map

## Purpose

This document maps the reusable game metadata layer model onto the actual files in this project.

Its job is to answer one practical question:

**If someone asks “where does this project store the meaning of a gameplay-facing visual thing?”, where should they look first?**

This is the project-specific counterpart to:

- `gamegen-kit/guides/game-metadata-layer-model.md`

## Current project scope

Project:

- `MyTowerDefense`

Current development reality:

- logic-first
- graybox-first
- calibration-backed
- formal art not yet in active replacement execution

That means the metadata layers are already useful now, even before final art production begins.

## Layer map

| Metadata layer | Primary project files | What they currently own |
| --- | --- | --- |
| Identity layer | `ir/gameplay-ir.json`, `ir/scene-ir.json`, `ir/asset-ir.json`, `resources/assets/project-asset-metadata.seed.json` | stable ids for towers, enemies, scene roles, asset ids, binding ids |
| Spatial layer | `resources/calibration/scene-calibration.v1.json`, `scripts/config/battlefield_layout.gd`, `docs/design/SCENE_CALIBRATION_LABELS.md` | slot positions, route points, anchor point, HUD calibration regions, canvas coordinate system |
| Gameplay-semantic layer | `ir/gameplay-ir.json`, `ir/scene-ir.json`, `scripts/config/pathway_roster.gd`, `scripts/services/game_session.gd`, `scripts/services/battlefield_stance_service.gd` | pathway identity, role meaning, event meaning, stance meaning, gameplay-facing consequences |
| Binding layer | `ir/scene-ir.json`, `resources/assets/project-asset-metadata.seed.json`, `scripts/main.gd`, runtime scene `.tscn` consumers | which runtime scene or renderer consumes which semantic asset |
| Production-status layer | `ir/asset-ir.json`, `resources/assets/project-asset-metadata.seed.json`, `resources/style/style-rules.json`, `logs/`, change contracts | placeholder / planned / accepted state, style revision, provenance, review debt, release risk |

## 1. Identity layer in this project

The identity layer is spread across four main places:

- `ir/gameplay-ir.json`
- `ir/scene-ir.json`
- `ir/asset-ir.json`
- `resources/assets/project-asset-metadata.seed.json`

### What to look for

Use this layer when you need to answer:

- What is the stable id for this unit or enemy?
- What is the canonical id for this asset?
- What is the scene role id for this runtime element?
- What does this runtime binding refer to?

### Current examples

Gameplay ids:

- `TOWER-SAILOR-S9`
- `TOWER-MINDREADER-S9`
- `ENEMY-FOG-ZOMBIE`
- `ENEMY-MADNESS-UNIT`

Asset ids:

- `ASSET-PLACEHOLDER-DEBUG`
- `ASSET-MAP-FOG-HARBOR-RUNTIME`
- `ASSET-UI-FONT-NOTO-SANS-CJK-SC`

Scene resource ids:

- `RES-SCENE-CALIBRATION`
- `RES-BATTLEFIELD-LAYOUT`

### Why this matters here

This layer is what stops the project from collapsing into:

- raw image paths,
- arbitrary scene node names,
- or “that blue enemy from the screenshot”.

## 2. Spatial layer in this project

The spatial layer is primarily owned by:

- `resources/calibration/scene-calibration.v1.json`
- `scripts/config/battlefield_layout.gd`
- `docs/design/SCENE_CALIBRATION_LABELS.md`

### What to look for

Use this layer when you need to answer:

- Where is the authoritative route?
- Where is SLOT-07 in the runtime canvas?
- Where is the anchor?
- Which HUD region is planned for a given runtime element?

### Current examples

Calibration ids:

- `CAL-SLOT-01` to `CAL-SLOT-10`
- `CAL-ROUTE-A-ENTRY`
- `CAL-ROUTE-B-TURN-08`
- `CAL-ANCHOR-MAIN`
- `CAL-HUD-HAND-ROW`

Layout authority:

- `BattlefieldLayout.SLOT_CENTERS`
- `BattlefieldLayout.ENEMY_ROUTES`
- `BattlefieldLayout.ANCHOR_POSITION`

### Executable protection already present

This layer is already partly executable through:

- `gamegen-kit/tools/validate-calibration-sync.mjs`
- `gamegen-kit/tools/run-quality-gates.mjs`

That means spatial drift is no longer just a visual-review problem.
It is now a gateable integrity problem.

## 3. Gameplay-semantic layer in this project

The gameplay-semantic layer is currently distributed across:

- `ir/gameplay-ir.json`
- `ir/scene-ir.json`
- `scripts/config/pathway_roster.gd`
- `scripts/services/game_session.gd`
- `scripts/services/promotion_risk_service.gd`
- `scripts/services/battlefield_stance_service.gd`
- `scripts/ui/main_ui_text.gd`

### What to look for

Use this layer when you need to answer:

- What is this pathway supposed to do?
- Why is this unit better in front, back, flank, or anchor-side?
- Why is promotion risky here?
- Why is this enemy type important?
- What should the player understand from this state?

### Current examples

Pathway meaning:

- `pathway_roster.gd`

Promotion / madness / suppression tension:

- `game_session.gd`
- `promotion_risk_service.gd`

Battlefield position meaning:

- `battlefield_stance_service.gd`

Readable player-facing role text:

- `main_ui_text.gd`

### Why this matters here

This is the layer that prevents the AI or a later teammate from replacing your project fantasy with generic tower-defense assumptions.

## 4. Binding layer in this project

The binding layer is currently represented by:

- `ir/scene-ir.json`
- `resources/assets/project-asset-metadata.seed.json`
- `scripts/main.gd`
- scene consumers such as `res://scenes/towers/transcendent_unit.tscn` and `res://scenes/enemies/enemy.tscn`

### What to look for

Use this layer when you need to answer:

- Which runtime consumer is supposed to use this asset?
- Is this still placeholder-driven?
- Which node or renderer consumes the visual?
- What is the expected runtime path after fillback?

### Current examples

In asset metadata:

- `binding_targets`
- `consumer`
- `node_path`
- `usage`

In scene IR:

- `asset_bindings`
- `runtime_instances`
- `gameplay_mappings`

In runtime code:

- `MAP_BACKGROUND` preload in `scripts/main.gd`
- runtime unit and enemy scene instantiation

### Why this matters here

This layer is what lets art arrive later without breaking semantic continuity.

## 5. Production-status layer in this project

The production-status layer is primarily stored in:

- `ir/asset-ir.json`
- `resources/assets/project-asset-metadata.seed.json`
- `resources/style/style-rules.json`
- `docs/automation/change-contracts/`
- `logs/`

### What to look for

Use this layer when you need to answer:

- Is this asset placeholder, planned, generated, accepted, or blocked?
- Which style revision is live?
- Is this asset legally safe to ship?
- Is this visual still historical debt from an older style baseline?

### Current examples

Status fields:

- `generation_status`
- `status`
- `style_revision`
- `license_status`
- `replaces_placeholder`
- `fillback_binding`

Project-state context:

- `docs/state/project-state.json`

### Why this matters here

This is what stops:

- temporary support assets from being mistaken for final direction,
- old pixel baseline assets from silently surviving,
- and unresolved licensing from disappearing into the background.

## Which files are the best “first stop” by task

| If you are trying to understand… | First file to open |
| --- | --- |
| what a unit or enemy fundamentally is | `ir/gameplay-ir.json` |
| where something belongs on the battlefield | `resources/calibration/scene-calibration.v1.json` |
| what the runtime layout currently uses | `scripts/config/battlefield_layout.gd` |
| what a pathway is supposed to feel like | `scripts/config/pathway_roster.gd` |
| why promotion risk behaves the way it does | `scripts/services/game_session.gd` and `scripts/services/promotion_risk_service.gd` |
| why standing in one slot matters more than another | `scripts/services/battlefield_stance_service.gd` |
| which runtime asset binds to which consumer | `resources/assets/project-asset-metadata.seed.json` and `ir/scene-ir.json` |
| whether an asset is final or temporary | `ir/asset-ir.json` |

## Current project strength

This project is already stronger than a typical AI-built prototype because:

- identity is explicit,
- spatial calibration exists,
- asset metadata exists,
- binding intent exists,
- and spatial drift is already partly executable.

That is exactly why the current workflow is improving rather than collapsing as the project grows.

## Best next automation candidates

If we continue strengthening the metadata system, the best next upgrades are:

1. auto-check that scene-ir asset bindings and asset metadata stay in sync
2. auto-check that important gameplay objects all have readable gameplay-semantic summaries
3. auto-check that deprecated style revisions are not accidentally rebound into active runtime consumers

These would extend the current calibration-sync discipline into the identity, binding, and production-status layers.
