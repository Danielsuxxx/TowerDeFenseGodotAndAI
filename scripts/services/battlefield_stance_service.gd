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
