# 2026-08-23 occult audio layer trace

## Goal

Add a first playable music and sound layer without coupling presentation to combat ownership or importing unresolved third-party recordings.

## Decision

- Music: one seamless 32-second stereo occult battlefield loop.
- Causal SFX: UI selection, deployment, wave start, promotion, madness, suppression, victory, defeat, and five pathway attack timbres.
- Mix ownership: explicit `Master`, `Music`, and `SFX` buses.
- Runtime ownership: one `AudioDirector` with one music player and eight reusable SFX voices.
- Density guard: pathway attack onsets are globally limited to one every 65 ms; damage values do not emit their own simultaneous hit sound.
- Test behavior: headless runs load and route every stream without opening a physical audio device; Windows runs enable actual playback.

## Assets and metadata

- WAV generation is deterministic and project-authored in `work/audio/generate_audio_assets.py`.
- No samples, recordings, or third-party compositions are embedded.
- Per-file path, duration, channels, loop policy, and SHA-256 are recorded in `resources/audio/audio-manifest.r1.json`.
- Design and replacement constraints are recorded in `docs/assets/briefs/occult-audio-r1.md`.

## Integration

- `scenes/main.tscn` owns the visible `AudioDirector` node.
- `scripts/main.gd` emits only high-level UI, deployment, wave, sequence, suppression, and result cues.
- `scripts/entities/transcendent_unit.gd` emits the pathway ID only after a real attack resolves.
- Playback failure is silent and cannot change phase, economy, damage, routes, or target selection.

## Evidence

- IR strict validation: pass, 0 warnings.
- Change contract validation: pass.
- Module boundaries: pass; `main.gd` remains below its 640-line budget.
- Audio runtime probe: pass for 32-second loop, 13 SFX, 3 buses, 8 voices, missing-resource fallback, volume controls, and attack limiting.
- Windows OpenGL/audio-device boot: pass with no runtime errors.
- Asset loading, single-source combat FX, idle recovery, smoke, and runtime capture probes: pass.
- Deterministic full playthrough: VICTORY, anchor 9/10; simulation result unchanged.
- Aggregate quality harness reaches the pre-existing per-map calibration debt and stops at `Missing ANCHOR_POSITION in battlefield_layout.gd`; this is not caused by the audio slice. The older asset-metadata reconciliation debt also remains outside this change.

## Mix QA

- No generated file clips: measured peak range is 0.261 to 0.457 for SFX and 0.375 for music before bus gain.
- Music bus starts at -9 dB; SFX bus starts at -4 dB.
- Final human loudness, fatigue, and tonal-fit review is still required before release audio approval.
