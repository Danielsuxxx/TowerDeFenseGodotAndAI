"""Generic sprite-sheet slicer: chroma-key white, equal 8x4 grid, 96px cells.

Usage: python slice_sheet.py <raw_png> <dst_png>
"""
import sys
from pathlib import Path

from PIL import Image

COLS, ROWS, CELL = 8, 4, 96
KEY_THRESHOLD = 235


def main(src: Path, dst: Path) -> None:
    img = Image.open(src).convert("RGBA")
    w, h = img.size
    px = img.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if r >= KEY_THRESHOLD and g >= KEY_THRESHOLD and b >= KEY_THRESHOLD:
                px[x, y] = (r, g, b, 0)

    cell_w, cell_h = w // COLS, h // ROWS
    sheet = Image.new("RGBA", (COLS * CELL, ROWS * CELL), (0, 0, 0, 0))
    for row in range(ROWS):
        for col in range(COLS):
            cell = img.crop((col * cell_w, row * cell_h, (col + 1) * cell_w, (row + 1) * cell_h))
            bbox = cell.getbbox()
            if bbox:
                cell = cell.crop(bbox)
            scale = min(CELL * 0.92 / cell.width, CELL * 0.92 / cell.height)
            new_size = (max(1, round(cell.width * scale)), max(1, round(cell.height * scale)))
            cell = cell.resize(new_size, Image.LANCZOS)
            ox = col * CELL + (CELL - new_size[0]) // 2
            oy = row * CELL + (CELL - new_size[1])
            sheet.paste(cell, (ox, oy), cell)

    dst.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(dst)
    print("saved:", dst, sheet.size)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
