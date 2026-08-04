"""Slice the generated sailor sheet: chroma-key white, equal 8x4 grid, 96px cells."""
from pathlib import Path

from PIL import Image

ROOT = Path(r"C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense")
SRC = ROOT / "work" / "wegame-imagegen" / "sailor_battlefield_raw.png"
DST = ROOT / "assets" / "generated" / "runtime" / "units" / "sailor_battlefield_sheet.png"
COLS, ROWS, CELL = 8, 4, 96
KEY_THRESHOLD = 235  # near-white becomes transparent


def main() -> None:
    img = Image.open(SRC).convert("RGBA")
    w, h = img.size
    print("source size:", w, h)

    # Chroma-key near-white background to transparent.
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
            # Trim transparent margins, then fit into the 96px cell anchored bottom-center.
            bbox = cell.getbbox()
            if bbox:
                cell = cell.crop(bbox)
            scale = min(CELL * 0.92 / cell.width, CELL * 0.92 / cell.height)
            new_size = (max(1, round(cell.width * scale)), max(1, round(cell.height * scale)))
            cell = cell.resize(new_size, Image.LANCZOS)
            ox = col * CELL + (CELL - new_size[0]) // 2
            oy = row * CELL + (CELL - new_size[1])
            sheet.paste(cell, (ox, oy), cell)

    DST.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(DST)
    print("saved:", DST, sheet.size)


if __name__ == "__main__":
    main()
