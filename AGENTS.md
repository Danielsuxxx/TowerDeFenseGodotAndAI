# MyTowerDefense — Project Instructions

1. Read `gamegen-kit/system-prompt.codex.md`, `gamegen-kit/AGENTS.md`, `gamegen-kit/GAME_GEN_HANDOFF.md`, and `gamegen-kit/godep-core/read-gates.md` before planning or implementation.
2. The canonical project IR is in `ir/`; it maps the user-provided plan and must be confirmed before modifying Godot `.tscn`, `.gd`, `.tres`, assets, or bindings.
3. Keep game-specific artifacts in this project. Do not modify `gamegen-kit/` unless the user explicitly asks to maintain the kit itself.
4. Record validation evidence under `logs/` and `docs/test/`; preserve the traceability chain in `ir/traceability.json`.
