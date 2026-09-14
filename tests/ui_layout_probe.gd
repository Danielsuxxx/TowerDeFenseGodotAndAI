extends SceneTree

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const HudLayout = preload("res://scripts/ui/hud_layout.gd")
const MainInputRouter = preload("res://scripts/services/main_input_router.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _assert_no_intersection(a: Rect2, b: Rect2, label: String) -> void:
	if a.intersects(b):
		_fail("UI_LAYOUT_FAIL: %s overlap detected: %s vs %s" % [label, a, b])

func _init() -> void:
	# 输入命中与定位注册表必须同源，杜绝"画在这、点在那"。
	for action_id in ["primary", "promote", "sell", "suppress", "restart"]:
		var hud_rect := HudLayout.action_rect(action_id)
		if hud_rect == Rect2():
			_fail("UI_LAYOUT_FAIL: action rect missing for %s." % action_id)
			return
		var sample := hud_rect.get_center()
		if MainInputRouter.action_at(sample) != action_id:
			_fail("UI_LAYOUT_FAIL: input hit-test disagrees with layout for %s." % action_id)
			return
	for index in range(5):
		if MainInputRouter.card_rect(index) != HudLayout.card_rect(index):
			_fail("UI_LAYOUT_FAIL: card rect drifted at index %d." % index)
			return
		var card_rect := HudLayout.card_rect(index)
		if not HudLayout.hand_rect().encloses(card_rect):
			_fail("UI_LAYOUT_FAIL: card %d escapes the hand panel: %s." % [index, card_rect])
			return
		if not Rect2(Vector2.ZERO, BattlefieldLayout.VIEW_SIZE).encloses(card_rect):
			_fail("UI_LAYOUT_FAIL: card %d escapes the viewport: %s." % [index, card_rect])
			return

	var board := BattlefieldLayout.board_rect()
	# 所有 HUD 区域都必须避开棋盘本体——瓦片层是世界节点，压不住也不该压。
	_assert_no_intersection(HudLayout.header_rect(), board, "header and board")
	_assert_no_intersection(HudLayout.wave_panel_rect(), board, "wave panel and board")
	_assert_no_intersection(HudLayout.message_rect(), board, "message strip and board")
	_assert_no_intersection(HudLayout.detail_rect(), board, "detail panel and board")
	_assert_no_intersection(HudLayout.hand_rect(), board, "hand area and board")
	for action_id in ["primary", "promote", "sell", "suppress", "restart"]:
		_assert_no_intersection(HudLayout.action_rect(action_id), board, "action %s and board" % action_id)

	# HUD 区域之间也不能互相重叠。
	_assert_no_intersection(HudLayout.wave_panel_rect(), HudLayout.message_rect(), "wave panel and message")
	_assert_no_intersection(HudLayout.message_rect(), HudLayout.detail_rect(), "message and detail")
	_assert_no_intersection(HudLayout.wave_panel_rect(), HudLayout.hand_rect(), "wave panel and hand")
	_assert_no_intersection(HudLayout.detail_rect(), HudLayout.hand_rect(), "detail and hand")

	# 手牌容量必须装得下整副手牌。
	if HudLayout.hand_capacity() < 5:
		_fail("UI_LAYOUT_FAIL: hand area cannot fit 5 cards.")
		return

	print("UI_LAYOUT_PASS: HUD registry keeps panels clear of the board and input hit-testing in sync.")
	quit(0)
