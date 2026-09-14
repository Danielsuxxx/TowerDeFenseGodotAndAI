"""Normalize the reviewed Sailor diagonal sample into the project's 8x4 atlas contract.

The generated source already contains real alpha.  This script deliberately avoids
chroma-keying and uses one shared scale across every frame so animation proportions
do not pulse between anticipation, release, and recovery poses.
"""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image


COLS = 8
ROWS = 4
CELL = 96
MAX_CONTENT_WIDTH = 88
MAX_CONTENT_HEIGHT = 88
BASELINE_Y = 92
ALPHA_CUTOFF = 8


def content_bbox(image: Image.Image) -> tuple[int, int, int, int] | None:
    alpha = image.getchannel("A").point(lambda value: 255 if value >= ALPHA_CUTOFF else 0)
    return alpha.getbbox()


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest().upper()


def normalize(source_path: Path, output_path: Path, report_path: Path) -> None:
    source = Image.open(source_path).convert("RGBA")
    source_width, source_height = source.size
    cells: list[Image.Image] = []
    boxes: list[tuple[int, int, int, int]] = []

    for row in range(ROWS):
        top = round(row * source_height / ROWS)
        bottom = round((row + 1) * source_height / ROWS)
        for column in range(COLS):
            left = round(column * source_width / COLS)
            right = round((column + 1) * source_width / COLS)
            cell = source.crop((left, top, right, bottom))
            bbox = content_bbox(cell)
            if bbox is None:
                raise ValueError(f"empty generated cell at row={row}, column={column}")
            cells.append(cell.crop(bbox))
            boxes.append(bbox)

    shared_scale = min(
        1.0,
        min(MAX_CONTENT_WIDTH / cell.width for cell in cells),
        min(MAX_CONTENT_HEIGHT / cell.height for cell in cells),
    )
    atlas = Image.new("RGBA", (COLS * CELL, ROWS * CELL), (0, 0, 0, 0))
    normalized_cells: list[dict[str, int]] = []

    for index, cell in enumerate(cells):
        row, column = divmod(index, COLS)
        width = max(1, round(cell.width * shared_scale))
        height = max(1, round(cell.height * shared_scale))
        resized = cell.resize((width, height), Image.Resampling.LANCZOS)
        x = column * CELL + (CELL - width) // 2
        y = row * CELL + BASELINE_Y - height
        atlas.alpha_composite(resized, (x, y))
        normalized_cells.append(
            {
                "row": row,
                "column": column,
                "source_width": cell.width,
                "source_height": cell.height,
                "output_width": width,
                "output_height": height,
                "atlas_x": x,
                "atlas_y": y,
            }
        )

    output_path.parent.mkdir(parents=True, exist_ok=True)
    atlas.save(output_path)
    report = {
        "source": str(source_path),
        "output": str(output_path),
        "source_size": [source_width, source_height],
        "output_size": [atlas.width, atlas.height],
        "grid": {"columns": COLS, "rows": ROWS, "cell_size": CELL},
        "shared_scale": shared_scale,
        "baseline_y": BASELINE_Y,
        "source_sha256": sha256(source_path),
        "output_sha256": sha256(output_path),
        "cells": normalized_cells,
    }
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("report", type=Path)
    args = parser.parse_args()
    normalize(args.source, args.output, args.report)


if __name__ == "__main__":
    main()
