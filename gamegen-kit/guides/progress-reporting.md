# Progress Reporting Rubric

This guide defines the default progress-reporting language for GameGen projects.

The goal is to stop progress from collapsing into one misleading number. Game work needs at least five separate dimensions:

1. `engineering_stability`
   Measures runtime stability, architecture health, deterministic validation, and restart safety.
2. `gameplay_completion`
   Measures how much of the approved playable loop is actually implemented and verified.
3. `scene_blockout_completion`
   Measures route points, deployment zones, anchor placement, world coordinates, calibration, and graybox readability.
4. `vision_realization`
   Measures closeness to the user's intended game fantasy, tone, distinctiveness, and feel.
5. `art_implementation`
   Measures formal production art only. Do not inflate this with graybox overlays, debug lines, or placeholder rectangles.

## Reporting rules

- Always report all five dimensions together.
- Treat `scene_blockout_completion` and `art_implementation` as separate categories.
- A playable graybox can raise blockout progress without raising art progress.
- If art has not formally started, report `art_implementation.status = not_started`.
- `vision_realization` is not the same as engineering progress. A stable prototype may still be far from the user's intended product.
- Scores are estimates for decision support, not claims of objective truth.

## Suggested heuristics

- `0-20`: barely established
- `21-40`: early but real
- `41-60`: core shape exists
- `61-80`: stable iteration zone
- `81-100`: close to ship quality for that dimension

## Update cadence

- Refresh the snapshot whenever a meaningful gameplay slice lands.
- Refresh it after major refactors that materially change stability.
- Refresh it when the art pipeline officially starts, shifts direction, or is blocked.

## Source of truth

- Project-local state should live in `docs/state/project-state.json`.
- Reusable structure should follow `templates/project-state.json`.
- If a task reports progress verbally, it should mirror the latest stored snapshot unless the agent explicitly states that it is giving a newer estimate.
