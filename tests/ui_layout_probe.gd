extends SceneTree

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const HudLayout = preload("res://scripts/ui/hud_layout.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _assert_no_intersection(a: Rect2, b: Rect2, label: String) -> void:
	if a.intersects(b):
		_fail("UI_LAYOUT_FAIL: %s overlap detected: %s vs %s" % [label, a, b])

func _init() -> void:
	for action_id in ["primary", "promote", "sell", "suppress", "restart"]:
		var battlefield_action := BattlefieldLayout.action_rect(action_id)
		var hud_action := HudLayout.action_rect(action_id)
		if battlefield_action != hud_action:
			_fail("UI_LAYOUT_FAIL: action rect sync drifted for %s." % action_id)
			return

	_assert_no_intersection(HudLayout.MESSAGE_RECT, HudLayout.board_safe_rect(), "message strip and board safe area")
	_assert_no_intersection(HudLayout.MESSAGE_RECT, HudLayout.HAND_RECT, "message strip and hand area")
	_assert_no_intersection(HudLayout.WAVE_PANEL_RECT, HudLayout.HAND_RECT, "wave panel and hand area")
	_assert_no_intersection(HudLayout.MESSAGE_RECT, HudLayout.WAVE_PANEL_RECT, "message strip and wave panel")

	var header_band := Rect2(HudLayout.HEADER_RECT.position, Vector2(HudLayout.HEADER_RECT.size.x, HudLayout.ACTION_PRIMARY_RECT.end.y - HudLayout.HEADER_RECT.position.y + 6.0))
	_assert_no_intersection(header_band, HudLayout.board_safe_rect(), "header/action band and board safe area")

	print("UI_LAYOUT_PASS: HUD layout keeps the core interaction space clear and synced.")
	quit(0)
