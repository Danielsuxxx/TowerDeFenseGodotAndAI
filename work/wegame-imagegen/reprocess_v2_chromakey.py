"""v2 精灵表后处理：品红 chroma-key 抠图 + 去溢色 + 归一化。
品红底比假棋盘格可靠得多：颜色单一、与角色色域距离远。
步骤：1) 逐帧品红键控(带容差) 2) 边缘 1px 去溢色(品红残留拉灰) 3) alpha 包围盒归一化。
"""
from pathlib import Path
from PIL import Image

SRC_DIR = Path("work/wegame-imagegen/raw_v2")
CELL_OUT = 96
OUTPUT_GRID = (8, 4)
SOURCE_CELL_INSET = 10

# 品红判定：R 高、B 高、G 低
def is_magenta(r, g, b) -> bool:
    return r > 150 and b > 150 and g < 110 and (r - g) > 80 and (b - g) > 80

def despill(r, g, b):
    # 去溢色：把偏向品红的边缘像素的中和——若 R、B 明显高于 G，把 R、B 压向 G
    if r > g and b > g:
        nr = min(r, g + 40)
        nb = min(b, g + 40)
        return (nr, g, nb)
    return (r, g, b)

def border_key_color(px, w, h, patch=6):
    """四角 patch 的逐通道中位数——格线只跨单边，角色贴边通常只占 1-2 角，
    四角并集中位数对两者都稳健。AI 背景色不固定（品红/粉/淡紫），每帧自适应。"""
    samples = []
    for ox in (2, w - patch - 2):
        for oy in (2, h - patch - 2):
            for y in range(oy, oy + patch):
                for x in range(ox, ox + patch):
                    samples.append(px[x, y][:3])
    rs = sorted(s[0] for s in samples)
    gs = sorted(s[1] for s in samples)
    bs = sorted(s[2] for s in samples)
    mid = len(samples) // 2
    return (rs[mid], gs[mid], bs[mid])

def near_key(p, key, tol=45):
    return abs(p[0] - key[0]) <= tol and abs(p[1] - key[1]) <= tol and abs(p[2] - key[2]) <= tol

def process_frame(frame: Image.Image) -> Image.Image:
    rgba = frame.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()
    key = border_key_color(px, w, h)
    mask = [[near_key(px[x, y][:3], key) for x in range(w)] for y in range(h)]
    for y in range(h):
        for x in range(w):
            if mask[y][x]:
                px[x, y] = (0, 0, 0, 0)
    # 边缘去溢色：与透明区相邻的非透明像素，把偏向键色的残留压向中性
    for y in range(h):
        for x in range(w):
            p = px[x, y]
            if p[3] == 0:
                continue
            edge = False
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and mask[ny][nx]:
                    edge = True
                    break
            if edge:
                r, g, b = despill(p[0], p[1], p[2])
                px[x, y] = (r, g, b, 255)
    # 全局品红系清除：角色色域无品红（提示词强制），钥匙孔/格缝残留一律删除
    for y in range(h):
        for x in range(w):
            p = px[x, y]
            if p[3] == 0:
                continue
            if p[0] > 140 and p[2] > 140 and (p[0] - p[1]) > 60 and (p[2] - p[1]) > 60:
                px[x, y] = (0, 0, 0, 0)
    _erase_edge_touching_components(rgba)
    return _keep_main_components(rgba)


def _erase_edge_touching_components(rgba: Image.Image) -> None:
    """Remove source-grid separators that survive chroma keying.

    Several generated sheets used dark purple grid lines rather than the keyed
    background color. They enter the crop from an edge and can be larger than
    the generic small-component threshold. Characters are prompted and cropped
    with padding, so any component touching the frame edge is separator noise.
    """
    from collections import deque
    w, h = rgba.size
    px = rgba.load()
    visited = [[False] * w for _ in range(h)]
    components: list[tuple[list[tuple[int, int]], bool]] = []
    for sy in range(h):
        for sx in range(w):
            if visited[sy][sx] or px[sx, sy][3] == 0:
                continue
            comp: list[tuple[int, int]] = []
            touches_edge = False
            queue = deque([(sx, sy)])
            visited[sy][sx] = True
            while queue:
                x, y = queue.popleft()
                comp.append((x, y))
                touches_edge = touches_edge or x <= 1 or y <= 1 or x >= w - 2 or y >= h - 2
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx] and px[nx, ny][3] != 0:
                            visited[ny][nx] = True
                            queue.append((nx, ny))
            components.append((comp, touches_edge))
    if not components:
        return
    largest = max(len(comp) for comp, _ in components)
    for comp, touches_edge in components:
        # Never erase the dominant character component even if the generator
        # accidentally placed a shoe or weapon against the source-cell edge.
        if touches_edge and len(comp) < largest:
            for x, y in comp:
                px[x, y] = (0, 0, 0, 0)


def _erase_border_residue(rgba: Image.Image, width: int = 3) -> None:
    """帧最外圈 3px 内残留的品红系杂条（格线间品红缝）直接抹掉。
    角色主体不会只占外圈 3px，安全。"""
    w, h = rgba.size
    px = rgba.load()
    for y in range(h):
        for x in range(w):
            if x >= width and x < w - width and y >= width and y < h - width:
                continue
            p = px[x, y]
            if p[3] == 0:
                continue
            r, g, b = p[0], p[1], p[2]
            if r > 140 and b > 140 and (r - g) > 50 and (b - g) > 50:
                px[x, y] = (0, 0, 0, 0)


def _keep_main_components(rgba: Image.Image) -> Image.Image:
    """只保留最大连通域（角色本体），删掉越界渗进帧内的邻格残片。
    残片特征：面积小、与角色不连通。"""
    w, h = rgba.size
    px = rgba.load()
    visited = [[False] * w for _ in range(h)]
    components: list[list[tuple[int, int]]] = []
    from collections import deque
    for sy in range(h):
        for sx in range(w):
            if visited[sy][sx] or px[sx, sy][3] == 0:
                continue
            comp: list[tuple[int, int]] = []
            queue = deque([(sx, sy)])
            visited[sy][sx] = True
            while queue:
                x, y = queue.popleft()
                comp.append((x, y))
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx] and px[nx, ny][3] != 0:
                            visited[ny][nx] = True
                            queue.append((nx, ny))
            components.append(comp)
    if not components:
        return rgba
    largest = max(len(c) for c in components)
    threshold = max(24, int(largest * 0.06))
    for comp in components:
        if len(comp) < threshold:
            for x, y in comp:
                px[x, y] = (0, 0, 0, 0)
    return rgba

def normalize(rgba: Image.Image) -> Image.Image:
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
    frame.paste(char, ((CELL_OUT - target_w) // 2, CELL_OUT - 4 - target_h), char)
    return frame

def process_sheet(src: Path, dst: Path, source_columns: int) -> None:
    img = Image.open(src).convert("RGB")
    cols, rows = OUTPUT_GRID
    source_rows = rows
    cw = img.width / source_columns
    ch = img.height / source_rows
    out = Image.new("RGBA", (cols * CELL_OUT, rows * CELL_OUT), (0, 0, 0, 0))
    for r in range(rows):
        for c in range(cols):
            # AI 图集分隔线可达 7px，统一 10px 内缩；角色提示词保留了足够安全边距。
            left = round(c * cw) + SOURCE_CELL_INSET
            top = round(r * ch) + SOURCE_CELL_INSET
            right = round((c + 1) * cw) - SOURCE_CELL_INSET
            bottom = round((r + 1) * ch) - SOURCE_CELL_INSET
            frame = img.crop((left, top, right, bottom))
            keyed = process_frame(frame)
            _erase_border_residue(keyed)
            out.paste(normalize(keyed), (c * CELL_OUT, r * CELL_OUT))
    dst.parent.mkdir(parents=True, exist_ok=True)
    out.save(dst)
    print(f"ok {src.name} -> {dst.name}")

JOBS = {
    # Gemini did not consistently obey the requested 8-column source grid.
    # Four unit sheets are 10x4, while Arbiter and all enemies are 8x4.
    # Runtime always consumes the first eight animation columns as an 8x4 atlas.
    "unit_sailor": ("assets/generated/runtime/units/sailor_battlefield_sheet.png", 10),
    "unit_spectator": ("assets/generated/runtime/units/spectator_battlefield_sheet.png", 10),
    "unit_hunter": ("assets/generated/runtime/units/hunter_battlefield_sheet.png", 10),
    "unit_arbiter": ("assets/generated/runtime/units/arbiter_battlefield_sheet.png", 8),
    "unit_seer": ("assets/generated/runtime/units/seer_battlefield_sheet.png", 10),
    "enemy_fog_zombie": ("assets/generated/runtime/enemies/fog_zombie_sheet.png", 8),
    "enemy_mirror_wraith": ("assets/generated/runtime/enemies/mirror_wraith_sheet.png", 8),
    "enemy_iron_abomination": ("assets/generated/runtime/enemies/iron_abomination_sheet.png", 8),
    "enemy_corruption_preacher": ("assets/generated/runtime/enemies/corruption_preacher_sheet.png", 8),
    "enemy_ritual_berserker": ("assets/generated/runtime/enemies/ritual_berserker_sheet.png", 8),
    "enemy_madness_unit": ("assets/generated/runtime/enemies/madness_unit_sheet.png", 8),
}

if __name__ == "__main__":
    import sys
    only = sys.argv[1:] if len(sys.argv) > 1 else list(JOBS.keys())
    for name in only:
        src = SRC_DIR / f"{name}.png"
        if not src.exists():
            print(f"skip {name}: raw missing")
            continue
        destination, source_columns = JOBS[name]
        process_sheet(src, Path(destination), source_columns)
