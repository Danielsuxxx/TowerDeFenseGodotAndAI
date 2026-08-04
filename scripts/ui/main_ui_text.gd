extends RefCounted
class_name MainUiText

static func phase_label(phase: Variant) -> String:
	match phase:
		GameSession.PREPARE:
			return "Prepare"
		GameSession.COMBAT:
			return "Combat"
		GameSession.WAVE_CLEAR:
			return "Resolve"
		GameSession.VICTORY:
			return "Victory"
		GameSession.DEFEAT:
			return "Defeat"
	return str(phase)

static func phase_hint(phase: Variant) -> String:
	match phase:
		GameSession.PREPARE:
			return "Deploy and prepare the next line."
		GameSession.COMBAT:
			return "Focus key threats and hold the anchor."
		GameSession.WAVE_CLEAR:
			return "Reform before the next breach."
		GameSession.VICTORY:
			return "All four waves cleared."
		GameSession.DEFEAT:
			return "The anchor has fallen."
	return ""

static func primary_action_label(phase: Variant) -> String:
	match phase:
		GameSession.PREPARE:
			return "Start Wave"
		GameSession.WAVE_CLEAR:
			return "Continue"
		GameSession.VICTORY, GameSession.DEFEAT:
			return "Restart"
	return "Act"

static func action_label(action_id: String) -> String:
	match action_id:
		"promote":
			return "Promote"
		"sell":
			return "Sell"
		"suppress":
			return "Suppress 20"
		"restart":
			return "Restart"
	return action_id

static func suppress_action_label(cost: int) -> String:
	return "Suppress %d" % cost

static func feedback_need_unit_for_promote() -> String:
	return "Select a deployed unit before promoting."

static func feedback_need_unit_for_sell() -> String:
	return "Select a deployed unit before selling."

static func feedback_cannot_suppress() -> String:
	return "No valid madness target, or not enough spirit."

static func suppress_popup() -> String:
	return "Suppress"

static func spawn_popup() -> String:
	return "Spawn"

static func restart_feedback() -> String:
	return "Session restarted. Deploy again and begin the next wave."

static func wave_start_feedback(wave: int) -> String:
	return "Wave %d has begun. Enemies are approaching the anchor." % wave

static func wave_start_intent_feedback(wave: int, intent_title: String, intent_hint: String) -> String:
	if intent_title.is_empty() and intent_hint.is_empty():
		return wave_start_feedback(wave)
	if intent_hint.is_empty():
		return "Wave %d begins: %s." % [wave, intent_title]
	return "Wave %d begins: %s. %s" % [wave, intent_title, intent_hint]

static func focus_feedback(enemy_id: String) -> String:
	return "Focus target locked: %s. Nearby units will prioritize it." % enemy_id

static func card_selected_feedback(card_name: String) -> String:
	return "Selected %s. Click an empty slot to deploy it." % card_name

static func hud_default_prepare_prompt() -> String:
	return "Select a card, then click an empty slot."

static func hud_default_combat_prompt() -> String:
	return "Click an enemy to focus fire."

static func hud_card_brief(card: Dictionary) -> String:
	return "Card: %s | %s | Deploy 30 | %s" % [String(card.get("name", "")), pathway_label(card), role_summary(card)]

static func hud_unit_brief(unit: Dictionary, preview: Dictionary) -> String:
	var detail := "Unit: %s | %s %s" % [String(unit.get("name", "")), pathway_label(unit), sequence_label(unit)]
	if not preview.is_empty():
		detail += " | Promote %d | Risk %d%%" % [int(preview.get("cost", 0)), int(round(float(preview.get("rate", 0.0)) * 100.0))]
	return detail

static func hud_focus_brief(enemy_id: String, pressure_label: String) -> String:
	if pressure_label.is_empty():
		return "Focus: %s" % enemy_id
	return "Focus: %s | %s" % [enemy_id, pressure_label]

static func hud_prepare_advice(advice: Dictionary) -> String:
	var title := String(advice.get("title", "")).strip_edges()
	var body := String(advice.get("body", "")).strip_edges()
	if title.is_empty():
		return compact_hud_message(body, 78)
	if body.is_empty():
		return compact_hud_message(title, 78)
	return compact_hud_message("%s: %s" % [title, body], 78)

static func compact_hud_message(text: String, max_chars: int = 78) -> String:
	var cleaned := text.replace("\n", " ").strip_edges()
	while cleaned.find("  ") >= 0:
		cleaned = cleaned.replace("  ", " ")
	if cleaned.length() <= max_chars:
		return cleaned
	return "%s…" % cleaned.substr(0, max_chars - 1).rstrip(" ,.;:|")

static func madness_spawn_feedback(unit_name: String) -> String:
	return "%s lost control and became a madness enemy heading for the anchor." % unit_name

static func madness_spawn_popup(pathway_label: String) -> String:
	return "%s reversed" % pathway_label

static func promotion_feedback(from_name: String, to_name: String, risk_percent: int) -> String:
	return "%s advanced to %s. Madness risk was %d%%." % [from_name, to_name, risk_percent]

static func promotion_popup(to_name: String) -> String:
	return "Advance: %s" % to_name

static func madness_promotion_feedback(from_name: String, to_name: String, risk_percent: int) -> String:
	return "%s reached for %s and lost control at %d%% risk." % [from_name, to_name, risk_percent]

static func spirit_popup(reward: int) -> String:
	return "+%d spirit" % reward

static func anchor_damage_popup() -> String:
	return "-1 anchor"

static func anchor_hit_feedback(intent_title: String) -> String:
	if intent_title.is_empty():
		return "The anchor was hit. The current line is leaking."
	return "The anchor was hit during %s. The current line is leaking." % intent_title

static func anchor_label() -> String:
	return "Reality Anchor"

static func focus_marker() -> String:
	return "Focused"

static func wave_summary(wave: int, killed: int, leaked: int, suppressed: int, spirit_gained: int, clear_reward: int) -> String:
	if suppressed > 0:
		return "Wave %d resolved: defeated %d, leaked %d, suppressed %d, spirit +%d, clear +%d." % [wave, killed, leaked, suppressed, spirit_gained, clear_reward]
	return "Wave %d resolved: defeated %d, leaked %d, spirit +%d, clear +%d." % [wave, killed, leaked, spirit_gained, clear_reward]

static func wave_preview_title(preview: Dictionary) -> String:
	return "Next Wave %d | %d threats | %s" % [int(preview.get("wave", 0)), int(preview.get("total", 0)), String(preview.get("route_label", "Pressure"))]

static func wave_preview_body(preview: Dictionary) -> String:
	var intent_title := String(preview.get("intent_title", ""))
	var headline := String(preview.get("headline", ""))
	if intent_title.is_empty():
		return headline
	return "%s | %s" % [intent_title, headline]

static func wave_preview_hint(preview: Dictionary) -> String:
	var intent_hint := String(preview.get("intent_hint", ""))
	var pressure_hint := String(preview.get("pressure_hint", ""))
	if intent_hint.is_empty():
		return pressure_hint
	if pressure_hint.is_empty():
		return intent_hint
	return "%s %s" % [intent_hint, pressure_hint]

static func prepare_advice_title(advice: Dictionary) -> String:
	return String(advice.get("title", ""))

static func prepare_advice_body(advice: Dictionary) -> String:
	return String(advice.get("body", ""))

static func defeat_summary(wave: int, killed: int, leaked: int) -> String:
	return "Wave %d failed: defeated %d, leaked %d, the anchor shattered." % [wave, killed, leaked]

static func focus_text_none() -> String:
	return "No focus target selected"

static func focus_text_enemy(enemy_id: String) -> String:
	return "Focus target: %s" % enemy_id

static func combat_pressure_text(pressure_label: String, alive: int) -> String:
	if pressure_label.is_empty():
		return "Pressure reading unavailable"
	return "Pressure: %s | Active %d" % [pressure_label, alive]

static func role_summary(card: Dictionary) -> String:
	return String(card.get("role_text", ""))

static func pathway_label(card: Dictionary) -> String:
	return String(card.get("pathway_label", card.get("pathway", "")))

static func sequence_label(card: Dictionary) -> String:
	return "S%d" % int(card.get("sequence", 9))

static func pathway_glyph(card: Dictionary) -> String:
	match String(card.get("pathway", "")):
		"tyrant":
			return "Storm"
		"visionary":
			return "Mind"
		"red_priest":
			return "War"
		"justiciar":
			return "Law"
		"fool":
			return "Fate"
	return ""

static func result_title(victory: bool) -> String:
	return "Victory" if victory else "Defeat"

static func result_subtitle(victory: bool) -> String:
	return "The four-wave defense held." if victory else "The anchor was destroyed."
