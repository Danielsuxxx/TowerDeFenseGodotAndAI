"""Build a placeholder 8x4x96 terrain tile sheet matching atlas-map.v1.json semantics.

Placeholder only: flat palette cells with minimal markers, swapped for the
generated atlas once it lands. Cell layout follows resources/assets/atlas-map.v1.json.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(r"C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense")
DST = ROOT / "assets" / "generated" / "runtime" / "atlas" / "terrain_tiles.png"
CELL, COLS, ROWS = 96, 8, 4

PALETTE = {
    "0:0": "#26343b", "1:0": "#2a3a3d", "2:0": "#2d3a42", "3:0": "#222e35",
    "4:0": "#3a4a52", "5:0": "#3a4a52", "6:0": "#241d21", "7:0": "#1c2a30",
    "0:1": "#3d5249", "1:1": "#2a4358", "2:1": "#20363b", "3:1": "#3a2f45",
    "4:1": "#26343b", "5:1": "#26343b", "6:1": "#26343b", "7:1": "#26343b",
    "0:2": "#14242e", "1:2": "#1c2a30", "2:2": "#26343b", "3:2": "#26343b",
    "4:2": "#26343b", "5:2": "#26343b", "6:2": "#26343b", "7:2": "#26343b",
    "0:3": "#26343b", "1:3": "#2a3a3d", "2:3": "#2d3a42", "3:3": "#222e35",
    "4:3": "#3a4a52", "5:3": "#3a4a52", "6:3": "#241d21", "7:3": "#1c2a30",
}


def hex_rgb(value: str) -> tuple:
    value = value.lstrip("#")
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def main() -> None:
    sheet = Image.new("RGBA", (COLS * CELL, ROWS * CELL), (0, 0, 0, 0))
    draw = ImageDraw.Draw(sheet)
    for row in range(ROWS):
        for col in range(COLS):
            key = f"{col}:{row}"
            x0, y0 = col * CELL, row * CELL
            draw.rectangle([x0, y0, x0 + CELL - 1, y0 + CELL - 1], fill=hex_rgb(PALETTE[key]) + (255,))
            cx, cy = x0 + CELL // 2, y0 + CELL // 2
            if key == "4:0":  # route_h arrow right
                draw.polygon([(cx - 14, cy - 8), (cx + 2, cy - 8), (cx + 2, cy - 16), (cx + 16, cy), (cx + 2, cy + 16), (cx + 2, cy + 8), (cx - 14, cy + 8)], fill=(159, 200, 205, 200))
            elif key == "5:0":  # route_v arrow down
                draw.polygon([(cx - 8, cy - 14), (cx + 8, cy - 14), (cx + 8, cy + 2), (cx + 16, cy + 2), (cx, cy + 16), (cx - 16, cy + 2), (cx - 8, cy + 2)], fill=(159, 200, 205, 200))
            elif key == "6:0":  # blocked X
                draw.line([cx - 18, cy - 18, cx + 18, cy + 18], fill=(150, 96, 106, 220), width=5)
                draw.line([cx + 18, cy - 18, cx - 18, cy + 18], fill=(150, 96, 106, 220), width=5)
            elif key == "0:1":  # ground slot brass frame
                draw.rectangle([x0 + 8, y0 + 8, x0 + CELL - 9, y0 + CELL - 9], outline=(207, 177, 121, 230), width=3)
            elif key == "1:1":  # highground slot frame + ticks
                draw.rectangle([x0 + 8, y0 + 8, x0 + CELL - 9, y0 + CELL - 9], outline=(116, 171, 192, 230), width=3)
                draw.line([x0 + 14, y0 + 20, x0 + CELL - 14, y0 + 20], fill=(116, 171, 192, 160), width=2)
            elif key == "3:1":  # ingress portal swirl
                draw.ellipse([cx - 16, cy - 16, cx + 16, cy + 16], outline=(190, 150, 210, 220), width=4)
            elif key == "2:1":  # anchor ring
                draw.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], outline=(105, 217, 220, 220), width=4)
            elif key == "0:2":  # water foam line
                draw.line([x0 + 6, cy, x0 + CELL - 6, cy], fill=(150, 190, 200, 160), width=2)
    DST.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(DST)
    print("saved:", DST, sheet.size)


if __name__ == "__main__":
    main()
