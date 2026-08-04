extends RefCounted
class_name HudLayout

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

const HEADER_RECT := Rect2(20, 18, 1240, 44)
const ACTION_PRIMARY_RECT := Rect2(28, 76, 174, 32)
const ACTION_PROMOTE_RECT := Rect2(214, 76, 174, 32)
const ACTION_SELL_RECT := Rect2(400, 76, 132, 32)
const ACTION_SUPPRESS_RECT := Rect2(544, 76, 144, 32)
const ACTION_RESTART_RECT := Rect2(1128, 76, 112, 32)
const WAVE_PANEL_RECT := Rect2(548, 114, 564, 54)
const MESSAGE_RECT := Rect2(20, 114, 512, 18)
const HAND_RECT := Rect2(20, 592, 1240, 116)

static func action_rect(action_id: String) -> Rect2:
	match action_id:
		"primary":
			return ACTION_PRIMARY_RECT
		"promote":
			return ACTION_PROMOTE_RECT
		"sell":
			return ACTION_SELL_RECT
		"suppress":
			return ACTION_SUPPRESS_RECT
		"restart":
			return ACTION_RESTART_RECT
	return Rect2()

static func board_safe_rect() -> Rect2:
	var board := BattlefieldLayout.board_rect()
	var top_limit := maxf(WAVE_PANEL_RECT.end.y, MESSAGE_RECT.end.y) + 8.0
	var safe_position := Vector2(board.position.x, maxf(board.position.y, top_limit))
	return Rect2(safe_position, Vector2(board.size.x, board.end.y - safe_position.y))

static func core_interaction_rect() -> Rect2:
	return board_safe_rect().merge(HAND_RECT)
