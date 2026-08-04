"""Slice the generated terrain atlas into the 8x4x96 runtime tile sheet.

Layout follows resources/assets/atlas-map.v1.json. The generator added thin
dark separators, so every cell is inset before resizing. Decoration cells
(rows 1 and 2) sit on white and get chroma-keyed; terrain rows (0 and 3)
are full-bleed.
"""
from pathlib import Path

from PIL import Image

ROOT = Path(r"C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense")
SRC = ROOT / "work" / "wegame-imagegen" / "terrain_atlas_raw.png"
DST = ROOT / "assets" / "generated" / "runtime" / "atlas" / "terrain_tiles.png"
COLS, ROWS, CELL = 8, 4, 96
INSET_RATIO = 0.055
KEY_THRESHOLD = 232
DECOR_ROWS = {1, 2}


def main() -> None:
    img = Image.open(SRC).convert("RGBA")
    w, h = img.size
    print("source size:", w, h)
    cell_w, cell_h = w / COLS, h / ROWS

    sheet = Image.new("RGBA", (COLS * CELL, ROWS * CELL), (0, 0, 0, 0))
    for row in range(ROWS):
        for col in range(COLS):
            ix = round(cell_w * INSET_RATIO)
            iy = round(cell_h * INSET_RATIO)
            box = (round(col * cell_w) + ix, round(row * cell_h) + iy,
                   round((col + 1) * cell_w) - ix, round((row + 1) * cell_h) - iy)
            cell = img.crop(box).resize((CELL, CELL), Image.LANCZOS)
            if row in DECOR_ROWS:
                px = cell.load()
                for y in range(CELL):
                    for x in range(CELL):
                        r, g, b, a = px[x, y]
                        if r >= KEY_THRESHOLD and g >= KEY_THRESHOLD and b >= KEY_THRESHOLD:
                            px[x, y] = (r, g, b, 0)
            sheet.paste(cell, (col * CELL, row * CELL), cell)

    DST.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(DST)
    print("saved:", DST, sheet.size)


if __name__ == "__main__":
    main()
