"""重处理所有精灵表：主色匹配法去假棋盘格/白底。
原理：AI 把"透明"画成灰白棋盘格或白底。棋盘格同色块仅对角相邻，
洪水填充无法渗透整块；改为统计边框主色（最多3种），全局把接近主色的
像素置透明。角色用色与背景主色距离远，不受误伤。
输出 8列x4行 @96px，与 UnitSpriteLibrary 契约一致。
"""
import sys
from collections import Counter
from pathlib import Path
from PIL import Image

SRC_GRID = (8, 4)
CELL_OUT = 96
THRESH = 45
DOMINANT_COLORS = 3


def border_dominant_colors(frame, ring=3):
    w, h = frame.size
    px = frame.load()
    colors = []
    for x in range(w):
        for k in range(ring):
            colors.append(px[x, k][:3])
            colors.append(px[x, h - 1 - k][:3])
    for y in range(h):
        for k in range(ring):
            colors.append(px[k, y][:3])
            colors.append(px[w - 1 - k, y][:3])
    # 粗量化到 16 级，找主导色
    quant = Counter(((c[0] // 16 * 16, c[1] // 16 * 16, c[2] // 16 * 16) for c in colors))
    dominant = []
    for q, _count in quant.most_common(DOMINANT_COLORS):
        # 用该量化桶内的均值作为代表色
        members = [c for c in colors if (c[0] // 16 * 16, c[1] // 16 * 16, c[2] // 16 * 16) == q]
        avg = tuple(sum(m[i] for m in members) // len(members) for i in range(3))
        dominant.append(avg)
    return dominant


def near(c1, c2, thresh):
    return abs(c1[0] - c2[0]) <= thresh and abs(c1[1] - c2[1]) <= thresh and abs(c1[2] - c2[2]) <= thresh


def background_mask(frame, dominant):
    """8-连通 BFS：从边框出发，只把与主色相近且连通的区域判为背景。
    棋盘格同色块对角相邻，8-连通才能渗透；角色皮肤被深色描边挡住，不会误伤。"""
    w, h = frame.size
    px = frame.load()

    def is_bg(x, y):
        p = px[x, y][:3]
        # 背景必须接近主色且自身接近中性色（灰/白）。
        # 暖色皮肤 R>>B，被这道闸挡住，不会再被渗色链吃掉。
        if max(p) - min(p) > 30:
            return False
        for dom in dominant:
            if near(p, dom, THRESH):
                return True
        return False

    mask = [[False] * w for _ in range(h)]
    from collections import deque
    queue = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_bg(x, y) and not mask[y][x]:
                mask[y][x] = True
                queue.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if is_bg(x, y) and not mask[y][x]:
                mask[y][x] = True
                queue.append((x, y))
    while queue:
        x, y = queue.popleft()
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and not mask[ny][nx] and is_bg(nx, ny):
                    mask[ny][nx] = True
                    queue.append((nx, ny))
    return mask


def process(src: Path, dst: Path) -> None:
    img = Image.open(src).convert("RGB")
    cols, rows = SRC_GRID
    cw, ch = img.width // cols, img.height // rows
    out = Image.new("RGBA", (cols * CELL_OUT, rows * CELL_OUT), (0, 0, 0, 0))
    for r in range(rows):
        for c in range(cols):
            frame = img.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch)).convert("RGB")
            dominant = border_dominant_colors(frame)
            mask = background_mask(frame, dominant)
            rgba = frame.convert("RGBA")
            px = rgba.load()
            for y in range(rgba.size[1]):
                for x in range(rgba.size[0]):
                    if mask[y][x]:
                        px[x, y] = (0, 0, 0, 0)
            frame_small = normalize_frame(rgba)
            out.paste(frame_small, (c * CELL_OUT, r * CELL_OUT), frame_small)
    dst.parent.mkdir(parents=True, exist_ok=True)
    out.save(dst)
    print(f"processed {src.name} -> {dst}")


def normalize_frame(rgba):
    """按 alpha 包围盒裁出角色，统一缩放到帧高 78%，脚贴底居中。
    消除 AI 出图时角色大小不一的问题，所有单位/敌人在游戏里体量一致。"""
    bbox = rgba.getbbox()
    if bbox is None:
        return Image.new("RGBA", (CELL_OUT, CELL_OUT), (0, 0, 0, 0))
    char = rgba.crop(bbox)
    target_h = int(CELL_OUT * 0.78)
    scale = target_h / char.height
    target_w = int(char.width * scale)
    max_w = int(CELL_OUT * 0.92)
    if target_w > max_w:
        scale = max_w / char.width
        target_w = max_w
        target_h = int(char.height * scale)
    char = char.resize((target_w, target_h), Image.LANCZOS)
    frame = Image.new("RGBA", (CELL_OUT, CELL_OUT), (0, 0, 0, 0))
    x = (CELL_OUT - target_w) // 2
    y = CELL_OUT - 4 - target_h
    frame.paste(char, (x, y), char)
    return frame


if __name__ == "__main__":
    jobs = [
        ("work/wegame-imagegen/sailor_battlefield_raw.png", "assets/generated/runtime/units/sailor_battlefield_sheet.png"),
        ("work/wegame-imagegen/raw/unit_spectator.png", "assets/generated/runtime/units/spectator_battlefield_sheet.png"),
        ("work/wegame-imagegen/raw/unit_hunter.png", "assets/generated/runtime/units/hunter_battlefield_sheet.png"),
        ("work/wegame-imagegen/raw/unit_arbiter.png", "assets/generated/runtime/units/arbiter_battlefield_sheet.png"),
        ("work/wegame-imagegen/raw/unit_seer.png", "assets/generated/runtime/units/seer_battlefield_sheet.png"),
        ("work/wegame-imagegen/raw/enemy_fog_zombie.png", "assets/generated/runtime/enemies/fog_zombie_sheet.png"),
        ("work/wegame-imagegen/raw/enemy_mirror_wraith.png", "assets/generated/runtime/enemies/mirror_wraith_sheet.png"),
        ("work/wegame-imagegen/raw/enemy_iron_abomination.png", "assets/generated/runtime/enemies/iron_abomination_sheet.png"),
        ("work/wegame-imagegen/raw/enemy_corruption_preacher.png", "assets/generated/runtime/enemies/corruption_preacher_sheet.png"),
        ("work/wegame-imagegen/raw/enemy_ritual_berserker.png", "assets/generated/runtime/enemies/ritual_berserker_sheet.png"),
        ("work/wegame-imagegen/raw/enemy_madness_unit.png", "assets/generated/runtime/enemies/madness_unit_sheet.png"),
    ]
    for src, dst in jobs:
        process(Path(src), Path(dst))
