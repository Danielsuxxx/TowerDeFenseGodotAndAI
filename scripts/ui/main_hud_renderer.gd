extends RefCounted
class_name MainHudRenderer

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const HudLayout = preload("res://scripts/ui/hud_layout.gd")
const MainUiText = preload("res://scripts/ui/main_ui_text.gd")
const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")

func draw(host: Node2D, state: Dictionary) -> void:
	var session: GameSession = state["session"]
	var font: Font = state["font"]
	var brass: Color = state["brass"]
	var brass_dark: Color = state["brass_dark"]
	var parchment: Color = state["parchment"]
	var spirit: Color = state["spirit"]
	var warning: Color = state["warning"]
	_draw_header(host, session, font, brass, parchment, spirit)
	_draw_actions(host, session, font, brass, spirit, bool(state["can_suppress"]), int(state["suppress_cost"]))
	_draw_wave_status(host, session, font, warning, state)
	_draw_message(host, session, font, state)
	_draw_detail(host, font, state)
	_draw_hand(host, session, font, brass, brass_dark, parchment, spirit)
	if session.phase == GameSession.VICTORY or session.phase == GameSession.DEFEAT:
		_draw_result(host, session, font, spirit)

func _panel(host: Node2D, rect: Rect2) -> void:
	host.draw_rect(rect.grow(2), Color("#0a1016"))
	host.draw_rect(rect, Color("#1a272d"))
	host.draw_rect(rect.grow(-2), Color("#20313a"))

func _draw_header(host: Node2D, session: GameSession, font: Font, brass: Color, parchment: Color, spirit: Color) -> void:
	var header := HudLayout.header_rect()
	host.draw_rect(header.grow(2), Color("#0b131a"))
	host.draw_rect(header, parchment)
	host.draw_line(Vector2(header.position.x, header.end.y), Vector2(header.end.x, header.end.y), brass, 2.0, false)
	host.draw_string(font, header.position + Vector2(20, 30), "失控序列", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#e8d39b"))
	host.draw_string(font, header.position + Vector2(298, 29), "%s | %s" % [MainUiText.phase_label(session.phase), MainUiText.phase_hint(session.phase)], HORIZONTAL_ALIGNMENT_LEFT, 590, 16, Color("#9eb2b7"))
	host.draw_string(font, header.position + Vector2(900, 29), "波次 %d/%d" % [session.wave, GameSession.WAVE_DEFINITIONS.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#d7c99f"))
	host.draw_string(font, header.position + Vector2(1020, 30), "灵性 %03d" % session.current_spirit, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, spirit)

func _draw_actions(host: Node2D, session: GameSession, font: Font, brass: Color, spirit: Color, can_suppress: bool, suppress_cost: int) -> void:
	var can_primary := session.phase in [GameSession.PREPARE, GameSession.WAVE_CLEAR, GameSession.VICTORY, GameSession.DEFEAT]
	var has_selection := not session.selected_slot_id.is_empty()
	var can_promote := session.phase == GameSession.PREPARE and has_selection
	var can_sell := session.phase in [GameSession.PREPARE, GameSession.COMBAT] and has_selection
	_draw_action(host, font, brass, spirit, "primary", MainUiText.primary_action_label(session.phase), can_primary)
	_draw_action(host, font, brass, spirit, "promote", MainUiText.action_label("promote"), can_promote)
	_draw_action(host, font, brass, spirit, "sell", MainUiText.action_label("sell"), can_sell)
	_draw_action(host, font, brass, spirit, "suppress", MainUiText.suppress_action_label(suppress_cost), can_suppress)
	_draw_action(host, font, brass, spirit, "restart", MainUiText.action_label("restart"), true)

func _draw_action(host: Node2D, font: Font, brass: Color, spirit: Color, action_id: String, label: String, enabled: bool) -> void:
	var rect := HudLayout.action_rect(action_id)
	var fill := Color("#29444a") if enabled else Color("#1b292e")
	var edge := spirit if enabled and action_id == "primary" else (brass if enabled else Color("#435156"))
	host.draw_rect(rect.grow(2), Color("#0a1016"))
	host.draw_rect(rect, edge)
	host.draw_rect(rect.grow(-3), fill)
	host.draw_string(font, rect.position + Vector2(12, 23), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 24, 16, Color("#edf3dd") if enabled else Color("#77898d"))

func _draw_wave_status(host: Node2D, session: GameSession, font: Font, warning: Color, state: Dictionary) -> void:
	var panel := HudLayout.wave_panel_rect()
	var width := panel.size.x - 32.0
	if session.wave <= 0:
		# 备战第 1 夜：面板不空着，展示地图名与首波预告
		_panel(host, panel)
		host.draw_string(font, panel.position + Vector2(16, 24), BattlefieldLayout.active_map_name(), HORIZONTAL_ALIGNMENT_LEFT, width, 16, Color("#e8d39b"))
		if state.has("next_wave_preview") and not Dictionary(state["next_wave_preview"]).is_empty():
			var preview: Dictionary = state["next_wave_preview"]
			host.draw_string(font, panel.position + Vector2(16, 50), MainUiText.wave_preview_title(preview), HORIZONTAL_ALIGNMENT_LEFT, width, 13, Color("#d5dfce"))
			host.draw_string(font, panel.position + Vector2(16, 74), MainUiText.wave_preview_body(preview), HORIZONTAL_ALIGNMENT_LEFT, width, 12, Color("#9ebfc2"))
			host.draw_string(font, panel.position + Vector2(16, 98), MainUiText.wave_preview_hint(preview), HORIZONTAL_ALIGNMENT_LEFT, width, 12, Color("#8fae9f"))
		return
	_panel(host, panel)
	if session.phase == GameSession.COMBAT:
		var intro_age := float(state["combat_intro_age"])
		var intro_text: String = "来袭倒计时 %.1f 秒" % intro_age if intro_age > 0.0 else String(state["focus_text"])
		host.draw_string(font, panel.position + Vector2(16, 22), intro_text, HORIZONTAL_ALIGNMENT_LEFT, width, 14, Color("#e8d39b"))
		host.draw_string(font, panel.position + Vector2(16, 44), "现身 %d/%d  在场 %d" % [int(state["wave_spawned"]), int(state["wave_total"]), int(state["alive"])], HORIZONTAL_ALIGNMENT_LEFT, width, 14, Color("#d5dfce"))
		host.draw_string(font, panel.position + Vector2(16, 66), String(state.get("combat_pressure_text", "")), HORIZONTAL_ALIGNMENT_LEFT, width, 13, Color("#9ebfc2"))
		host.draw_string(font, panel.position + Vector2(16, 88), "击杀 %d  漏怪 %d  镇压 %d  锚点 %d/%d" % [int(state["wave_killed"]), int(state["wave_leaked"]), int(state["wave_suppressed"]), session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY], HORIZONTAL_ALIGNMENT_LEFT, width, 13, Color("#c8d5d0"))
		_draw_wave_bar(host, panel, warning, state)
	elif state.has("next_wave_preview") and not Dictionary(state["next_wave_preview"]).is_empty():
		var preview: Dictionary = state["next_wave_preview"]
		host.draw_string(font, panel.position + Vector2(16, 24), MainUiText.wave_preview_title(preview), HORIZONTAL_ALIGNMENT_LEFT, width, 15, Color("#e8d39b"))
		host.draw_string(font, panel.position + Vector2(16, 50), MainUiText.wave_preview_body(preview), HORIZONTAL_ALIGNMENT_LEFT, width, 13, Color("#d5dfce"))
		host.draw_string(font, panel.position + Vector2(16, 74), MainUiText.wave_preview_hint(preview), HORIZONTAL_ALIGNMENT_LEFT, width, 12, Color("#9ebfc2"))
		host.draw_string(font, panel.position + Vector2(16, 98), String(state.get("combat_tactical_hint", "")), HORIZONTAL_ALIGNMENT_LEFT, width, 12, Color("#8fae9f"))
	elif not String(state["last_wave_summary"]).is_empty():
		host.draw_string(font, panel.position + Vector2(16, 26), "波次结算", HORIZONTAL_ALIGNMENT_LEFT, width, 15, Color("#e8d39b"))
		host.draw_string(font, panel.position + Vector2(16, 54), String(state["last_wave_summary"]), HORIZONTAL_ALIGNMENT_LEFT, width, 13, Color("#d5dfce"))

func _draw_wave_bar(host: Node2D, panel: Rect2, warning: Color, state: Dictionary) -> void:
	var bar := Rect2(panel.position + Vector2(16, 100), Vector2(panel.size.x - 32.0, 10))
	host.draw_rect(bar, Color("#10181d"))
	var total := int(state["wave_total"])
	if total <= 0:
		return
	var width := bar.size.x / float(total)
	host.draw_rect(Rect2(bar.position, Vector2(width * int(state["wave_spawned"]), bar.size.y)), Color(0.34, 0.57, 0.60, 0.38))
	host.draw_rect(Rect2(bar.position, Vector2(width * int(state["wave_killed"]), bar.size.y)), Color("#d5c291"))
	host.draw_rect(Rect2(bar.position + Vector2(width * int(state["wave_killed"]), 0), Vector2(width * int(state["wave_suppressed"]), bar.size.y)), Color("#75d6ce"))
	host.draw_rect(Rect2(bar.position + Vector2(width * (int(state["wave_killed"]) + int(state["wave_suppressed"])), 0), Vector2(width * int(state["wave_leaked"]), bar.size.y)), warning)

func _draw_message(host: Node2D, session: GameSession, font: Font, state: Dictionary) -> void:
	var message_payload: Dictionary = state.get("message_payload", {})
	# Selection detail already has a dedicated panel below.  Repeating it here
	# creates two identical cards and wastes the most valuable HUD column.
	if String(message_payload.get("source", "")) == "selection":
		return
	var message := String(message_payload.get("text", "")).strip_edges()
	if message.is_empty():
		return
	var message_color: Color = Color(message_payload.get("color", Color("#a9c4c3")))
	var panel := HudLayout.message_rect()
	_panel(host, panel)
	var width := panel.size.x - 20.0
	var chars_per_line := int(width / 13.0)
	var line1 := message.substr(0, chars_per_line)
	var line2 := message.substr(chars_per_line, chars_per_line)
	host.draw_string(font, panel.position + Vector2(10, 24), line1, HORIZONTAL_ALIGNMENT_LEFT, width, 13, message_color)
	if not line2.is_empty():
		host.draw_string(font, panel.position + Vector2(10, 46), line2, HORIZONTAL_ALIGNMENT_LEFT, width, 13, message_color)

func _draw_detail(host: Node2D, font: Font, state: Dictionary) -> void:
	var detail := String(state.get("selection_detail", "")).strip_edges()
	var advice: Dictionary = state.get("prepare_advice", {})
	var advice_title := String(advice.get("title", ""))
	var advice_body := String(advice.get("body", ""))
	var default_prompt := detail in [MainUiText.hud_default_prepare_prompt(), MainUiText.hud_default_combat_prompt()]
	if default_prompt:
		detail = ""
	var panel := HudLayout.detail_rect()
	_panel(host, panel)
	var width := panel.size.x - 20.0
	var y := panel.position.y + 24.0
	if not detail.is_empty():
		for line in detail.split("\n"):
			host.draw_string(font, Vector2(panel.position.x + 10, y), line, HORIZONTAL_ALIGNMENT_LEFT, width, 13, Color("#d5dfce"))
			y += 20.0
		y += 6.0
	if not advice_title.is_empty():
		host.draw_string(font, Vector2(panel.position.x + 10, y), advice_title, HORIZONTAL_ALIGNMENT_LEFT, width, 14, Color("#e8d39b"))
		y += 22.0
		var chars_per_line := int(width / 13.0)
		var rest := advice_body
		while not rest.is_empty() and y < panel.end.y - 14.0:
			var line := rest.substr(0, chars_per_line)
			rest = rest.substr(chars_per_line)
			host.draw_string(font, Vector2(panel.position.x + 10, y), line, HORIZONTAL_ALIGNMENT_LEFT, width, 12, Color("#9ebfc2"))
			y += 18.0
	elif detail.is_empty():
		_draw_battlefield_legend(host, font, panel, state)

func _draw_battlefield_legend(host: Node2D, font: Font, panel: Rect2, state: Dictionary) -> void:
	var x := panel.position.x + 16.0
	var width := panel.size.x - 32.0
	host.draw_string(font, Vector2(x, panel.position.y + 28), "战场观测", HORIZONTAL_ALIGNMENT_LEFT, width, 15, Color("#e8d39b"))
	host.draw_string(font, Vector2(x, panel.position.y + 52), String(state.get("combat_pressure_text", "等待压力读数")), HORIZONTAL_ALIGNMENT_LEFT, width, 13, Color("#9ebfc2"))
	var rows := [
		{"y": 88.0, "label": "敌方 · 尖角脚标", "kind": "enemy"},
		{"y": 120.0, "label": "我方 · 灵性弧标", "kind": "ally"},
		{"y": 152.0, "label": "集火 · 金色锁环", "kind": "focus"}
	]
	for row in rows:
		var cy := panel.position.y + float(row["y"])
		match String(row["kind"]):
			"enemy":
				host.draw_colored_polygon(PackedVector2Array([Vector2(x, cy), Vector2(x + 9, cy + 5), Vector2(x + 18, cy), Vector2(x + 9, cy - 3)]), Color(0.76, 0.28, 0.34, 0.78))
			"ally":
				host.draw_arc(Vector2(x + 9, cy), 9.0, PI, TAU, 12, Color("#69d9dc"), 2.0, true)
			"focus":
				host.draw_arc(Vector2(x + 9, cy), 8.0, 0.0, TAU, 16, Color("#f2d78b"), 2.0, true)
		host.draw_string(font, Vector2(x + 30, cy + 5), String(row["label"]), HORIZONTAL_ALIGNMENT_LEFT, width - 30.0, 12, Color("#c7d5cf"))
	host.draw_string(font, Vector2(x, panel.end.y - 24), "点击敌人锁定威胁；再次部署时格位指引会自动亮起。", HORIZONTAL_ALIGNMENT_LEFT, width, 11, Color("#78989a"))

func _draw_hand(host: Node2D, session: GameSession, font: Font, brass: Color, brass_dark: Color, parchment: Color, spirit: Color) -> void:
	var hand := HudLayout.hand_rect()
	host.draw_rect(hand.grow(2), Color("#0b131a"))
	host.draw_rect(hand, parchment)
	host.draw_line(Vector2(hand.position.x, hand.position.y), Vector2(hand.end.x, hand.position.y), brass, 2.0, false)
	host.draw_string(font, hand.position + Vector2(hand.size.x - 420, 24), "锚点 %d/%d" % [session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY], HORIZONTAL_ALIGNMENT_RIGHT, 180, 15, Color("#c8b886"))
	host.draw_string(font, hand.position + Vector2(hand.size.x - 220, 24), "手牌 %d/5" % session.hand.size(), HORIZONTAL_ALIGNMENT_RIGHT, 180, 15, Color("#c8b886"))
	if session.hand.is_empty():
		host.draw_string(font, hand.position + Vector2(24, 48), "所有非凡者均已进入战场", HORIZONTAL_ALIGNMENT_LEFT, 360, 13, Color("#78989a"))
	for index in range(session.hand.size()):
		_draw_card(host, session, font, brass_dark, spirit, index, session.hand[index])

func _draw_card(host: Node2D, session: GameSession, font: Font, brass_dark: Color, spirit: Color, index: int, card: Dictionary) -> void:
	var rect := HudLayout.card_rect(index)
	var selected := String(card["id"]) == session.selected_card_id
	var edge := spirit if selected else brass_dark
	var card_color: Color = card["color"]
	host.draw_rect(rect.grow(3), Color("#0a1016"))
	host.draw_rect(rect, edge)
	host.draw_rect(rect.grow(-4), Color("#1b2a31"))
	var portrait_rect := Rect2(rect.position + Vector2(8, 8), Vector2(42, 52))
	var portrait := UnitSpriteLibrary.portrait_for_card(String(card["id"]))
	if portrait != null:
		host.draw_texture_rect(portrait, portrait_rect, false)
	else:
		host.draw_rect(portrait_rect, card_color.darkened(0.20))
		host.draw_circle(portrait_rect.get_center() + Vector2(0, -9), 15, card_color)
		host.draw_rect(Rect2(portrait_rect.get_center() + Vector2(-13, 3), Vector2(26, 22)), card_color.darkened(0.25))
	host.draw_string(font, rect.position + Vector2(58, 24), String(card["name"]), HORIZONTAL_ALIGNMENT_LEFT, 122, 18, Color("#e6dcc0"))
	host.draw_string(font, rect.position + Vector2(58, 43), "%s | %s" % [MainUiText.pathway_label(card), MainUiText.sequence_label(card)], HORIZONTAL_ALIGNMENT_LEFT, 122, 12, Color("#9db3b2"))
	host.draw_string(font, rect.position + Vector2(58, 60), "%d灵性 · %s" % [int(card.get("deploy_cost", 30)), MainUiText.combat_role_hint(card)], HORIZONTAL_ALIGNMENT_LEFT, 124, 11, spirit)
	if selected:
		host.draw_string(font, rect.position + Vector2(10, 64), "已选", HORIZONTAL_ALIGNMENT_LEFT, 42, 10, Color("#e4f4d0"))

func _draw_result(host: Node2D, session: GameSession, font: Font, spirit: Color) -> void:
	var victory := session.phase == GameSession.VICTORY
	var panel := HudLayout.result_panel_rect()
	host.draw_rect(Rect2(Vector2.ZERO, BattlefieldLayout.VIEW_SIZE), Color(0.02, 0.04, 0.06, 0.60))
	host.draw_rect(panel.grow(5), Color("#080d12"))
	host.draw_rect(panel, Color("#203239"))
	host.draw_string(font, panel.position + Vector2(40, 56), MainUiText.result_title(victory), HORIZONTAL_ALIGNMENT_CENTER, 460, 28, Color("#e8d39b") if victory else Color("#f0b7bd"))
	host.draw_string(font, panel.position + Vector2(40, 94), MainUiText.result_subtitle(victory), HORIZONTAL_ALIGNMENT_CENTER, 460, 17, Color("#c8d5d0"))
	if victory:
		var stars := 1
		if session.anchor_integrity >= 10:
			stars = 3
		elif session.anchor_integrity >= 6:
			stars = 2
		var star_text := ""
		for s in range(3):
			star_text += "★" if s < stars else "☆"
		host.draw_string(font, panel.position + Vector2(40, 130), star_text, HORIZONTAL_ALIGNMENT_CENTER, 460, 30, Color("#e8d39b"))
		host.draw_string(font, panel.position + Vector2(40, 168), "锚点完整度：%d / %d" % [session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY], HORIZONTAL_ALIGNMENT_CENTER, 460, 16, spirit)
	else:
		host.draw_string(font, panel.position + Vector2(40, 135), "锚点完整度：%d / %d" % [session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY], HORIZONTAL_ALIGNMENT_CENTER, 460, 17, spirit)
	_draw_result_button(host, font, "retry", "再打一次", spirit)
	_draw_result_button(host, font, "select", "守夜档案", spirit)

func _draw_result_button(host: Node2D, font: Font, kind: String, label: String, spirit: Color) -> void:
	var rect := HudLayout.result_button_rect(kind)
	host.draw_rect(rect.grow(2), Color("#0a1016"))
	host.draw_rect(rect, spirit if kind == "retry" else Color("#c59a51"))
	host.draw_rect(rect.grow(-3), Color("#29444a"))
	host.draw_string(font, rect.position + Vector2(12, 27), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 24, 17, Color("#edf3dd"))
