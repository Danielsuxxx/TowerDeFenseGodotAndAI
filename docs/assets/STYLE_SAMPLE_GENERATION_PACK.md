# Illustrated Occult Card Direction: Self-Contained Generation Pack

This document is ASCII-only so it can be opened reliably in any editor or image tool.

## Goal

Reset the visual baseline for "Lost Sequence: Occult Tower Defense" from the retired fog-harbor pixel look to a unified illustrated 2D direction.

We still validate only three sample assets first:

1. Fog Harbor battlefield backdrop in the new illustrated language.
2. Sailor identity sample that can drive both card art and battlefield-unit translation.
3. Fog-Walking Corpse identity sample that can drive both enemy card-facing art and battlefield-unit translation.

Do not mass-produce final game assets yet.

## Non-Negotiable Batch Rules

- Batch ID: occult-card-illustration-r1
- Generate in this order: map, Sailor, Fog-Walking Corpse.
- All three images must share line confidence, shading discipline, palette logic, costume-material handling, and occult-fantasy tone.
- Card art influence belongs to framing language, ornament rhythm, and character presentation. It does not mean deployed battlefield units should literally be drawn inside cards.
- If your tool supports reference images, use the selected map as a color/material reference for Sailor. Then use the selected map plus Sailor as style references for Fog-Walking Corpse. Use references for style only, not for copying layout or subjects.
- Do not use generated art to define enemy routes, build slots, forbidden cells, collision, navigation, or anchor trigger geometry. Those remain code and design data.
- Generate four candidates per asset and select one after checking the acceptance list at the end.

## Master Prompt: append to every asset prompt

```text
Original 2D occult-fantasy tower-defense game art direction. Clean illustrated line art, flat-to-cel shading, restrained texture, elegant silhouette control, muted gray-violet atmosphere, selective brass and spirit-color accents. Inspired by decorative tarot-card presentation for identity and UI mood, but still designed to translate into clear battlefield units for gameplay.

Materials should read through clear value grouping instead of noise texture. Character faces, hands, weapons, and magical focal points may hold the strongest local contrast. Environment art should stay quieter than characters. No literal gameplay card frame unless the prompt explicitly requests roster-facing card presentation.

No text, no UI, no numbers, no logo, no watermark, no third-party IP, no existing fictional character likeness. No pixel art, no fake pixel filter, no photorealism, no 3D render, no soft blurry painterly gradients.
```

## Negative Prompt: append to every asset prompt

```text
text, Chinese text, English text, UI, interface, labels, numbers, logo, watermark, signature, 3D, CGI, photorealism, realistic photo, pixel art, fake pixel filter, chunky pixel edges, blurry airbrush, muddy painterly texture, copyrighted character, gameplay screenshot overlay, literal trading card on battlefield
```

## Asset A: Fog Harbor battlefield backdrop

Output filename: `fog_harbor_map_sample.png`

Suggested canvas: 1280x720 landscape, or the closest 16:9 size.

Opaque background. This is a scene visual sample, not gameplay geometry.

```text
Create an original battlefield backdrop named Fog Harbor Outer Ring for an occult fantasy tower-defense game. Rainy harbor district at night, but rendered in clean illustrated 2D rather than pixel art. Wet stone paving, restrained gothic walls at the edges, a few brass lamps, subtle ritual ornament, faint spirit light, and soft gray-violet atmosphere.

Wide 16:9 battlefield composition. Preserve a large calm central play area with lower contrast and lower ornament density in the middle. Push the richest decoration toward borders, corners, walls, pipes, lamps and architectural framing. The scene should feel elegant, mysterious and readable.

Do not include characters, monsters, UI, text, arrows, highlighted roads, tile grids, build pads, route markings, base markers, objective markers, collision markers, or any image element that defines gameplay geometry.
```

## Asset B: Sailor identity sample

Output filename: `sailor_sample.png`

Suggested canvas: 1024x1408 vertical.

Opaque background.

This is an identity sample for a friendly unit. It must be suitable for both:

- a roster or card-facing character presentation
- later translation into a simplified battlefield-unit render

```text
Create one original friendly unit called Sailor for an occult fantasy tower-defense game. Full-body adult character with strong readable silhouette, quiet determination, and practical supernatural hunter energy. Clothing language: fitted white or pale shirt, dark corset or layered vest, brown or umber trousers, leather gloves or bracers, boots, one short blade or compact weapon, restrained brass fittings.

Presentation: elegant illustrated 2D character art with clean line work and flat-to-cel shading. You may use a subtle ornamental backdrop or framing rhythm that suggests tarot-card presentation, but keep the character itself fully readable and easy to translate into a battlefield unit. Preserve clear hair shape, weapon read, coat or torso block, and accent-color logic.

Composition: one centered full-body figure with generous margin, strong silhouette, and no typography. The result should feel like approved style direction for both card identity and in-battle simplification.
```

## Asset C: Fog-Walking Corpse identity sample

Output filename: `fog_zombie_sample.png`

Suggested canvas: 1024x1408 vertical.

Opaque background.

This is an identity sample for a common enemy. It must be suitable for both:

- enemy-facing codex or encounter presentation
- later translation into a simplified battlefield-unit render

```text
Create one original common enemy called Fog-Walking Corpse for the same occult fantasy tower-defense game. Full-body human corpse silhouette with damp ragged clothing, slight hunch, controlled contamination, and eerie but readable proportions. Use muted grave-moss, charcoal, dead umber and poison-violet accents. Keep the design threatening without gore.

Presentation: elegant illustrated 2D character art with clean line work and flat-to-cel shading. You may use a subtle ornamental backdrop or frame rhythm that suggests occult catalog or card presentation, but the enemy itself must remain directly translatable into a battlefield unit with clear silhouette and color grouping.

Composition: one centered full-body figure with generous margin, no typography, no crowd, and no scenery that competes with the subject.
```

## Recommended Tool Settings

- Use one model that is strong at clean stylized 2D illustration consistency.
- Lock the same model version, prompt discipline, and upscale policy across the batch where supported.
- Prefer medium-high style strength while protecting silhouette readability.
- Do not use a smoother or enhancer that collapses line quality into mush.
- Do not request transparent backgrounds for this sample batch. Transparent runtime sprites are a later production step.

## Candidate Acceptance Checklist

Reject a candidate if any important check fails:

- [ ] It reads as clean 2D illustration rather than pixel art or pseudo-painting.
- [ ] The map keeps a readable, quiet central play area.
- [ ] The map contains no route, slot, anchor, grid, UI, or gameplay-geometry implication.
- [ ] Sailor and Fog-Walking Corpse clearly belong to the same world and rendering logic.
- [ ] Character identity looks suitable for both card-facing presentation and later battlefield translation.
- [ ] Battlefield simplification still feels feasible from the sample silhouette and color grouping.
- [ ] No text, logo, watermark, or third-party IP resemblance is visible.

## Delivery

Save the three selected PNG files in this folder:

```text
C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense\assets\generated\style_samples\
```

Use exactly these filenames:

```text
fog_harbor_map_sample.png
sailor_sample.png
fog_zombie_sample.png
```

Then tell Codex: "images are in the folder". Codex will inspect dimensions, register asset status, and decide whether the sample is ready to seed battlefield-runtime derivatives.
