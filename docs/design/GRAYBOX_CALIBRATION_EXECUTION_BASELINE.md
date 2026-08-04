# Graybox Calibration Execution Baseline

This project will not enter heavy art replacement until the playable slice is stable enough to deserve it.

The current execution baseline is:

1. graybox-first gameplay
2. window-coordinate calibration
3. asset metadata binding
4. formal art fillback later

## 1. What stays authoritative

Three layers must stay separate:

- gameplay authority: legality, combat, economy, progression
- calibration authority: slot, route, anchor, and HUD placement
- asset authority: which visual is supposed to bind to which semantic object

They must stay linked, but they must not collapse into each other.

## 2. Practical rule for this project

Before formal art production:

- units may remain silhouette blocks or placeholder sprites
- enemies may remain placeholder sprites
- route overlays may remain minimal and low-noise
- HUD may remain graybox if it stays readable

But every gameplay-facing placement must already have:

- a stable coordinate
- a calibration id
- a semantic ref
- and, when relevant, an asset metadata reference

## 3. Current project source of truth

Placement authority currently lives in:

- `res://scripts/config/battlefield_layout.gd`
- `res://resources/calibration/scene-calibration.v1.json`

Asset-binding intent currently lives in:

- `res://resources/assets/project-asset-metadata.seed.json`

## 4. What is allowed right now

Allowed in the current phase:

- continue improving combat feel
- continue improving sequence identity
- continue adjusting deployment/route/anchor logic
- continue using placeholder or direct-draw visuals

Not allowed in the current phase:

- promoting background paint-over into geometry authority
- editing route visuals without keeping runtime routes synchronized
- adding new asset bindings without semantic ids or calibration refs
- inflating art progress with debug overlays or placeholders

## 5. When formal art should start

Formal battlefield art replacement should begin only when:

- the minimum slice is stably playable
- sequence roles are readable in play
- promote / madness / suppress tension is felt by the player
- route, slot, anchor, and HUD calibration no longer drift between edits

At that point, art production can replace placeholders in batches instead of chasing moving targets.
