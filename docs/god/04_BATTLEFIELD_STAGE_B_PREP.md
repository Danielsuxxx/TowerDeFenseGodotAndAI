# 04 Battlefield Stage-B Preparation

## 1. Purpose

This pass does not yet replace the current movement implementation.

Its purpose is to prepare the battlefield so the project no longer thinks in terms of:

- “top lane”
- “bottom lane”

and instead thinks in terms of:

- intrusion breaches
- ritual seals
- anchor gate
- central weave

That shift matters because the target fantasy is ritual-anchor defense, not classic road defense.

## 2. What changed in this pass

The battlefield authority layer now exposes four semantic groups:

1. deployment slots
2. ingress breaches
3. ritual nodes
4. anchor defense space

The current enemy routes are still fixed waypoint paths, but they now belong to named intrusion paths instead of anonymous lane lines.

## 3. Current semantic battlefield model

### 3.1 Ingress points

- `NORTH_BREACH`
- `SOUTH_BREACH`

These are no longer treated as generic spawn edges. They are the first readable intrusion sources.

### 3.2 Ritual nodes

- `RITUAL-NORTH-SEAL`
- `RITUAL-CENTER-WEAVE`
- `RITUAL-SOUTH-SEAL`

These nodes are the first visual and structural bridge from route defense to ritual defense.

They do not yet change pathfinding or combat rules directly, but they now exist as authoritative battlefield concepts that later systems can target.

### 3.3 Anchor gate

The final approach area before the anchor is now semantically distinguished from the rest of the route.

That means later mechanics can attach special behaviors to:

- breach pressure
- mid-field ritual contention
- anchor-gate collapse

without re-inventing the battlefield vocabulary.

## 4. Why this is the correct first cut

Jumping directly from fixed lines to full dynamic pathfinding would add too much instability at once.

This stage keeps:

- current probes
- current runtime settlement
- current combat reliability

while upgrading the battlefield’s design language.

So the project can now evolve in this order:

1. semantic battlefield
2. mechanics that reference ritual nodes and breaches
3. constrained branching approach logic
4. only then heavier dynamic path recalculation if truly needed

## 5. Immediate future hooks

The next battlefield mechanics should prefer these hooks:

- pathway effects that strengthen or corrupt ritual nodes
- enemy pressure differences by breach
- anchor-gate emergency skills
- central-weave effects that alter focus, suppression, or corruption pressure

Do not immediately add freeform maze-blocking or unrestricted rerouting. The game is not trying to become a generic maze TD.
