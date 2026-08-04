# Scene-Attached Overlay Discipline

## Use

Use this note when gameplay geometry must remain code-defined but is drawn over an accepted background or scene visual.

## Confirmed facts

- Gameplay geometry and its visual overlay are different responsibilities. The geometry defines truth; the overlay explains that truth to the player.
- A route overlay can be technically correct and still visually wrong if it introduces a second, contradictory shape language above the approved background.
- Background art must not become hidden gameplay data, but the overlay still has to respect the scene's perspective, negative space, and material language.
- Build slots, routes, anchor markers, and danger zones compete for the same readable space. Their visual hierarchy must be decided together instead of one-by-one.

## Rules

- Treat the approved background as the dominant visual layer unless the user explicitly wants loud debug geometry.
- Prefer low-profile route cues such as faint guide lines, embedded markers, soft glows, or ground-attached accents before introducing thick rails or floating corridors.
- If the route shape is fixed but the environment is atmospheric, the route should read as a guide on top of the ground, not as a new piece of architecture unless the background also supports that fiction.
- Validate two things separately: route data alignment and route scene logic alignment. Passing the first does not imply passing the second.
- When a route overlay, build slots, and anchor all occupy the same center field, re-evaluate them as one composition rather than nudging a single path segment.

## Do not assume

- Do not assume that waypoint synchronization alone resolves readability or scene logic.
- Do not assume that a generated background with open space automatically justifies a heavy visible road.
- Do not assume that the first debug presentation should survive unchanged into the accepted art-bound slice.
