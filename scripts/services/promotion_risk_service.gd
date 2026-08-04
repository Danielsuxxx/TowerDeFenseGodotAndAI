class_name PromotionRiskService
extends RefCounted

static func suppression_cost(base_cost: int, initial_anchor_integrity: int, anchor_integrity: int, slot_occupants: Dictionary, pressure_per_damage: int) -> int:
	var discount := 0
	for unit_variant in slot_occupants.values():
		var unit: Dictionary = unit_variant
		if String(unit["pathway"]) == "visionary":
			discount += int(unit.get("suppression_discount", 0))
	var anchor_damage := initial_anchor_integrity - anchor_integrity
	return max(8, base_cost + anchor_damage * pressure_per_damage - discount)

static func promotion_risk_breakdown(slot_id: String, target_sequence: int, slot_occupants: Dictionary, madness_rates: Dictionary, anchor_pressure_per_damage: float, initial_anchor_integrity: int, anchor_integrity: int, neighbor_checker: Callable) -> Dictionary:
	var neighbors := 0
	var calm_aura := 0.0
	var fate_guard := 0.0
	for other_slot in slot_occupants:
		var other_slot_id := String(other_slot)
		if other_slot_id == slot_id:
			continue
		if bool(neighbor_checker.call(slot_id, other_slot_id)):
			neighbors += 1
			var other_unit: Dictionary = slot_occupants[other_slot_id]
			if String(other_unit["pathway"]) == "visionary":
				calm_aura += float(other_unit.get("calm_aura", 0.0)) + (0.01 * float(other_unit.get("stance_suppression_discount_bonus", 0)))
			if String(other_unit["pathway"]) == "fool":
				fate_guard += float(other_unit.get("fate_guard", 0.0)) + float(other_unit.get("stance_fate_guard_bonus", 0.0))
	var base_rate := float(madness_rates[target_sequence])
	var formation_guard := neighbors * 0.08
	var anchor_pressure := float(initial_anchor_integrity - anchor_integrity) * anchor_pressure_per_damage
	return {
		"base_rate": base_rate,
		"formation_guard": formation_guard,
		"calm_aura": calm_aura,
		"fate_guard": fate_guard,
		"anchor_pressure": anchor_pressure,
		"rate": clampf(base_rate + anchor_pressure - formation_guard - calm_aura - fate_guard, 0.05, 0.80)
	}
