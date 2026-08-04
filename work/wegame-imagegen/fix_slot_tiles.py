"""修复 AI 图集中部署台瓦片内部的"假棋盘格"：
保留外圈黄铜边框，内部填为带轻微径向渐变的深色石面，并叠加细颗粒噪点，
让底座看起来是"刻画石板"而不是透明底棋盘。
"""
import random
from PIL import Image, ImageDraw, ImageFilter

ATLAS = "assets/generated/runtime/atlas/terrain_tiles.png"
CELL = 96
SLOT_CELLS = [(1, 0), (2, 0), (3, 0)]  # slot_ground / slot_highground / slot_weave
BORDER = 14  # 保留边框厚度

img = Image.open(ATLAS).convert("RGBA")
rng = random.Random(20260805)

for cx, cy in SLOT_CELLS:
    ox, oy = cx * CELL, cy * CELL
    tile = img.crop((ox, oy, ox + CELL, oy + CELL))
    # 采样边框色用于内圈过渡
    border_samples = [tile.getpixel((BORDER - 2, y)) for y in range(BORDER, CELL - BORDER, 8)]
    avg = tuple(sum(c[i] for c in border_samples) // len(border_samples) for i in range(3))
    inner = Image.new("RGBA", (CELL - BORDER * 2, CELL - BORDER * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(inner)
    w = CELL - BORDER * 2
    for y in range(w):
        for x in range(w):
            # 径向微亮中心 + 噪点
            dx, dy = x - w / 2, y - w / 2
            dist = (dx * dx + dy * dy) ** 0.5 / (w / 2)
            base = 0.16 - dist * 0.05 + rng.uniform(-0.012, 0.012)
            r = int(avg[0] * base * 2.2 + 10)
            g = int(avg[1] * base * 2.4 + 14)
            b = int(avg[2] * base * 2.6 + 18)
            d.point((x, y), (min(r, 90), min(g, 100), min(b, 110), 255))
    inner = inner.filter(ImageFilter.GaussianBlur(0.6))
    tile.paste(inner, (BORDER, BORDER))
    # 中心刻一个淡色菱形印记，呼应"部署位"语义
    d2 = ImageDraw.Draw(tile)
    cx0, cy0 = CELL // 2, CELL // 2
    mark = [(cx0, cy0 - 10), (cx0 + 10, cy0), (cx0, cy0 + 10), (cx0 - 10, cy0)]
    d2.polygon(mark, outline=(avg[0] // 2 + 40, avg[1] // 2 + 36, avg[2] // 2 + 30, 110))
    img.paste(tile, (ox, oy))

img.save(ATLAS)
print("slot tiles de-checkered:", SLOT_CELLS)
