# Art Sample Intake: Fog Harbor Map

## Received Asset

- Asset ID: `ASSET-MAP-FOG-HARBOR-SAMPLE`
- File: `assets/generated/style_samples/fog_harbor_map_sample.png`
- Format: PNG / RGB / opaque
- Native size: 5504 x 3072
- SHA-256: `450330A9EDB3DEE06A06F1FAACEC432B352D53F4A73CD713CD4AF7FBC65CD284`
- Status: `accepted` as the approved visual-direction source; source-license confirmation remains required before release.

## Visual Review

- Strong match for the intended low-saturation, rainy occult harbor direction.
- Pixel treatment, wet stone, brass pipes, gas lamps and cyan occult accents form a coherent style baseline.
- The central area remains open enough for code-defined paths, build slots, runtime units and the anchor.
- No visible UI, text, arrows, grid, build-slot indicators, navigation markings or objective marker.

## Integration Note

The source is wider than the project viewport at 5504 x 3072 (approximately 1.79:1 vs 16:9). After user approval, it was center-cropped to 16:9, resized with nearest-neighbor filtering, and bound through `assets/generated/runtime/fog_harbor_outer_1280x720.png`.

## Generated Unit Samples

### Sailor

- First candidate: `assets/generated/style_samples/sailor_sample.png` (1376x768 RGB). It used an overly frontal camera and a featureless dark head; retained as `needs_review`, not selected.
- Preferred candidate: `assets/generated/style_samples/sailor_sample_v2.png` (1376x768 RGB). It has a clearer face, navy raincoat, hook/rope silhouette, brass accents, cyan rim light, and a closer three-quarter gameplay angle. It is `accepted` as a visual-direction reference, but is not a transparent runtime sprite.

### Fog-Walking Corpse

- Candidate: `assets/generated/style_samples/fog_zombie_sample.png` (1376x768 RGB). It follows the Sailor/map pixel density, overhead angle and palette split: gray-green coat, charcoal/brown base, violet-black contamination, restrained mist. It is `accepted` as a visual-direction reference, but is not a transparent runtime sprite.

### Batch Decision

The user approved the three-sample visual direction. `approval_status` is now `approved`; the map has an accepted runtime derivative, while both unit images remain reference samples until sprite-sheet production.
