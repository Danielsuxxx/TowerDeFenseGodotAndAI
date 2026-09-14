class_name MainInputRouter
extends RefCounted

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const HudGeometry = preload("res://scripts/config/hud_geometry.gd")

static func action_at(point: Vector2) -> String:
	for action_id in ["primary", "promote", "sell", "suppress", "restart"]:
		if HudGeometry.action_rect(action_id).has_point(point):
			return action_id
	return ""

static func card_at(point: Vector2, hand_size: int) -> int:
	for index in range(hand_size):
		if card_rect(index).has_point(point):
			return index
	return -1

static func card_rect(index: int) -> Rect2:
	return HudGeometry.card_rect(index)

static func slot_at(point: Vector2, slots: Array[Dictionary], slot_size: Vector2) -> String:
	for slot in slots:
		var rect := Rect2(Vector2(slot["center"]) - slot_size * 0.5, slot_size)
		if rect.has_point(point):
			return String(slot["id"])
	return ""

static func key_command(keycode: Key, has_selected_slot: bool) -> Dictionary:
	match keycode:
		KEY_SPACE:
			return {"type": "action", "id": "primary"}
		KEY_U:
			if has_selected_slot:
				return {"type": "action", "id": "promote"}
		KEY_S:
			if has_selected_slot:
				return {"type": "action", "id": "sell"}
		KEY_T:
			return {"type": "action", "id": "suppress"}
		KEY_R:
			return {"type": "action", "id": "restart"}
		KEY_F1:
			return {"type": "toggle_calibration"}
	return {}
