class_name WavePreviewService
extends RefCounted

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

const WAVE_LABELS := {
	"fog_zombie": "Fog Zombies",
	"mirror_wraith": "Mirror Wraiths",
	"iron_abomination": "Iron Abominations",
	"corruption_preacher": "Corruption Preachers",
	"ritual_berserker": "Ritual Berserker"
}

static func build_preview(current_wave: int, wave_definitions: Array[Dictionary]) -> Dictionary:
	if current_wave >= wave_definitions.size():
		return {}
	var next_wave_index := current_wave
	var wave_data: Dictionary = wave_definitions[next_wave_index]
	var definitions: Array = Array(wave_data.get("entries", []))
	var total := 0
	var largest_count := -1
	var largest_id := ""
	var headline_parts: Array[String] = []
	var pressure_route_counts := {0: 0, 1: 0}
	for entry_variant in definitions:
		var entry: Dictionary = entry_variant
		var enemy_id := String(entry["id"])
		var count := int(entry["count"])
		total += count
		headline_parts.append("%s x%d" % [_wave_label(enemy_id), count])
		var preferred_routes := Array(entry.get("routes", BattlefieldLayout.route_bias_for_enemy(enemy_id)))
		if preferred_routes.is_empty():
			for index in range(count):
				var fallback_route := index % 2
				pressure_route_counts[fallback_route] = int(pressure_route_counts.get(fallback_route, 0)) + 1
		else:
			for bias_variant in preferred_routes:
				var route_index := int(bias_variant)
				pressure_route_counts[route_index] = int(pressure_route_counts.get(route_index, 0)) + 1
		if count > largest_count:
			largest_count = count
			largest_id = enemy_id
	var dominant_route := _dominant_route(pressure_route_counts)
	return {
		"wave": next_wave_index + 1,
		"total": total,
		"intent_id": String(wave_data.get("intent_id", "")),
		"intent_title": String(wave_data.get("intent_title", "")),
		"intent_hint": String(wave_data.get("intent_hint", "")),
		"headline": ", ".join(headline_parts),
		"dominant_enemy_id": largest_id,
		"dominant_route": dominant_route,
		"route_label": BattlefieldLayout.route_pressure_label(dominant_route),
		"pressure_hint": _wave_pressure_hint(largest_id, total, dominant_route)
	}

static func _wave_label(enemy_id: String) -> String:
	return String(WAVE_LABELS.get(enemy_id, enemy_id))

static func _wave_pressure_hint(enemy_id: String, total: int, dominant_route: int) -> String:
	var route_hint := BattlefieldLayout.route_pressure_hint(dominant_route)
	match enemy_id:
		"fog_zombie":
			return "%s Deploy early coverage. This wave is about handling numbers." % route_hint
		"mirror_wraith":
			return "%s Keep focus pressure ready. Faster threats are entering the field." % route_hint
		"iron_abomination":
			return "%s Promote before starting if possible. Durable targets are coming." % route_hint
		"corruption_preacher":
			return "%s Save spirit for pressure control. A corruption threat is mixed in." % route_hint
		"ritual_berserker":
			return "%s Hold suppression spirit and finish power. A ritual berserker anchors this wave." % route_hint
	if total >= 10:
		return "%s Deploy for coverage before starting the wave." % route_hint
	return "%s Prepare your board before starting the wave." % route_hint

static func _dominant_route(route_counts: Dictionary) -> int:
	var best_route := 0
	var best_value := -1
	for route_variant in route_counts.keys():
		var route_index := int(route_variant)
		var route_value := int(route_counts[route_variant])
		if route_value > best_value:
			best_value = route_value
			best_route = route_index
	return best_route
