# Occult Battlefield Audio R1

## Purpose

This is the first playable audio layer for `PLAN-022`. It gives the battlefield a restrained occult atmosphere and makes important player actions audibly causal without changing simulation results.

## Music language

- One seamless 32-second stereo loop.
- Low drone, measured ritual pulse, sparse bell partials, and a restrained modal contour.
- The loop stays below combat SFX and avoids a heroic orchestral tone that would conflict with the project's mystery and loss-of-control tension.

## SFX language

- UI click: dry and short.
- Deployment: rising seal activation.
- Wave start: three-stage warning call.
- Promotion: upward ritual glissando.
- Madness: unstable low modulation and noise.
- Suppression: descending closure and stable ring.
- Victory/defeat: short tonal cadences, not full jingles.
- Five pathway attacks use different pitch envelopes and transient textures so repeated attacks remain identifiable with placeholder visuals.

## Runtime constraints

- `Music` and `SFX` are independent buses under `Master`.
- SFX use eight reusable voices; no attack creates a new player node.
- Pathway attack playback is globally rate-limited to one onset every 65 ms to prevent an unreadable sound wall.
- Missing resources are silent failures and cannot stop gameplay.

## Provenance and replacement

Every WAV is deterministically synthesized by `res://work/audio/generate_audio_assets.py`. No external samples or copyrighted recordings are included. Runtime semantic IDs live in `res://resources/audio/audio-manifest.r1.json`, so later final audio can replace the files without changing combat ownership.
