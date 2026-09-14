class_name MainHudStateBuilder
extends RefCounted

## Presentation-state assembler for the main HUD. The runtime coordinator owns
## gameplay state; this UI adapter decides how that state is summarized for draw.

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const PrepareAdvisorService = preload("res://scripts/services/prepare_advisor_service.gd")
const MainUiText = preload("res://scripts/ui/main_ui_text.gd")

static func build(host) -> Dictionary:
	var focus_text := MainUiText.focus_text_none() if host.focused_enemy == null or not is_instance_valid(host.focused_enemy) else MainUiText.focus_text_enemy(host.focused_enemy.enemy_id)
	var next_wave_preview: Dictionary = host.session.next_wave_preview()
	return {
		"session": host.session,
		"font": host.ui_font,
		"brass": host.brass,
		"brass_dark": host.brass_dark,
		"parchment": host.parchment,
		"spirit": host.spirit,
		"warning": host.warning,
		"feedback": host.feedback,
		"feedback_color": host.feedback_color,
		"feedback_age": host.feedback_age,
		"combat_intro_age": host.combat_state.combat_intro_age,
		"focus_text": focus_text,
		"wave_total": host.combat_state.wave_total_enemies,
		"wave_spawned": host.combat_state.wave_spawned_enemies,
		"wave_killed": host.combat_state.wave_killed_enemies,
		"wave_leaked": host.combat_state.wave_leaked_enemies,
		"wave_suppressed": host.combat_state.wave_suppressed_enemies,
		"alive": host.get_node("World/RuntimeEnemies").get_child_count(),
		"combat_pressure_text": combat_pressure_text(host),
		"combat_tactical_hint": combat_tactical_hint(host),
		"last_wave_summary": host.combat_state.last_wave_summary,
		"next_wave_preview": next_wave_preview,
		"prepare_advice": PrepareAdvisorService.build_advice(host.session, host.slots, next_wave_preview),
		"can_suppress": host._can_suppress_focused_madness(),
		"suppress_cost": host.session.suppression_cost(),
		"selection_detail": selection_detail_text(host),
		"message_payload": hud_message_payload(host)
	}

static func selection_detail_text(host) -> String:
	if not host.session.selected_card_id.is_empty():
		var card: Dictionary = host.session.selected_card()
		if not card.is_empty():
			return MainUiText.hud_card_brief(card)
	if not host.session.selected_slot_id.is_empty() and host.session.slot_occupants.has(host.session.selected_slot_id):
		var unit: Dictionary = host.session.slot_occupants[host.session.selected_slot_id]
		var preview: Dictionary = host.session.promotion_preview(host.session.selected_slot_id)
		return MainUiText.hud_unit_brief(unit, preview)
	if host.session.phase == GameSessionScript.COMBAT:
		if host.focused_enemy != null and is_instance_valid(host.focused_enemy):
			return MainUiText.hud_focus_brief(host.focused_enemy.enemy_id, host.focused_enemy.route_pressure_label)
		return "Suppress costs %d spirit." % host.session.suppression_cost() if host._can_suppress_focused_madness() else MainUiText.hud_default_combat_prompt()
	return MainUiText.hud_default_prepare_prompt()

static func hud_message_payload(host) -> Dictionary:
	if host.feedback_age > 0.0 and not host.feedback.strip_edges().is_empty():
		return {"text": host.feedback.strip_edges(), "color": host.feedback_color, "source": "feedback"}
	# Selection owns the detail panel; this strip stays available for tactical context.
	if host.session.phase in [GameSessionScript.PREPARE, GameSessionScript.WAVE_CLEAR]:
		var prepare_advice: Dictionary = PrepareAdvisorService.build_advice(host.session, host.slots, host.session.next_wave_preview())
		if not prepare_advice.is_empty():
			return {"text": MainUiText.hud_prepare_advice(prepare_advice), "color": Color("#c7d9d2"), "source": "prepare_advice"}
	if host.session.phase == GameSessionScript.COMBAT:
		var combat_hint := combat_tactical_hint(host).strip_edges()
		if not combat_hint.is_empty():
			return {"text": combat_hint, "color": Color("#a9c4c3"), "source": "combat_hint"}
	if not host.session.event_log.is_empty():
		return {"text": String(host.session.event_log[0]).strip_edges(), "color": Color("#a9c4c3"), "source": "event"}
	return {
		"text": MainUiText.hud_default_combat_prompt() if host.session.phase == GameSessionScript.COMBAT else MainUiText.hud_default_prepare_prompt(),
		"color": Color("#a9c4c3"),
		"source": "default"
	}

static func selection_detail_is_default_prompt(selection_detail: String) -> bool:
	return selection_detail == MainUiText.hud_default_prepare_prompt() or selection_detail == MainUiText.hud_default_combat_prompt()

static func combat_pressure_text(host) -> String:
	var pressure_counts: Dictionary = {}
	for child in host.get_node("World/RuntimeEnemies").get_children():
		if not (child is TowerDefenseEnemy):
			continue
		var enemy: TowerDefenseEnemy = child
		var label := String(enemy.route_pressure_label)
		if label.is_empty():
			continue
		pressure_counts[label] = int(pressure_counts.get(label, 0)) + 1
	if pressure_counts.is_empty():
		return MainUiText.combat_pressure_text(String(host.session.next_wave_preview().get("route_label", "")), 0)
	var best_label := ""
	var best_count := -1
	for label_variant in pressure_counts.keys():
		var label := String(label_variant)
		var count := int(pressure_counts[label_variant])
		if count > best_count:
			best_count = count
			best_label = label
	return MainUiText.combat_pressure_text(best_label, best_count)

static func combat_tactical_hint(host) -> String:
	if host.session.phase != GameSessionScript.COMBAT:
		return ""
	var intent_title := String(host.combat_state.current_wave_intent_title)
	var intent_hint := String(host.combat_state.current_wave_intent_hint)
	var pressure_text := combat_pressure_text(host)
	if intent_title.is_empty() and intent_hint.is_empty():
		return pressure_text
	if intent_hint.is_empty():
		return "%s | %s" % [intent_title, pressure_text]
	return "%s | %s | %s" % [intent_title, intent_hint, pressure_text]
