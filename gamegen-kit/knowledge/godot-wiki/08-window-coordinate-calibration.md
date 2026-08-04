# Window-Coordinate Calibration

## Use

Use this note when a gameplay overlay or fixed route must align with a background image, but the team is not yet in the final art-polish stage.

## Confirmed facts

- A screenshot or cropped local view is useful for spotting obvious problems, but it is not a stable source of spatial truth.
- In a 2D Godot scene, route points, slots, anchors, and debug markers should be placed in the same window/world coordinate system used by the runtime scene.
- If a background image is already bound at a fixed viewport size, a lightweight calibration layer can provide reliable placement without treating the image itself as gameplay geometry.
- The goal of calibration is not to promote art into rules. The goal is to stop manual visual guesswork from drifting away from runtime coordinates.

## Recommended route

- Lock the working viewport and record it in IR or validation notes before calibrating points.
- Add a lightweight calibration layer with explicit marker nodes or data points for entry, bend, anchor, and deployment-zone reference positions.
- Read and edit those markers in window/world coordinates inside Godot instead of manually copying points from screenshots.
- Keep authoritative gameplay geometry in IR or route data, then let runtime drawing and enemy movement read from the same calibrated values.
- Treat calibration as an intermediate engineering aid for the minimum slice, not as final scene polish.

## Validation

- Validate route data alignment and route scene logic separately.
- Re-check calibrated points after any viewport, camera, background crop, or anchor-position change.
- If the background changes materially, recalibrate markers before adjusting presentation style.

## Do not assume

- Do not assume that human visual inspection alone is precise enough for repeated waypoint edits.
- Do not assume that a background image implies trustworthy road edges, collision, or build legality.
- Do not spend time polishing overlay visuals before the playable loop is stable; calibration is for placement confidence, not finish quality.
