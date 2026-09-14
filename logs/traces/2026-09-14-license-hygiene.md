# 2026-09-14 License Hygiene

## Outcome

- Project-authored code, configuration, tests, automation, and text documentation are released under MIT.
- Deterministically synthesized project audio is released under CC BY 4.0.
- Bundled Noto fonts retain SIL OFL 1.1.
- Generated visual assets and media reproducing them remain outside the open grants pending provenance and redistribution review.
- The unused SimHei development copy was removed because its redistribution rights were unresolved.

## IR update

The obsolete SimHei asset entry and binding were removed. `ASSET-UI-FONT-NOTO-SANS-CJK-SC` is now the sole current UI-font asset and scene binding. No gameplay, scene geometry, balance, or runtime asset identity changed.

## Rationale

A visible watermark does not grant reuse rights or satisfy open-source license notice requirements. The mixed-license notice keeps the software genuinely open source while avoiding an unsupported claim that every generated visual asset is already cleared for standalone redistribution.
