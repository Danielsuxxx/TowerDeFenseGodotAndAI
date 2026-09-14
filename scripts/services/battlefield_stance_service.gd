class_name BattlefieldStanceService
extends RefCounted

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

static func apply_stance(unit: Dictionary, slot_id: String) -> Dictionary:
	var updated: Dictionary = unit
	updated["stance_label"] = ""
	updated["stance_attack_bonus"] = 1.0
	updated["stance_range_bonus"] = 1.0
	updated["stance_attack_speed_bonus"] = 1.0
	updated["stance_focus_bonus"] = 1.0
	updated["stance_execute_bonus"] = 1.0
	updated["stance_fate_guard_bonus"] = 0.0
	updated["stance_suppression_discount_bonus"] = 0
	updated["stance_madness_bonus"] = 1.0
	updated["stance_block_bonus"] = 0

	var zone := BattlefieldLayout.slot_zone(slot_id)
	var surface := BattlefieldLayout.slot_surface(slot_id)
	var preferred_surface := String(updated.get("preferred_surface", "ground"))
	var pathway := String(updated.get("pathway", ""))
	updated["slot_zone"] = zone
	updated["slot_surface"] = surface

	match pathway:
		"tyrant":
			if zone == "INTERCEPT":
				updated["stance_label"] = "Intercept Surge"
				updated["stance_attack_bonus"] = 1.12
				updated["stance_block_bonus"] = 1
			elif zone == "ANCHOR":
				updated["stance_label"] = "Anchor Breakwater"
				updated["stance_attack_bonus"] = 1.06
				updated["stance_block_bonus"] = 1
			else:
				updated["stance_label"] = "Held Tide"
		"visionary":
			if zone == "WEAVE":
				updated["stance_label"] = "Weave Reading"
				updated["stance_focus_bonus"] = 1.14
				updated["stance_range_bonus"] = 1.06
				updated["stance_suppression_discount_bonus"] = 1
			elif zone == "REAR":
				updated["stance_label"] = "Rear Reading"
				updated["stance_focus_bonus"] = 1.10
				updated["stance_suppression_discount_bonus"] = 1
			else:
				updated["stance_label"] = "Exposed Reading"
		"red_priest":
			if zone == "FLANK":
				updated["stance_label"] = "Flank Hunt"
				updated["stance_attack_bonus"] = 1.10
				updated["stance_execute_bonus"] = 1.08
				updated["stance_attack_speed_bonus"] = 1.06
			elif zone == "WEAVE":
				updated["stance_label"] = "Weave Hunt"
				updated["stance_attack_bonus"] = 1.06
				updated["stance_execute_bonus"] = 1.05
			else:
				updated["stance_label"] = "Pinned Hunt"
		"justiciar":
			if zone == "ANCHOR":
				updated["stance_label"] = "Anchor Ward"
				updated["stance_attack_bonus"] = 1.10
				updated["stance_madness_bonus"] = 1.15
				updated["stance_block_bonus"] = 1
			elif zone == "WEAVE":
				updated["stance_label"] = "Anchor Ward"
				updated["stance_attack_bonus"] = 1.08
				updated["stance_madness_bonus"] = 1.12
			else:
				updated["stance_label"] = "Outer Verdict"
		"fool":
			if zone == "WEAVE":
				updated["stance_label"] = "Weave Divination"
				updated["stance_focus_bonus"] = 1.06
				updated["stance_fate_guard_bonus"] = 0.03
			elif zone == "REAR":
				updated["stance_label"] = "Rear Divination"
				updated["stance_fate_guard_bonus"] = 0.02
			else:
				updated["stance_label"] = "Forward Divination"
	_apply_surface_bias(updated, pathway, surface, preferred_surface)
	return updated

static func _apply_surface_bias(updated: Dictionary, pathway: String, surface: String, preferred_surface: String) -> void:
	if surface == preferred_surface:
		match pathway:
			"tyrant":
				updated["stance_attack_bonus"] *= 1.08
				updated["stance_block_bonus"] = 1
				updated["stance_attack_speed_bonus"] = 1.04
			"visionary":
				updated["stance_focus_bonus"] *= 1.08
				updated["stance_range_bonus"] = 1.12
			"red_priest":
				updated["stance_attack_bonus"] *= 1.08
				updated["stance_attack_speed_bonus"] = 1.10
			"justiciar":
				updated["stance_attack_bonus"] *= 1.06
				updated["stance_block_bonus"] = 1
				updated["stance_madness_bonus"] *= 1.04
			"fool":
				updated["stance_range_bonus"] = 1.10
				updated["stance_focus_bonus"] *= 1.04
				updated["stance_fate_guard_bonus"] += 0.02
	else:
		match pathway:
			"tyrant":
				updated["stance_attack_bonus"] *= 0.88
				updated["stance_block_bonus"] = -1
				updated["stance_attack_speed_bonus"] = 0.94
			"visionary":
				updated["stance_attack_bonus"] *= 0.90
				updated["stance_range_bonus"] = 0.84
			"red_priest":
				updated["stance_attack_bonus"] *= 0.92
				updated["stance_attack_speed_bonus"] = 0.90
			"justiciar":
				updated["stance_attack_bonus"] *= 0.90
				updated["stance_block_bonus"] = -1
				updated["stance_madness_bonus"] *= 0.94
			"fool":
				updated["stance_attack_bonus"] *= 0.92
				updated["stance_range_bonus"] = 0.86

static func recalculate_formation(slot_occupants: Dictionary) -> void:
	for slot_id_variant in slot_occupants:
		var slot_id := String(slot_id_variant)
		var unit: Dictionary = apply_stance(slot_occupants[slot_id], slot_id)
		unit["cooperation"] = false
		unit["linked_allies"] = 0
		unit["formation_attack_bonus"] = float(unit.get("stance_attack_bonus", 1.0))
		unit["effective_range_tiles"] = float(unit.get("range_tiles", 0.0)) * float(unit.get("stance_range_bonus", 1.0))
		unit["effective_attack_speed"] = float(unit.get("attacks_per_second", 0.0)) * float(unit.get("stance_attack_speed_bonus", 1.0))
		unit["effective_block_count"] = max(0, int(unit.get("block_count", 0)) + int(unit.get("stance_block_bonus", 0)))
		unit["slow_multiplier"] = 1.0
		_apply_pathway_stance(unit)
		for other_slot_variant in slot_occupants:
			var other_slot := String(other_slot_variant)
			if other_slot == slot_id or not BattlefieldLayout.are_linked_slots(slot_id, other_slot):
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

static func _apply_pathway_stance(unit: Dictionary) -> void:
	match String(unit.get("pathway", "")):
		"visionary":
			unit["focus_bonus"] = float(unit.get("focus_bonus", 1.0)) * float(unit.get("stance_focus_bonus", 1.0))
			unit["suppression_discount"] = int(unit.get("suppression_discount", 0)) + int(unit.get("stance_suppression_discount_bonus", 0))
		"red_priest":
			unit["execute_bonus"] = float(unit.get("execute_bonus", 1.0)) * float(unit.get("stance_execute_bonus", 1.0))
		"justiciar":
			unit["madness_bonus"] = float(unit.get("madness_bonus", 1.0)) * float(unit.get("stance_madness_bonus", 1.0))
