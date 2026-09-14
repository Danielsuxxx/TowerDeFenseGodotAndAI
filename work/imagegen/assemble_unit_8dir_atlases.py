"""Build strict 8-direction x 8-frame unit atlases from generated 4x8 masters.

Image generation authors four key poses per direction.  This deterministic pass
owns alpha cleanup, equal-cell slicing, shared character scale, baseline alignment,
and the runtime's 96px 8x8 texture contract.
"""

from __future__ import annotations

import hashlib
import json
from collections import deque
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[2]
RAW_ROOT = ROOT / "work" / "imagegen" / "raw" / "unit_8dir"
REVIEW_ROOT = ROOT / "assets" / "generated" / "review" / "units_8dir"
RUNTIME_ROOT = ROOT / "assets" / "generated" / "runtime" / "units_8dir"
REPORT_ROOT = ROOT / "work" / "imagegen" / "reports" / "unit_8dir"

SOURCE_PATHS = {
    "sailor": RAW_ROOT / "sailor_4x8_master_alpha_candidate.png",
    "spectator": RAW_ROOT / "spectator_4x8_master_alpha_candidate.png",
    "hunter": RAW_ROOT / "hunter_4x8_master_alpha_candidate.png",
    "arbiter": RAW_ROOT / "arbiter_4x8_master_alpha_candidate.png",
    "seer": RAW_ROOT / "seer_4x8_master_alpha_candidate_v2.png",
}

SOURCE_COLUMNS = 4
ROWS = 8
RUNTIME_COLUMNS = 8
CELL = 96
MAX_CONTENT_WIDTH = 90
MAX_CONTENT_HEIGHT = 90
BASELINE_Y = 93
ALPHA_CUTOFF = 8

# Row order is the same as UnitSpriteLibrary sector order.
DIRECTION_VECTORS = [
    (1, 0),
    (1, 1),
    (0, 1),
    (-1, 1),
    (-1, 0),
    (-1, -1),
    (0, -1),
    (1, -1),
]
STAGE_FOR_RUNTIME_COLUMN = [0, 0, 1, 1, 2, 2, 3, 3]


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest().upper()


def remove_seer_checkerboard(image: Image.Image) -> Image.Image:
    """Flood-fill the pale neutral checkerboard from the canvas boundary.

    Connectivity protects enclosed pale face/orb highlights while removing the
    gray antialias fringe that remains attached to the external checkerboard.
    """
    cleaned = image.copy().convert("RGBA")
    pixels = cleaned.load()
    width, height = cleaned.size

    def is_background_candidate(x: int, y: int) -> bool:
        red, green, blue, _alpha = pixels[x, y]
        return min(red, green, blue) >= 150 and max(red, green, blue) - min(red, green, blue) <= 38

    queue: deque[tuple[int, int]] = deque()
    visited: set[tuple[int, int]] = set()
    for x in range(width):
        queue.append((x, 0))
        queue.append((x, height - 1))
    for y in range(height):
        queue.append((0, y))
        queue.append((width - 1, y))

    while queue:
        x, y = queue.popleft()
        if (x, y) in visited or not is_background_candidate(x, y):
            continue
        visited.add((x, y))
        red, green, blue, _alpha = pixels[x, y]
        pixels[x, y] = (red, green, blue, 0)
        if x > 0:
            queue.append((x - 1, y))
        if x + 1 < width:
            queue.append((x + 1, y))
        if y > 0:
            queue.append((x, y - 1))
        if y + 1 < height:
            queue.append((x, y + 1))
    return cleaned


def content_bbox(image: Image.Image) -> tuple[int, int, int, int] | None:
    alpha = image.getchannel("A").point(lambda value: 255 if value >= ALPHA_CUTOFF else 0)
    return alpha.getbbox()


def remove_small_components(image: Image.Image) -> Image.Image:
    """Drop tiny cross-cell fragments while preserving body and detached spell orb."""
    alpha = image.getchannel("A")
    width, height = image.size
    alpha_pixels = alpha.load()
    visited: set[tuple[int, int]] = set()
    components: list[list[tuple[int, int]]] = []
    for y in range(height):
        for x in range(width):
            if (x, y) in visited or alpha_pixels[x, y] < ALPHA_CUTOFF:
                continue
            component: list[tuple[int, int]] = []
            queue: deque[tuple[int, int]] = deque([(x, y)])
            visited.add((x, y))
            while queue:
                current_x, current_y = queue.popleft()
                component.append((current_x, current_y))
                for offset_x, offset_y in ((-1, -1), (0, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (0, 1), (1, 1)):
                    neighbor_x = current_x + offset_x
                    neighbor_y = current_y + offset_y
                    if not (0 <= neighbor_x < width and 0 <= neighbor_y < height):
                        continue
                    if (neighbor_x, neighbor_y) in visited or alpha_pixels[neighbor_x, neighbor_y] < ALPHA_CUTOFF:
                        continue
                    visited.add((neighbor_x, neighbor_y))
                    queue.append((neighbor_x, neighbor_y))
            components.append(component)
    if not components:
        return image
    largest = max(len(component) for component in components)
    minimum_kept_size = max(18, round(largest * 0.02))
    cleaned = image.copy()
    cleaned_pixels = cleaned.load()
    for component in components:
        if len(component) >= minimum_kept_size:
            continue
        for x, y in component:
            red, green, blue, _alpha = cleaned_pixels[x, y]
            cleaned_pixels[x, y] = (red, green, blue, 0)
    return cleaned


def split_master(image: Image.Image, clean_fragments: bool = False) -> list[Image.Image]:
    cells: list[Image.Image] = []
    for row in range(ROWS):
        top = round(row * image.height / ROWS)
        bottom = round((row + 1) * image.height / ROWS)
        for column in range(SOURCE_COLUMNS):
            left = round(column * image.width / SOURCE_COLUMNS)
            right = round((column + 1) * image.width / SOURCE_COLUMNS)
            # The Seer's left-facing release orb straddles the generated stage
            # boundary by six source pixels.  Pull that authored spill into the
            # release crop; fragment cleanup removes it from anticipation.
            if clean_fragments and row == 4 and column == 2:
                left = max(0, left - 8)
            cell = image.crop((left, top, right, bottom))
            if clean_fragments:
                cell = remove_small_components(cell)
            bbox = content_bbox(cell)
            if bbox is None:
                raise ValueError(f"empty source cell at row={row}, column={column}")
            cells.append(cell.crop(bbox))
    return cells


def normalize_master(cells: list[Image.Image]) -> tuple[Image.Image, float, list[dict[str, int]]]:
    shared_scale = min(
        min(MAX_CONTENT_WIDTH / cell.width for cell in cells),
        min(MAX_CONTENT_HEIGHT / cell.height for cell in cells),
    )
    master = Image.new("RGBA", (SOURCE_COLUMNS * CELL, ROWS * CELL), (0, 0, 0, 0))
    placements: list[dict[str, int]] = []
    for index, cell in enumerate(cells):
        row, column = divmod(index, SOURCE_COLUMNS)
        width = max(1, round(cell.width * shared_scale))
        height = max(1, round(cell.height * shared_scale))
        resized = cell.resize((width, height), Image.Resampling.LANCZOS)
        x = column * CELL + (CELL - width) // 2
        y = row * CELL + BASELINE_Y - height
        master.alpha_composite(resized, (x, y))
        placements.append({
            "row": row,
            "stage": column,
            "width": width,
            "height": height,
            "x": x,
            "y": y,
        })
    return master, shared_scale, placements


def translated_frame(frame: Image.Image, offset: tuple[int, int]) -> Image.Image:
    translated = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    translated.alpha_composite(frame, offset)
    return translated


def build_runtime(master: Image.Image) -> Image.Image:
    runtime = Image.new("RGBA", (RUNTIME_COLUMNS * CELL, ROWS * CELL), (0, 0, 0, 0))
    for row in range(ROWS):
        direction_x, direction_y = DIRECTION_VECTORS[row]
        for runtime_column, stage in enumerate(STAGE_FOR_RUNTIME_COLUMN):
            frame = master.crop((stage * CELL, row * CELL, (stage + 1) * CELL, (row + 1) * CELL))
            offset = (0, 0)
            if runtime_column == 1:
                offset = (0, -1)
            elif runtime_column == 3:
                offset = (-direction_x, -direction_y)
            elif runtime_column == 5:
                offset = (2 * direction_x, 2 * direction_y)
            elif runtime_column == 7:
                offset = (-direction_x, -direction_y)
            runtime.alpha_composite(translated_frame(frame, offset), (runtime_column * CELL, row * CELL))
    return runtime


def validate_atlas(image: Image.Image, columns: int, rows: int) -> list[int]:
    populations: list[int] = []
    for row in range(rows):
        for column in range(columns):
            frame = image.crop((column * CELL, row * CELL, (column + 1) * CELL, (row + 1) * CELL))
            alpha = frame.getchannel("A")
            histogram = alpha.histogram()
            population = sum(histogram[ALPHA_CUTOFF:])
            if population < 100:
                raise ValueError(f"under-populated output cell at row={row}, column={column}: {population}")
            border = Image.new("L", (CELL, CELL), 0)
            border_pixels = border.load()
            for index in range(CELL):
                border_pixels[index, 0] = 255
                border_pixels[index, CELL - 1] = 255
                border_pixels[0, index] = 255
                border_pixels[CELL - 1, index] = 255
            if alpha.point(lambda value: 255 if value >= ALPHA_CUTOFF else 0).getbbox() is None:
                raise ValueError(f"empty output cell at row={row}, column={column}")
            if Image.composite(alpha, Image.new("L", alpha.size, 0), border).getbbox() is not None:
                raise ValueError(f"edge-clipped output cell at row={row}, column={column}")
            populations.append(population)
    return populations


def process(asset_id: str, source_path: Path) -> None:
    source = Image.open(source_path).convert("RGBA")
    if asset_id == "seer" and source.getchannel("A").getextrema() == (255, 255):
        source = remove_seer_checkerboard(source)
    if source.getchannel("A").getextrema()[0] != 0:
        raise ValueError(f"{asset_id} source still has no transparent background")

    cells = split_master(source, clean_fragments=asset_id == "seer")
    master, shared_scale, placements = normalize_master(cells)
    runtime = build_runtime(master)
    master_populations = validate_atlas(master, SOURCE_COLUMNS, ROWS)
    runtime_populations = validate_atlas(runtime, RUNTIME_COLUMNS, ROWS)

    REVIEW_ROOT.mkdir(parents=True, exist_ok=True)
    RUNTIME_ROOT.mkdir(parents=True, exist_ok=True)
    REPORT_ROOT.mkdir(parents=True, exist_ok=True)
    review_path = REVIEW_ROOT / f"{asset_id}_4stage_8dir_master.png"
    runtime_path = RUNTIME_ROOT / f"{asset_id}_battlefield_8dir_sheet.png"
    report_path = REPORT_ROOT / f"{asset_id}_8dir_assembly.json"
    master.save(review_path)
    runtime.save(runtime_path)
    report = {
        "asset_id": asset_id,
        "source": str(source_path.relative_to(ROOT)).replace("\\", "/"),
        "review_master": str(review_path.relative_to(ROOT)).replace("\\", "/"),
        "runtime_atlas": str(runtime_path.relative_to(ROOT)).replace("\\", "/"),
        "source_size": list(source.size),
        "review_size": list(master.size),
        "runtime_size": list(runtime.size),
        "shared_scale": shared_scale,
        "baseline_y": BASELINE_Y,
        "row_semantics": ["right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right"],
        "source_stage_semantics": ["idle", "anticipation", "release", "recovery"],
        "runtime_column_semantics": ["idle_a", "idle_b", "anticipation_a", "anticipation_b", "release_a", "release_b", "recovery_a", "recovery_b"],
        "source_sha256": sha256(source_path),
        "review_sha256": sha256(review_path),
        "runtime_sha256": sha256(runtime_path),
        "master_population_range": [min(master_populations), max(master_populations)],
        "runtime_population_range": [min(runtime_populations), max(runtime_populations)],
        "placements": placements,
    }
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"ASSEMBLED {asset_id}: {runtime_path} {runtime.size}")


def main() -> None:
    for asset_id, source_path in SOURCE_PATHS.items():
        process(asset_id, source_path)


if __name__ == "__main__":
    main()
