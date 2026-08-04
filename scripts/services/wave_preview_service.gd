class_name WavePreviewService
extends RefCounted

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

const WAVE_LABELS := {
	"fog_zombie": "雾行尸",
	"mirror_wraith": "镜魅",
	"iron_abomination": "铁孽",
	"corruption_preacher": "腐蚀传教士",
	"ritual_berserker": "仪式狂徒"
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
			return "%s 尽早铺开覆盖。这一波重在处理数量。" % route_hint
		"mirror_wraith":
			return "%s 保持集火手段就绪。更快的威胁正在入场。" % route_hint
		"iron_abomination":
			return "%s 条件允许就先升序列。高耐久目标正在逼近。" % route_hint
		"corruption_preacher":
			return "%s 预留灵性应对控制。这一波混着腐蚀威胁。" % route_hint
		"ritual_berserker":
			return "%s 留好镇压灵性和收割火力。仪式狂徒镇在这波队尾。" % route_hint
	if total >= 10:
		return "%s 开波前先铺开覆盖。" % route_hint
	return "%s 开波前先整理好棋盘。" % route_hint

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
