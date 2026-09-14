class_name UnitSpriteLibrary
extends RefCounted

## Maps card ids to battlefield sprite sheets.
## Legacy sheets are 8 columns x 4 rows; authored sheets are 8x8.
## Authored row order follows the eight-sector constants below.

const CELL_SIZE := Vector2(96, 96)
const COLUMNS := 8
const ROWS := 4
const EIGHT_DIRECTION_ROWS := 8

const SHEET_PATHS := {
	"CARD_SAILOR_S9": "res://assets/generated/runtime/units/sailor_battlefield_sheet.png",
	"CARD_MINDREADER_S9": "res://assets/generated/runtime/units/spectator_battlefield_sheet.png",
	"CARD_HUNTER_S9": "res://assets/generated/runtime/units/hunter_battlefield_sheet.png",
	"CARD_JUDGE_S9": "res://assets/generated/runtime/units/arbiter_battlefield_sheet.png",
	"CARD_DIVINER_S9": "res://assets/generated/runtime/units/seer_battlefield_sheet.png"
}

const EIGHT_DIRECTION_SHEET_PATHS := {
	"CARD_SAILOR_S9": "res://assets/generated/runtime/units_8dir/sailor_battlefield_8dir_sheet.png",
	"CARD_MINDREADER_S9": "res://assets/generated/runtime/units_8dir/spectator_battlefield_8dir_sheet.png",
	"CARD_HUNTER_S9": "res://assets/generated/runtime/units_8dir/hunter_battlefield_8dir_sheet.png",
	"CARD_JUDGE_S9": "res://assets/generated/runtime/units_8dir/arbiter_battlefield_8dir_sheet.png",
	"CARD_DIVINER_S9": "res://assets/generated/runtime/units_8dir/seer_battlefield_8dir_sheet.png"
}

const ROW_DOWN := 0
const ROW_LEFT := 1
const ROW_RIGHT := 2
const ROW_UP := 3

const SECTOR_RIGHT := 0
const SECTOR_DOWN_RIGHT := 1
const SECTOR_DOWN := 2
const SECTOR_DOWN_LEFT := 3
const SECTOR_LEFT := 4
const SECTOR_UP_LEFT := 5
const SECTOR_UP := 6
const SECTOR_UP_RIGHT := 7

const ENEMY_SHEET_PATHS := {
	"fog_zombie": "res://assets/generated/runtime/enemies/fog_zombie_sheet.png",
	"mirror_wraith": "res://assets/generated/runtime/enemies/mirror_wraith_sheet.png",
	"iron_abomination": "res://assets/generated/runtime/enemies/iron_abomination_sheet.png",
	"corruption_preacher": "res://assets/generated/runtime/enemies/corruption_preacher_sheet.png",
	"ritual_berserker": "res://assets/generated/runtime/enemies/ritual_berserker_sheet.png"
}

const MADNESS_SHEET := "res://assets/generated/runtime/enemies/madness_unit_sheet.png"

const PORTRAIT_PATHS := {
	"CARD_SAILOR_S9": "res://assets/generated/runtime/portraits/sailor_portrait.png",
	"CARD_MINDREADER_S9": "res://assets/generated/runtime/portraits/spectator_portrait.png",
	"CARD_HUNTER_S9": "res://assets/generated/runtime/portraits/hunter_portrait.png",
	"CARD_JUDGE_S9": "res://assets/generated/runtime/portraits/arbiter_portrait.png",
	"CARD_DIVINER_S9": "res://assets/generated/runtime/portraits/seer_portrait.png"
}

static var _portrait_cache := {}

static func portrait_for_card(card_id: String) -> Texture2D:
	if not PORTRAIT_PATHS.has(card_id):
		return null
	if _portrait_cache.has(card_id):
		return _portrait_cache[card_id]
	# 先通过导入资源加载，确保导出包会收录 PNG；再转成 ImageTexture，保留
	# CanvasLayer + Compatibility 渲染器下的白纹理规避方案。
	var path := String(PORTRAIT_PATHS[card_id])
	var imported := load(path) as Texture2D
	if imported == null:
		return null
	var img := imported.get_image()
	if img == null or img.is_empty():
		return null
	var tex := ImageTexture.create_from_image(img)
	_portrait_cache[card_id] = tex
	return tex

static func sheet_for_enemy(enemy_id: String) -> Texture2D:
	if enemy_id.begins_with("madness_"):
		return load_sheet(MADNESS_SHEET)
	if not ENEMY_SHEET_PATHS.has(enemy_id):
		return null
	return load_sheet(String(ENEMY_SHEET_PATHS[enemy_id]))

static func sheet_for_card(card_id: String) -> Texture2D:
	if EIGHT_DIRECTION_SHEET_PATHS.has(card_id):
		var authored_path := String(EIGHT_DIRECTION_SHEET_PATHS[card_id])
		var authored_sheet := load_sheet(authored_path)
		if authored_sheet != null and sheet_uses_authored_directions(authored_sheet):
			return authored_sheet
	if not SHEET_PATHS.has(card_id):
		return null
	return load_sheet(String(SHEET_PATHS[card_id]))

static func load_sheet(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

static func sheet_uses_authored_directions(texture: Texture2D) -> bool:
	return texture != null and texture.get_width() == COLUMNS * int(CELL_SIZE.x) and texture.get_height() == EIGHT_DIRECTION_ROWS * int(CELL_SIZE.y)

static func frame_region(row: int, column: int, row_count: int = ROWS) -> Rect2:
	var clamped_row: int = clampi(row, 0, row_count - 1)
	var clamped_column: int = clampi(column, 0, COLUMNS - 1)
	return Rect2(Vector2(clamped_column, clamped_row) * CELL_SIZE, CELL_SIZE)

static func row_for_facing(facing: String) -> int:
	return ROW_LEFT if facing == "left" else ROW_RIGHT

static func row_for_heading(heading: Vector2, authored_eight_direction: bool = false) -> int:
	if authored_eight_direction:
		return direction_sector(heading)
	return row_for_sector(direction_sector(heading))

static func direction_sector(heading: Vector2) -> int:
	if heading.length_squared() <= 0.0001:
		return SECTOR_DOWN
	return posmod(int(round(heading.angle() / (PI * 0.25))), 8)

static func row_for_sector(sector: int) -> int:
	match posmod(sector, 8):
		SECTOR_RIGHT, SECTOR_DOWN_RIGHT, SECTOR_UP_RIGHT:
			return ROW_RIGHT
		SECTOR_LEFT, SECTOR_DOWN_LEFT, SECTOR_UP_LEFT:
			return ROW_LEFT
		SECTOR_UP:
			return ROW_UP
	return ROW_DOWN

static func pose_for_heading(heading: Vector2, authored_eight_direction: bool = false) -> Dictionary:
	var normalized := heading.normalized() if heading.length_squared() > 0.0001 else Vector2.DOWN
	var sector := direction_sector(normalized)
	if authored_eight_direction:
		return {
			"sector": sector,
			"row": sector,
			"diagonal_strength": 0.0,
			"lean": 0.0,
			"vertical_bias": 0.0
		}
	var major := maxf(absf(normalized.x), absf(normalized.y))
	var minor := minf(absf(normalized.x), absf(normalized.y))
	var ratio := minor / maxf(0.0001, major)
	var diagonal_strength := clampf((ratio - 0.25) / 0.75, 0.0, 1.0) if sector % 2 == 1 else 0.0
	var lean := 0.035 * diagonal_strength * signf(normalized.x) * signf(normalized.y)
	return {
		"sector": sector,
		"row": row_for_sector(sector),
		"diagonal_strength": diagonal_strength,
		"lean": lean,
		"vertical_bias": normalized.y * 2.0 * diagonal_strength
	}

static func idle_column() -> int:
	return 0

static func attack_column() -> int:
	return 4

static func animation_column(attack_flash: float, visual_time: float, attack_windup: float = 0.0) -> int:
	if attack_flash > 0.80:
		return 4
	if attack_flash > 0.62:
		return 5
	if attack_flash > 0.34:
		return 6
	if attack_flash > 0.08:
		return 7
	if attack_windup > 0.70:
		return 3
	if attack_windup > 0.0:
		return 2
	return int(visual_time * 1.8) % 2
