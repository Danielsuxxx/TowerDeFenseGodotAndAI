# 2026-09-14 Web Export and GitHub Pages

## Scope

- Add a single-threaded Godot 4.7.1 Web export preset.
- Build and deploy the Web export with GitHub Actions and GitHub Pages.
- Link the hosted game from the README so players do not need a local Godot installation.

## Runtime Compatibility Repair

`scripts/main.gd` previously called `FontFile.load_dynamic_font()` for a font inside `res://`. That API expects an external runtime file, while exported Godot projects package imported font resources. The Web build therefore displayed missing-glyph boxes and logged that the source TTF could not be opened.

The font is now loaded as an imported Godot resource with `preload()`. This preserves the same font and UI appearance while working in exported builds.

## IR Decision

No Canonical JSON IR files changed. The work does not alter gameplay rules, scene structure, asset identity, layout authority, or acceptance criteria; it only adds a distribution target and corrects the loading mechanism for an already registered runtime font.

## Evidence

- Godot 4.7.1 headless import completed successfully.
- Godot 4.7.1 release Web export completed successfully with the no-threads template.
- A clean Chrome session loaded the local HTTP build with Chinese text rendered correctly and no console errors.
- The title screen accepted pointer input and advanced into the gameplay guide.
- Existing headless gameplay and IR validation commands were rerun before commit.
