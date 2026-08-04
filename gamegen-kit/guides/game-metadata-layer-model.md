# Game Metadata Layer Model

## Purpose

This guide defines a reusable metadata model for AI-assisted game development.

Its purpose is not to replace gameplay code, scene files, or art files.
Its purpose is to create a stable semantic bridge between them so later edits, later models, and later art replacement do not fall back to screenshot guesswork.

Use this guide when a project is:

- logic-first,
- graybox-first,
- art-later,
- or developed by multiple humans / models across many turns.

## Why this matters

Games are ultimately graphical interfaces, but AI understanding of graphical state is unstable across:

- screenshots,
- cropped views,
- editor zoom levels,
- changed backgrounds,
- replaced assets,
- and long multi-turn development histories.

Without metadata, an AI agent often knows that something "looks important" but cannot reliably tell:

- what it is,
- where it is,
- what gameplay role it has,
- whether it is authoritative or decorative,
- or what future asset is supposed to replace it.

Metadata is therefore not a nice-to-have note layer.
It is the semantic compensation layer for AI-assisted game production.

## Core principle

Every gameplay-facing visual element should be reconstructable through four questions:

1. What is this?
2. Where is it?
3. What does it do in the game?
4. What asset, scene node, or runtime binding is supposed to represent it?

If a project cannot answer those questions for an important visual element, that element is not yet production-safe for AI collaboration.

## The five metadata layers

### 1. Identity layer

This answers:

- what object this is,
- what stable id it owns,
- and what category it belongs to.

Examples:

- gameplay object id
- scene semantic role id
- asset id
- binding id

Typical fields:

- `asset_id`
- `subject_ref`
- `binding_id`
- `family`
- `presentation_mode`

This layer prevents:

- duplicate naming drift,
- “same thing, different name” confusion,
- and image-file-driven identity.

### 2. Spatial layer

This answers:

- where the thing is,
- which coordinate space owns it,
- and which placement references are authoritative.

Examples:

- route entry points
- route turns
- build slots
- anchor point
- HUD label regions

Typical fields:

- `calibration_refs`
- coordinate-space declaration
- calibration ids
- semantic slot ids

Canonical project examples:

- `resources/calibration/scene-calibration.v1.json`
- `docs/design/SCENE_CALIBRATION_LABELS.md`

This layer prevents:

- screenshot-based layout guessing,
- path/background drift,
- and art accidentally becoming geometry authority.

### 3. Gameplay-semantic layer

This answers:

- what gameplay role the object serves,
- what the player should understand from it,
- and how it differs from nearby objects.

Examples:

- frontline defender
- backline support
- anchor-side control
- flank finisher
- suppressible madness threat

Typical homes:

- gameplay IR
- scene IR semantic roles
- unit definitions
- role text
- enemy pressure labels

This layer prevents:

- visuals that look meaningful but have no gameplay meaning,
- generic tower-defense substitutions that ignore the project fantasy,
- and models filling gaps with default genre assumptions.

### 4. Binding layer

This answers:

- which runtime consumer uses the element,
- where it is bound,
- and whether the binding is placeholder or accepted.

Examples:

- a unit scene consuming a battlefield sprite
- a HUD renderer consuming an icon
- a debug overlay consuming calibration markers

Typical fields:

- `binding_targets`
- `consumer`
- `node_path`
- `usage`
- scene-ir asset bindings

This layer prevents:

- generated assets with no runtime destination,
- runtime references to undeclared images,
- and broken fillback when placeholder art is replaced later.

### 5. Production-status layer

This answers:

- whether the thing is planned, placeholder, generated, accepted, blocked, or needs review,
- which style revision it belongs to,
- and whether it is safe to ship or still temporary.

Typical fields:

- `status`
- `style_revision`
- `source_kind`
- `expected_runtime_path`
- `atlas_ref`
- `slice_key`
- `license_status`
- `replaces_placeholder`

This layer prevents:

- treating placeholders like final art,
- mixing style revisions silently,
- and losing rollback / provenance information.

## Recommended layer-to-file mapping

For a Godot project, the layers usually map like this:

| Layer | Main home |
| --- | --- |
| Identity | asset metadata, IR ids, node role ids |
| Spatial | scene calibration JSON, layout authority files |
| Gameplay-semantic | gameplay IR, scene IR role descriptions, unit/enemy definitions |
| Binding | scene-ir bindings, asset metadata binding targets, runtime consumers |
| Production-status | asset metadata, asset IR, logs, approval notes |

## What should become executable

Metadata is most useful when it enters execution, not when it stays as passive prose.

Prefer turning these into gates or probes:

- spatial drift between layout authority and calibration authority
- unknown calibration refs inside asset metadata
- asset bindings pointing at undeclared semantic assets
- accepted assets missing deterministic atlas or runtime identity
- style revision drift across one asset family

## What should remain lightweight

Do not over-model every decorative pixel.

The model should be strongest for:

- gameplay geometry,
- deployable units,
- enemies,
- anchor or base objects,
- interactive HUD,
- runtime FX that communicate state,
- and assets scheduled for later fillback.

Pure decoration can stay lighter unless it affects:

- readability,
- collision perception,
- placement confidence,
- or future asset replacement.

## Good rule of thumb

If removing the element would change player decision-making, implementation correctness, or later asset replacement confidence, it deserves metadata.

If removing it would only change flavor while leaving all three intact, lighter metadata is usually enough.

## Minimum adoption path

Projects do not need to implement every layer perfectly on day one.

Recommended adoption order:

1. identity
2. spatial
3. binding
4. production-status
5. deeper gameplay-semantic detail

That order works well because it first stabilizes “what / where / who consumes it,” then deepens design meaning.

## Relationship to current project practice

In this project, the layer model already maps cleanly onto:

- scene calibration
- graybox placement
- asset metadata schema
- placeholder-to-fillback workflow
- quality gates

So the next step is not inventing a new system.
It is using this model as the common language for future projects in the dev kit.
