# Sailor diagonal animation sample trace

Date: 2026-08-23  
Change contract: `CHANGE-2026-034`  
Outcome: implemented as a review-only sample; not bound to runtime.

## Intent

Test whether one accepted four-direction battlefield identity can be extended into authored diagonal poses before expanding the asset contract to all five pathways. The accepted runtime sheet remained the identity authority and was never overwritten.

## Generation trace

1. Initial reference-guided 8x4 generation produced strong directional layout but drifted into an older, bearded character. Rejected for identity mismatch.
2. Identity correction restored the young clean-shaven Sailor, blue-gray hair, teal coat, brown trousers, boots, harpoon, and compact proportions. The result contained a painted checkerboard rather than alpha.
3. Background extraction produced genuine transparency and retained all 32 frames. This became the v1 review source.
4. Action-readability correction strengthened wind-up, thrust, coat drag, and body weight, but returned only seven occupied cells per row and painted a checkerboard. Rejected.
5. Exact atlas-contract repair was explicitly told to populate column 6; it again returned only seven occupied cells per row. Rejected and generation stopped to avoid open-ended iteration.

Generated action-study attempt retained inside the workspace but outside runtime:

- `work/imagegen/raw/sailor_diagonal_action_study_failed_grid.png`

## Deterministic processing

`work/imagegen/normalize_sailor_diagonal_sample.py` converts the selected transparent source into a 768x384 atlas. It uses all source pixels, performs no chroma key, applies one shared scale to all frames, and aligns every frame to the same local foot baseline.

Selected outputs:

- `work/imagegen/raw/sailor_diagonal_sample_v1_source.png`
- `assets/generated/review/units/sailor_diagonal_sample_v1.png`
- `assets/generated/review/units/sailor_diagonal_sample_v1.meta.json`
- `work/imagegen/reports/sailor_diagonal_sample_v1.normalization.json`

## Verification

- Godot headless import: pass.
- `tests/sailor_diagonal_sample_probe.gd`: pass; 32 populated 96x96 cells, transparent margins, review-only metadata.
- `tests/asset_loading_probe.gd`: pass.
- `tests/unit_direction_visual_probe.gd`: pass.
- `tests/combat_motion_timing_probe.gd`: pass.
- `tests/smoke.gd`: pass.

## Decision

The complete v1 sheet is useful as a direction and identity sample, but its anticipation/release silhouettes are not yet strong enough for the visual-wow target. The later action studies are useful pose references, but their missing-frame structure makes them invalid atlases. Keep the current four-direction runtime sheet and eight-sector code adapter until an authored or deterministically assembled 32-frame production sheet passes the same gate.
