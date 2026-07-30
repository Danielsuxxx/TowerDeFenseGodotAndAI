# Fog Harbor Art Samples: Self-Contained Generation Pack

This document is an ASCII-only prompt pack so it can be opened reliably in any editor or image tool.

## Goal

Create only three style-validation samples for the original 2D tower-defense game "Lost Sequence: Occult Tower Defense":

1. Fog Harbor Outer Ring map backdrop.
2. Sailor friendly-unit visual sample.
3. Fog-Walking Corpse enemy visual sample.

Do not mass-produce final game assets yet. The three samples must use one shared visual language.

## Non-Negotiable Batch Rules

- Batch ID: fog-harbor-sample-r1
- Generate in this order: map, Sailor, Fog-Walking Corpse.
- All three images must share pixel density, camera angle, hard-edge treatment, lighting direction, palette discipline, and material rendering.
- If your tool supports reference images, use the selected map as a style/color reference for Sailor. Then use the selected map plus Sailor as style references for Fog-Walking Corpse. Use reference images for style only, not for copying subjects or layout.
- Do not use generated art to define enemy routes, build slots, forbidden cells, collision, navigation, or anchor trigger geometry. Those remain code and design data.
- Generate four candidates per asset and select one after checking the acceptance list at the end.

## Master Prompt: append to every asset prompt

```text
Original 2D tower-defense game art direction. Low-saturation western occult fantasy combined with Victorian steampunk, set in a rain-soaked fog harbor at night. Authentic low-resolution pixel art: crisp hard pixel clusters, limited palette, deliberate readable silhouettes, no anti-aliasing, no smooth vector edges, no painterly fake pixel filter. Fixed top-down or very slight oblique top-down gameplay camera.

Environment palette: coal black, blue gray, muted gray green, wet stone. Accent palette: aged brass and warm gas-lamp glow, cyan spiritual glow. Enemy and pollution palette: violet-black and dark green. Keep background low contrast and keep gameplay subjects readable. Lighting: cold rainy blue-gray ambient light with sparse warm brass rim light; cyan spirit glow is reserved for focal magical accents.

No text, no UI, no numbers, no logo, no watermark, no third-party IP, no existing fictional character likeness. No 3D render, no photorealism, no anime, no smooth digital painting, no soft blurred pseudo-pixel art.
```

## Negative Prompt: append to every asset prompt

```text
text, Chinese text, English text, UI, interface, card frame, labels, numbers, logo, watermark, signature, 3D, CGI, photorealism, realistic photo, smooth vector, anti-aliasing, soft airbrush, blurry pixel art, anime portrait, cinematic poster, cyberpunk neon city, modern city, copyrighted character, game screenshot overlay
```

## Asset A: Fog Harbor Outer Ring map backdrop

Output filename: `fog_harbor_map_sample.png`

Suggested canvas: 1280x720 landscape, or the closest 16:9 size.

Opaque background. This is a scene visual sample, not gameplay geometry.

```text
Create an original battle-map visual backdrop named Fog Harbor Outer Ring. Rainy night at the outer district of a gothic Victorian steampunk harbor: wet coal-black stone paving, blue-gray harbor fog, restrained gothic masonry at the edges, abandoned iron rail fragments or aged brass pipes near the edges, a few warm brass gas lamps, faint cyan spiritual glow, subtle violet-black contamination far from the center. Wet surfaces have restrained rain reflections and small puddles.

Wide 16:9 battlefield composition. Preserve a large, calm, low-contrast open central area. Place buildings, pipes, lamps, fog, and decoration mainly near borders and corners. The central area must remain visually readable for later code-defined enemy paths, ten build slots, units, and a reality anchor.

Do not include characters, monsters, corpses, UI, text, arrows, highlighted roads, a tile grid, chessboard cells, build pads, route markings, base marker, objective marker, collision markers, navigation symbols, or any image element that defines gameplay geometry.
```

## Asset B: Sailor friendly unit sample

Output filename: `sailor_sample.png`

Suggested canvas: 1024x1024. Use a dark neutral minimal opaque background.

This is a unit visual sample, not a final sprite sheet. It must be easy to redraw later at 48x48 or 64x64.

```text
Create one original friendly unit called Sailor for an occult Victorian steampunk tower-defense game. Full-body battle-ready adult sailor, viewed from the exact same fixed top-down or very slight oblique top-down gameplay camera described in the master prompt. Thick deep navy raincoat, short blade or hooked tool, heavy boots, modest aged brass buckles and harbor equipment. The figure is quiet, reliable, dangerous, and supernatural-adjacent without resembling any existing fictional character.

Composition: one single centered full-body gameplay silhouette with generous clear margin. This must be readable after being redrawn at 48x48 or 64x64, so prioritize a strong raincoat, hat or shoulder silhouette, and weapon read over small decorative details. Use navy, coal black, gray blue, small brass accents, and a restrained cyan spiritual edge light.

No portrait framing, no card frame, no UI, no other character, no action-scene background, no oversized weapon, and no transparent smoke obscuring the silhouette.
```

## Asset C: Fog-Walking Corpse enemy sample

Output filename: `fog_zombie_sample.png`

Suggested canvas: 1024x1024. Use a dark neutral minimal opaque background.

This is a unit visual sample, not a final sprite sheet. It must be easy to redraw later at 48x48 or 64x64.

```text
Create one original common enemy called Fog-Walking Corpse for the same occult Victorian steampunk tower-defense game. Full-body compact shambling human corpse, viewed from the exact same fixed top-down or very slight oblique top-down gameplay camera and pixel density as the Sailor sample. Ragged gray-green coat, wet decayed cloth, slightly hunched head-and-shoulder silhouette, controlled violet-black contamination, a tiny sickly mist trail. It should feel eerie, damp, and dangerous, but not gory and not photorealistic.

Composition: one single centered full-body gameplay silhouette with generous clear margin. It must remain legible after being redrawn at 48x48 or 64x64. Use gray green, coal black, dark brown and violet-black pollution. Do not use cyan spiritual glow or brass gold as dominant colors; those belong to friendly and interactive reading.

No blood, exposed organs, dismemberment, crowd, friendly character, UI, labels, health bar, logo, watermark, portrait framing, or movie-poster composition.
```

## Recommended Tool Settings

- Select a model capable of authentic pixel art and image-reference consistency.
- Lock the same model version, style preset, sampler, seed policy, and upscale policy across this batch where supported.
- Use medium-high style strength, but not so high that readable game silhouettes are lost.
- Do not use an upscaler that smooths, sharpens, or invents non-pixel edges.
- Do not request transparent backgrounds for this sample batch. Transparent final sprites are a later asset-production task.

## Candidate Acceptance Checklist

Reject a candidate if any important check fails:

- [ ] It reads as authentic hard-edge limited-palette pixel art, not illustration with a pixel filter.
- [ ] The map reads as rainy fog harbor, Victorian steampunk, occult, and low saturation.
- [ ] The central map area remains open and low contrast.
- [ ] The map contains no paths, arrows, build slots, anchor marker, grid, UI, or gameplay geometry.
- [ ] Sailor and Fog-Walking Corpse use the same camera angle, pixel density, edge hardness, and lighting direction.
- [ ] Sailor reads as navy / brass / restrained cyan, while the enemy reads as gray-green / violet-black.
- [ ] Units are gameplay silhouettes, not portraits, posters, or character cards.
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

Then tell Codex: "images are in the folder". Codex will inspect dimensions and style consistency, register generated assets, and show a Godot preview before any final runtime binding.
