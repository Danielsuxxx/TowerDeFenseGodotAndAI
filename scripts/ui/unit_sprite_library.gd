class_name UnitSpriteLibrary
extends RefCounted

## Maps cardids to accepted battlefield sprite sheets.
## Sheets are 8 columns x 4 rows of 96px cells.
## Row order: 0=down, 1=left, 2=right, 3=up.

const CELL_SIZE := Vector2(96, 96)
const COLUMNS := 8
const ROWS := 4

const SHEET_PATHS := {
	"CARD_SAILOR_S9": "res://assets/generated/runtime/units/sailor_battlefield_sheet.png"
}

const ROW_DOWN := 0
const ROW_LEFT := 1
const ROW_RIGHT := 2
const ROW_UP := 3

static func sheet_for_card(card_id: String) -> Texture2D:
	if not SHEET_PATHS.has(card_id):
		return null
	var path := String(SHEET_PATHS[card_id])
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

static func frame_region(row: int, column: int) -> Rect2:
	var clamped_row: int = clampi(row, 0, ROWS - 1)
	var clamped_column: int = clampi(column, 0, COLUMNS - 1)
	return Rect2(Vector2(clamped_column, clamped_row) * CELL_SIZE, CELL_SIZE)

static func row_for_facing(facing: String) -> int:
	return ROW_LEFT if facing == "left" else ROW_RIGHT

static func idle_column() -> int:
	return 0

static func attack_column() -> int:
	return 2
