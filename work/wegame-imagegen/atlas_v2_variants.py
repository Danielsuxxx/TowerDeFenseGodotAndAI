"""图集 v2：修复误改的地面变体 + 派生路线/禁行变体，扩展到 8x5。
语义契约同步更新到 atlas-map.v1.json（atlas-map v1.1）。
"""
import random
from PIL import Image, ImageEnhance, ImageDraw

ATLAS = "assets/generated/runtime/atlas/terrain_tiles.png"
CELL = 96
rng = random.Random(20260805)

img = Image.open(ATLAS).convert("RGB")
# 扩展到 8x5（底部加一行）
v2 = Image.new("RGB", (CELL * 8, CELL * 5), (20, 28, 34))
v2.paste(img, (0, 0))


def cell(x, y):
    return img.crop((x * CELL, y * CELL, (x + 1) * CELL, (y + 1) * CELL))


def put(c, x, y):
    v2.paste(c, (x * CELL, y * CELL))


# 1) 恢复被误改成"部署台"的地面变体（row3 保存着完好的原版）
put(cell(1, 3), 1, 0)  # ground_b 苔痕
put(cell(2, 3), 2, 0)  # ground_c 细裂纹
put(cell(3, 3), 3, 0)  # ground_d 暗湿

# 2) 清理 row3 的复制地形行，改造为变体行
# (4,3)/(5,3) 保留为 route_h_b / route_v_b（轻微明度扰动以区别于 row0）
def jitter(c, seed, bright=0.94, noise=6):
    r = random.Random(seed)
    c = ImageEnhance.Brightness(c).enhance(bright)
    px = c.load()
    for _ in range(900):
        x, y = r.randrange(CELL), r.randrange(CELL)
        p = px[x, y]
        d = r.randint(-noise, noise)
        px[x, y] = tuple(max(0, min(255, v + d)) for v in p)
    return c

put(jitter(cell(4, 0), 11), 4, 3)   # route_h_b
put(jitter(cell(5, 0), 12), 5, 3)   # route_v_b
put(cell(6, 0).transpose(Image.FLIP_LEFT_RIGHT), 6, 3)  # blocked_rock_b 镜像裂纹
put(jitter(cell(7, 0), 13, bright=1.06), 7, 3)          # blocked_mist_b

# 3) row4 全部放派生变体
put(cell(4, 0).transpose(Image.FLIP_LEFT_RIGHT), 0, 4)  # route_h_c
put(cell(5, 0).transpose(Image.FLIP_LEFT_RIGHT), 1, 4)  # route_v_c
rock_dark = ImageEnhance.Brightness(cell(6, 0)).enhance(0.82)
put(rock_dark, 2, 4)                                    # blocked_rock_c 暗色
rock_glow = ImageEnhance.Brightness(cell(6, 0).transpose(Image.FLIP_TOP_BOTTOM), 3, 4) if False else cell(6, 0).transpose(Image.FLIP_TOP_BOTTOM)
put(rock_glow, 3, 4)                                    # blocked_rock_d 翻转
put(cell(7, 0).transpose(Image.FLIP_LEFT_RIGHT), 4, 4)  # blocked_mist_c
put(jitter(cell(0, 0), 14, bright=0.9), 5, 4)           # ground_e 暗色补充
put(jitter(cell(1, 3), 15, bright=1.08), 6, 4)          # ground_f 亮苔
put(jitter(cell(2, 3), 16, bright=0.95), 7, 4)          # ground_g

v2.save(ATLAS)
print("atlas v2 written: 8x5, grounds restored, variants added")
