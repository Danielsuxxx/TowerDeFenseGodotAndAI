class_name GameSession
extends RefCounted

signal changed

const PathwayRoster = preload("res://scripts/config/pathway_roster.gd")
const WavePlanCatalog = preload("res://scripts/config/wave_plan_catalog.gd")
const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const BattlefieldStanceService = preload("res://scripts/services/battlefield_stance_service.gd")
const PromotionRiskService = preload("res://scripts/services/promotion_risk_service.gd")
const WavePreviewService = preload("res://scripts/services/wave_preview_service.gd")

const PREPARE := "PREPARE"
const COMBAT := "COMBAT"
const WAVE_CLEAR := "WAVE_CLEAR"
const VICTORY := "VICTORY"
const DEFEAT := "DEFEAT"

const INITIAL_SPIRIT := 120
const INITIAL_ANCHOR_INTEGRITY := 10
const DEPLOY_COST := 30
const MAX_UNITS := 8
const WAVE_CLEAR_REWARD := 15
const SELL_REFUND_RATIO := 0.5
const SUPPRESSION_COST := 20
const ANCHOR_PRESSURE_PER_DAMAGE := 0.03
const SUPPRESSION_PRESSURE_PER_DAMAGE := 2

const PROMOTION_COSTS = PathwayRoster.PROMOTION_COSTS
const MADNESS_RATES = PathwayRoster.MADNESS_RATES
const CARD_DEFINITIONS: Array[Dictionary] = PathwayRoster.CARD_DEFINITIONS

const WAVE_DEFINITIONS: Array[Dictionary] = WavePlanCatalog.WAVE_DEFINITIONS
var phase: String = PREPARE
var current_spirit: int = INITIAL_SPIRIT
var total_earned: int = INITIAL_SPIRIT
var total_spent: int = 0
var anchor_integrity: int = INITIAL_ANCHOR_INTEGRITY
var wave: int = 0
var hand: Array[Dictionary] = []
var selected_card_id := ""
var selected_slot_id := ""
var slot_occupants: Dictionary = {}
var event_log: Array[String] = []

func _init() -> void:
	reset()

func reset() -> void:
	phase = PREPARE
	current_spirit = INITIAL_SPIRIT
	total_earned = INITIAL_SPIRIT
	total_spent = 0
	anchor_integrity = INITIAL_ANCHOR_INTEGRITY
	wave = 0
	selected_card_id = ""
	selected_slot_id = ""
	slot_occupants.clear()
	hand.clear()
	for card in CARD_DEFINITIONS:
		hand.append(card.duplicate(true))
	event_log = ["Prepare: select a card, then select an empty slot."]
	changed.emit()

func select_card(card_id: String) -> void:
	if phase != PREPARE:
		return
	if _hand_index(card_id) < 0:
		return
	selected_card_id = card_id
	selected_slot_id = ""
	_log("Card selected.")

func select_unit(slot_id: String) -> void:
	if not slot_occupants.has(slot_id):
		return
	selected_card_id = ""
	selected_slot_id = slot_id
	_log("Unit selected.")

func try_deploy(slot_id: String) -> Dictionary:
	if phase != PREPARE:
		return _failure("Deployment is only available in PREPARE.")
	if selected_card_id.is_empty():
		return _failure("Select a card first.")
	if slot_occupants.has(slot_id):
		return _failure("That slot is already occupied.")
	var slot_surface := BattlefieldLayout.slot_surface(slot_id)
	if slot_occupants.size() >= MAX_UNITS:
		return _failure("Unit limit reached.")
	if current_spirit < DEPLOY_COST:
		return _failure("Not enough spirit.")
	var card_index := _hand_index(selected_card_id)
	if card_index < 0:
		return _failure("Selected card is unavailable.")
	var unit: Dictionary = hand[card_index].duplicate(true)
	unit["sequence"] = 9
	unit["invested_spirit"] = DEPLOY_COST
	unit["madness"] = false
	unit["cooperation"] = false
	unit["slow_multiplier"] = 1.0
	unit["facing"] = BattlefieldLayout.slot_facing(slot_id)
	unit["slot_surface"] = slot_surface
	unit["slot_zone"] = BattlefieldLayout.slot_zone(slot_id)
	PathwayRoster.apply_sequence_state(unit, 9)
	unit["facing"] = BattlefieldLayout.slot_facing(slot_id)
	unit["slot_surface"] = slot_surface
	unit["slot_zone"] = BattlefieldLayout.slot_zone(slot_id)
	unit = BattlefieldStanceService.apply_stance(unit, slot_id)
	current_spirit -= DEPLOY_COST
	total_spent += DEPLOY_COST
	hand.remove_at(card_index)
	slot_occupants[slot_id] = unit
	selected_card_id = ""
	selected_slot_id = slot_id
	_recalculate_cooperation()
	_log("Unit deployed.")
	return {"success": true, "reason": "Deployment complete.", "unit": unit}

func try_sell(slot_id: String) -> Dictionary:
	# 高品质塔防惯例（KR/粥游）：交战期也允许撤退回收，不再限备战期
	if phase != PREPARE and phase != COMBAT:
		return _failure("Selling is not available right now.")
	if not slot_occupants.has(slot_id):
		return _failure("No unit is assigned to that slot.")
	var unit: Dictionary = slot_occupants[slot_id]
	var refund := int(round(float(unit["invested_spirit"]) * SELL_REFUND_RATIO))
	slot_occupants.erase(slot_id)
	current_spirit += refund
	total_earned += refund
	selected_slot_id = ""
	_recalculate_cooperation()
	_log("Unit sold.")
	return {"success": true, "reason": "Unit sold.", "refund": refund}

func try_promote(slot_id: String, roll: float = -1.0) -> Dictionary:
	if phase != PREPARE:
		return _failure("Promotion is only available in PREPARE.")
	if not slot_occupants.has(slot_id):
		return _failure("Select a deployed unit first.")
	var unit: Dictionary = slot_occupants[slot_id]
	var sequence := int(unit["sequence"])
	if sequence <= 1:
		return _failure("Unit is already at the highest sequence.")
	var cost := int(PROMOTION_COSTS[sequence])
	if current_spirit < cost:
		return _failure("Not enough spirit.")

	var target_sequence := sequence - 1
	current_spirit -= cost
	total_spent += cost
	unit["invested_spirit"] = int(unit["invested_spirit"]) + cost
	var preview := _promotion_risk_breakdown(slot_id, target_sequence)
	var rate := float(preview["rate"])
	var resolved_roll := randf() if roll < 0.0 else roll
	if resolved_roll < rate:
		slot_occupants.erase(slot_id)
		selected_slot_id = ""
		unit["sequence"] = target_sequence
		unit["madness"] = true
		PathwayRoster.apply_sequence_state(unit, target_sequence)
		_recalculate_cooperation()
		_log("Promotion caused madness.")
		return {"success": true, "reason": "Promotion caused madness at %d%% risk." % int(round(rate * 100.0)), "madness": true, "unit": unit, "target_sequence": target_sequence, "rate": rate}

	unit["sequence"] = target_sequence
	PathwayRoster.apply_sequence_state(unit, target_sequence)
	unit = BattlefieldStanceService.apply_stance(unit, slot_id)
	slot_occupants[slot_id] = unit
	_log("Promotion complete.")
	return {"success": true, "reason": "Promotion complete. Madness risk was %d%%." % int(round(rate * 100.0)), "madness": false, "unit": unit, "rate": rate}

func suppression_cost() -> int:
	return PromotionRiskService.suppression_cost(SUPPRESSION_COST, INITIAL_ANCHOR_INTEGRITY, anchor_integrity, slot_occupants, SUPPRESSION_PRESSURE_PER_DAMAGE)

func try_suppress_madness(enemy_id: String) -> Dictionary:
	if phase != COMBAT:
		return _failure("Suppression is only available in COMBAT.")
	if not enemy_id.begins_with("madness_"):
		return _failure("Focused enemy is not a madness unit.")
	var cost := suppression_cost()
	if current_spirit < cost:
		return _failure("Not enough spirit.")
	current_spirit -= cost
	total_spent += cost
	_log("Madness suppressed.")
	return {"success": true, "reason": "Madness suppressed for %d spirit." % cost, "cost": cost}

func start_next_wave() -> Dictionary:
	if phase != PREPARE:
		return _failure("Cannot start a wave from this phase.")
	if wave >= WAVE_DEFINITIONS.size():
		return _failure("All waves are complete.")
	wave += 1
	phase = COMBAT
	selected_card_id = ""
	selected_slot_id = ""
	var wave_data: Dictionary = WAVE_DEFINITIONS[wave - 1]
	_log("Wave started.")
	return {
		"success": true,
		"reason": "Wave started.",
		"wave": wave,
		"definitions": Array(wave_data.get("entries", [])),
		"intent_id": String(wave_data.get("intent_id", "")),
		"intent_title": String(wave_data.get("intent_title", "")),
		"intent_hint": String(wave_data.get("intent_hint", ""))
	}

func acknowledge_wave_clear() -> Dictionary:
	if phase != WAVE_CLEAR:
		return _failure("No wave-clear acknowledgement is pending.")
	phase = PREPARE
	_log("Prepare phase resumed.")
	return {"success": true, "reason": "Prepare phase resumed."}

func resolve_enemy_killed(reward: int) -> void:
	current_spirit += reward
	total_earned += reward
	_log("Enemy defeated.")

func resolve_enemy_reached_anchor() -> void:
	anchor_integrity = max(0, anchor_integrity - 1)
	if anchor_integrity <= 0:
		phase = DEFEAT
		_log("Anchor failed.")
	else:
		_log("Enemy reached the anchor.")

func complete_wave() -> void:
	if phase != COMBAT:
		return
	current_spirit += WAVE_CLEAR_REWARD
	total_earned += WAVE_CLEAR_REWARD
	# 按 id 补缺，不按索引——索引法会在用了前面的牌后造出重复牌（两个仲裁人）
	var have := {}
	for card in hand:
		have[String(card["id"])] = true
	for definition in CARD_DEFINITIONS:
		if not have.has(String(definition["id"])):
			hand.append(definition.duplicate(true))
	phase = VICTORY if wave >= WAVE_DEFINITIONS.size() else WAVE_CLEAR
	_log("Wave resolved.")

func selected_card() -> Dictionary:
	var index := _hand_index(selected_card_id)
	return hand[index] if index >= 0 else {}

func promotion_preview(slot_id: String) -> Dictionary:
	if not slot_occupants.has(slot_id):
		return {}
	var unit: Dictionary = slot_occupants[slot_id]
	var sequence := int(unit["sequence"])
	if sequence <= 1 or not PROMOTION_COSTS.has(sequence):
		return {}
	var target_sequence := sequence - 1
	var preview := _promotion_risk_breakdown(slot_id, target_sequence)
	return {
		"cost": int(PROMOTION_COSTS[sequence]),
		"target_sequence": target_sequence,
		"rate": float(preview["rate"]),
		"base_rate": float(preview["base_rate"]),
		"formation_guard": float(preview["formation_guard"]),
		"calm_aura": float(preview["calm_aura"]),
		"fate_guard": float(preview["fate_guard"]),
		"anchor_pressure": float(preview["anchor_pressure"])
	}

func next_wave_preview() -> Dictionary:
	return WavePreviewService.build_preview(wave, WAVE_DEFINITIONS)

func _failure(reason: String) -> Dictionary:
	return {"success": false, "reason": reason, "madness": false}

func _log(message: String) -> void:
	event_log.push_front(message)
	changed.emit()

func _hand_index(card_id: String) -> int:
	for index in range(hand.size()):
		if String(hand[index]["id"]) == card_id:
			return index
	return -1
func _madness_rate(slot_id: String, target_sequence: int) -> float:
	return float(_promotion_risk_breakdown(slot_id, target_sequence)["rate"])

func _promotion_risk_breakdown(slot_id: String, target_sequence: int) -> Dictionary:
	return PromotionRiskService.promotion_risk_breakdown(slot_id, target_sequence, slot_occupants, MADNESS_RATES, ANCHOR_PRESSURE_PER_DAMAGE, INITIAL_ANCHOR_INTEGRITY, anchor_integrity, Callable(self, "_are_orthogonal_neighbors"))

func _recalculate_cooperation() -> void:
	for slot_id_variant in slot_occupants:
		var slot_id := String(slot_id_variant)
		var unit: Dictionary = slot_occupants[slot_id]
		unit = BattlefieldStanceService.apply_stance(unit, slot_id)
		unit["cooperation"] = false
		unit["linked_allies"] = 0
		unit["formation_attack_bonus"] = float(unit.get("stance_attack_bonus", 1.0))
		unit["effective_range_tiles"] = float(unit.get("range_tiles", 0.0)) * float(unit.get("stance_range_bonus", 1.0))
		unit["effective_attack_speed"] = float(unit.get("attacks_per_second", 0.0)) * float(unit.get("stance_attack_speed_bonus", 1.0))
		unit["effective_block_count"] = max(0, int(unit.get("block_count", 0)) + int(unit.get("stance_block_bonus", 0)))
		unit["slow_multiplier"] = 1.0
		if String(unit.get("pathway", "")) == "visionary":
			unit["focus_bonus"] = float(unit.get("focus_bonus", 1.0)) * float(unit.get("stance_focus_bonus", 1.0))
			unit["suppression_discount"] = int(unit.get("suppression_discount", 0)) + int(unit.get("stance_suppression_discount_bonus", 0))
		elif String(unit.get("pathway", "")) == "red_priest":
			unit["execute_bonus"] = float(unit.get("execute_bonus", 1.0)) * float(unit.get("stance_execute_bonus", 1.0))
		elif String(unit.get("pathway", "")) == "justiciar":
			unit["madness_bonus"] = float(unit.get("madness_bonus", 1.0)) * float(unit.get("stance_madness_bonus", 1.0))
		for other_slot_variant in slot_occupants:
			var other_slot := String(other_slot_variant)
			if other_slot == slot_id or not _are_orthogonal_neighbors(slot_id, other_slot):
				continue
			unit["linked_allies"] = int(unit.get("linked_allies", 0)) + 1
			var other: Dictionary = slot_occupants[other_slot]
			if String(unit["pathway"]) == String(other["pathway"]) and bool(unit["slows"]):
				unit["cooperation"] = true
				unit["slow_multiplier"] = 1.15
		var links := int(unit.get("linked_allies", 0))
		if links > 0:
			unit["formation_attack_bonus"] = float(unit.get("formation_attack_bonus", 1.0)) + minf(0.12, 0.04 * float(links))
		slot_occupants[slot_id] = unit
func _are_orthogonal_neighbors(a: String, b: String) -> bool:
	return BattlefieldLayout.are_linked_slots(a, b)
