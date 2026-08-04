class_name UnitSpriteLibrary
extends RefCounted

## Maps card ids to accepted battlefield sprite sheets.
## Sheets are 8 columns x 4 rows of 96px cells.
## Row order: 0=down, 1=left, 2=right, 3=up.

const CELL_SIZE := Vector2(96, 96)
const COLUMNS := 8
const ROWS := 4

const SHEET_PATHS := {
	"CARD_SAILOR_S9": "res://assets/generated/runtime/units/sailor_battlefield_sheet.png",
	"CARD_MINDREADER_S9": "res://assets/generated/runtime/units/spectator_battlefield_sheet.png",
	"CARD_HUNTER_S9": "res://assets/generated/runtime/units/hunter_battlefield_sheet.png",
	"CARD_JUDGE_S9": "res://assets/generated/runtime/units/arbiter_battlefield_sheet.png",
	"CARD_DIVINER_S9": "res://assets/generated/runtime/units/seer_battlefield_sheet.png"
}

const ROW_DOWN := 0
const ROW_LEFT := 1
const ROW_RIGHT := 2
const ROW_UP := 3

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
	# 绕过 CompressedTexture2D 在 CanvasLayer 上的渲染异常：直接 Image->ImageTexture
	var path := String(PORTRAIT_PATHS[card_id])
	var img := Image.load_from_file(path)
	if img == null:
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
	if not SHEET_PATHS.has(card_id):
		return null
	return load_sheet(String(SHEET_PATHS[card_id]))

static func load_sheet(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

static func frame_region(row: int, column: int) -> Rect2:
	var clamped_row: int = clampi(row, 0, ROWS - 1)
	var clamped_column: int = clampi(column, 0, COLUMNS - 1)
	return Rect2(Vector2(clamped_column, clamped_row) * CELL_SIZE, CELL_SIZE)

static func row_for_facing(facing: String) -> int:
	return ROW_LEFT if facing == "left" else ROW_RIGHT

static func row_for_heading(heading: Vector2) -> int:
	if heading == Vector2.ZERO:
		return ROW_DOWN
	if absf(heading.x) >= absf(heading.y):
		return ROW_RIGHT if heading.x > 0.0 else ROW_LEFT
	return ROW_DOWN if heading.y > 0.0 else ROW_UP

static func idle_column() -> int:
	return 0

static func attack_column() -> int:
	return 2
