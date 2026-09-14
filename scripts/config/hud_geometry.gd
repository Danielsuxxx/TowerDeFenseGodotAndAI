extends RefCounted
class_name HudGeometry

## HUD geometry authority shared by presentation and input services. Keeping these
## rectangles below config prevents service code from depending on the UI layer.

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

const MARGIN := 20.0
const GAP := 8.0
const ACTION_ROW_Y := 70.0
const ACTION_HEIGHT := 34.0
const CARD_GAP := 14.0

static func view_size() -> Vector2:
	return BattlefieldLayout.VIEW_SIZE

static func header_rect() -> Rect2:
	return Rect2(MARGIN, 16.0, view_size().x - MARGIN * 2.0, 46.0)

static func action_rect(action_id: String) -> Rect2:
	var y := ACTION_ROW_Y
	match action_id:
		"primary":
			return Rect2(MARGIN, y, 180.0, ACTION_HEIGHT)
		"promote":
			return Rect2(MARGIN + 188.0, y, 180.0, ACTION_HEIGHT)
		"sell":
			return Rect2(MARGIN + 376.0, y, 140.0, ACTION_HEIGHT)
		"suppress":
			return Rect2(MARGIN + 524.0, y, 150.0, ACTION_HEIGHT)
		"restart":
			return Rect2(view_size().x - MARGIN - 116.0, y, 116.0, ACTION_HEIGHT)
	return Rect2()

static func side_column_rect() -> Rect2:
	var board := BattlefieldLayout.board_rect()
	var x := board.end.x + 24.0
	return Rect2(x, ACTION_ROW_Y, view_size().x - MARGIN - x, board.end.y - ACTION_ROW_Y)

static func wave_panel_rect() -> Rect2:
	var column := side_column_rect()
	return Rect2(column.position, Vector2(column.size.x, 118.0))

static func message_rect() -> Rect2:
	var column := side_column_rect()
	return Rect2(column.position + Vector2(0.0, 128.0), Vector2(column.size.x, 62.0))

static func detail_rect() -> Rect2:
	var column := side_column_rect()
	return Rect2(column.position + Vector2(0.0, 200.0), Vector2(column.size.x, column.size.y - 200.0))

static func hand_rect() -> Rect2:
	var board := BattlefieldLayout.board_rect()
	var y := board.end.y + GAP
	return Rect2(MARGIN, y, view_size().x - MARGIN * 2.0, view_size().y - MARGIN - y)

static func card_rect(index: int) -> Rect2:
	var hand := hand_rect()
	return Rect2(hand.position + Vector2(12.0 + index * (BattlefieldLayout.CARD_SIZE.x + CARD_GAP), 8.0), BattlefieldLayout.CARD_SIZE)

static func hand_capacity(view_width: float = -1.0) -> int:
	var hand := hand_rect()
	return int(floor((hand.size.x - 24.0 + CARD_GAP) / (BattlefieldLayout.CARD_SIZE.x + CARD_GAP)))

static func result_panel_rect() -> Rect2:
	return Rect2(view_size() * 0.5 - Vector2(270.0, 100.0), Vector2(540.0, 200.0))

static func result_button_rect(kind: String) -> Rect2:
	var panel := result_panel_rect()
	var y := panel.end.y + 18.0
	match kind:
		"retry":
			return Rect2(panel.position.x + 70.0, y, 170.0, 42.0)
		"select":
			return Rect2(panel.end.x - 240.0, y, 170.0, 42.0)
	return Rect2()

static func board_safe_rect() -> Rect2:
	return BattlefieldLayout.board_rect()

static func core_interaction_rect() -> Rect2:
	return board_safe_rect().merge(hand_rect())
