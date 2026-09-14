"""Convert the generated 4x5 checkerboard preview into a runtime RGBA VFX atlas.

The source generator painted a neutral checkerboard instead of real alpha.  This
processor removes only the low-chroma checker colors, preserves bright white cores,
normalizes every source cell into a square runtime cell, and records no gameplay
assumptions.  Runtime order is columns=animation frames, rows=pathways.
"""

from pathlib import Path

from PIL import Image


SOURCE = Path("work/imagegen/raw/pathway_skill_fx_atlas_source.png")
OUTPUT = Path("assets/generated/runtime/fx/pathway_skill_fx_atlas.png")
SOURCE_COLUMNS = 4
SOURCE_ROWS = 5
CELL_SIZE = 256
SAFE_PADDING = 8


def _checker_alpha(r: int, g: int, b: int) -> int:
    """Return alpha while protecting saturated effects and white magic cores."""
    high = max(r, g, b)
    low = min(r, g, b)
    chroma = high - low
    luminance = (r + g + b) / 3.0
    if luminance >= 249.0 or luminance <= 214.0 or chroma >= 18:
        return 255
    nearest_checker = min(abs(luminance - 230.0), abs(luminance - 242.0))
    if chroma <= 8 and nearest_checker <= 7.0:
        return 0
    strength = max(chroma / 18.0, nearest_checker / 13.0)
    return max(0, min(255, round(strength * 255.0)))


def _make_transparent(frame: Image.Image) -> Image.Image:
    rgba = frame.convert("RGBA")
    pixels = rgba.load()
    for y in range(rgba.height):
        for x in range(rgba.width):
            r, g, b, _ = pixels[x, y]
            alpha = _checker_alpha(r, g, b)
            pixels[x, y] = (r, g, b, alpha)
    return rgba


def _fit_cell(frame: Image.Image) -> Image.Image:
    target = Image.new("RGBA", (CELL_SIZE, CELL_SIZE), (0, 0, 0, 0))
    max_extent = CELL_SIZE - SAFE_PADDING * 2
    scale = min(max_extent / frame.width, max_extent / frame.height)
    size = (max(1, round(frame.width * scale)), max(1, round(frame.height * scale)))
    resized = frame.resize(size, Image.Resampling.LANCZOS)
    target.alpha_composite(resized, ((CELL_SIZE - size[0]) // 2, (CELL_SIZE - size[1]) // 2))
    return target


def process() -> None:
    source = Image.open(SOURCE).convert("RGB")
    atlas = Image.new(
        "RGBA", (SOURCE_COLUMNS * CELL_SIZE, SOURCE_ROWS * CELL_SIZE), (0, 0, 0, 0)
    )
    for row in range(SOURCE_ROWS):
        top = round(row * source.height / SOURCE_ROWS)
        bottom = round((row + 1) * source.height / SOURCE_ROWS)
        for column in range(SOURCE_COLUMNS):
            left = round(column * source.width / SOURCE_COLUMNS)
            right = round((column + 1) * source.width / SOURCE_COLUMNS)
            frame = source.crop((left, top, right, bottom))
            runtime_cell = _fit_cell(_make_transparent(frame))
            atlas.alpha_composite(runtime_cell, (column * CELL_SIZE, row * CELL_SIZE))
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    atlas.save(OUTPUT)
    print(f"FX_ATLAS_OK: {OUTPUT} {atlas.width}x{atlas.height} RGBA")


if __name__ == "__main__":
    process()
