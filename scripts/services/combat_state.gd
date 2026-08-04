class_name CombatState
extends RefCounted

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

var spawn_queue: Array[Dictionary] = []
var spawn_elapsed := 0.0
var spawn_active := false
var route_spawn_flash: Array[float] = []
var combat_intro_age := 0.0
var anchor_pulse := 0.0
var anchor_danger_flash := 0.0
var madness_alert_age := 0.0
var madness_event_count := 0
var wave_total_enemies := 0
var wave_spawned_enemies := 0
var wave_killed_enemies := 0
var wave_leaked_enemies := 0
var wave_suppressed_enemies := 0
var wave_spirit_gained := 0
var last_wave_summary := ""
var combat_popups: Array[Dictionary] = []
var current_wave_intent_id := ""
var current_wave_intent_title := ""
var current_wave_intent_hint := ""

func reset_all(route_count: int) -> void:
	spawn_queue.clear()
	spawn_elapsed = 0.0
	spawn_active = false
	route_spawn_flash.clear()
	for _route_index in range(route_count):
		route_spawn_flash.append(0.0)
	anchor_pulse = 0.0
	anchor_danger_flash = 0.0
	madness_alert_age = 0.0
	madness_event_count = 0
	clear_wave_feedback()

func clear_wave_feedback() -> void:
	combat_popups.clear()
	combat_intro_age = 0.0
	wave_total_enemies = 0
	wave_spawned_enemies = 0
	wave_killed_enemies = 0
	wave_leaked_enemies = 0
	wave_suppressed_enemies = 0
	wave_spirit_gained = 0
	last_wave_summary = ""
	current_wave_intent_id = ""
	current_wave_intent_title = ""
	current_wave_intent_hint = ""

func tick_visuals(delta: float) -> bool:
	var changed := false
	if anchor_pulse > 0.0:
		anchor_pulse = maxf(0.0, anchor_pulse - delta * 2.4)
		changed = true
	if anchor_danger_flash > 0.0:
		anchor_danger_flash = maxf(0.0, anchor_danger_flash - delta * 1.8)
		changed = true
	if madness_alert_age > 0.0:
		madness_alert_age = maxf(0.0, madness_alert_age - delta * 1.2)
		changed = true
	if combat_intro_age > 0.0:
		combat_intro_age = maxf(0.0, combat_intro_age - delta)
		changed = true
	for route_index in range(route_spawn_flash.size()):
		if route_spawn_flash[route_index] > 0.0:
			route_spawn_flash[route_index] = maxf(0.0, route_spawn_flash[route_index] - delta * 2.2)
			changed = true
	for popup_index in range(combat_popups.size() - 1, -1, -1):
		var popup: Dictionary = combat_popups[popup_index]
		popup["age"] = float(popup["age"]) - delta
		popup["position"] = Vector2(popup["position"]) + Vector2(0, -22.0 * delta)
		if float(popup["age"]) <= 0.0:
			combat_popups.remove_at(popup_index)
		else:
			combat_popups[popup_index] = popup
		changed = true
	return changed

func add_popup(world_position: Vector2, text: String, color: Color, lifetime: float = 0.95) -> void:
	combat_popups.append({
		"position": world_position,
		"text": text,
		"color": color,
		"age": lifetime,
		"lifetime": lifetime
	})

func begin_wave(definitions: Array, route_count: int, intro_delay: float, intent_id: String = "", intent_title: String = "", intent_hint: String = "") -> void:
	spawn_queue.clear()
	var route_plan: Array[int] = _build_route_plan(definitions, route_count)
	var route_cursor := 0
	for entry_variant in definitions:
		var entry: Dictionary = entry_variant
		var enemy_id: String = String(entry["id"])
		var enemy_count: int = int(entry["count"])
		for count_index in range(enemy_count):
			var route_index := route_plan[min(route_cursor, route_plan.size() - 1)] if not route_plan.is_empty() else (spawn_queue.size() + count_index) % route_count
			spawn_queue.append({
				"id": enemy_id,
				"route": route_index,
				"pressure_label": BattlefieldLayout.route_pressure_label(route_index),
				"pressure_kind": BattlefieldLayout.route_pressure_kind(route_index),
				"pressure_tint": BattlefieldLayout.route_pressure_tint(route_index)
			})
			route_cursor += 1
	clear_wave_feedback()
	wave_total_enemies = spawn_queue.size()
	spawn_elapsed = 0.0
	spawn_active = true
	combat_intro_age = intro_delay
	current_wave_intent_id = intent_id
	current_wave_intent_title = intent_title
	current_wave_intent_hint = intent_hint

func tick_spawning(delta: float, spawn_interval: float) -> Array[Dictionary]:
	var requests: Array[Dictionary] = []
	if combat_intro_age > 0.0 or not spawn_active:
		return requests
	spawn_elapsed += delta
	while spawn_elapsed >= spawn_interval and not spawn_queue.is_empty():
		spawn_elapsed -= spawn_interval
		requests.append(spawn_queue.pop_front())
	if spawn_queue.is_empty():
		spawn_active = false
	return requests

func is_wave_ready_to_resolve(alive_enemies: int) -> bool:
	return not spawn_active and alive_enemies == 0

func mark_enemy_spawned(route_index: int) -> void:
	wave_spawned_enemies += 1
	if route_index >= 0 and route_index < route_spawn_flash.size():
		route_spawn_flash[route_index] = 1.0

func mark_enemy_killed(reward: int) -> void:
	wave_killed_enemies += 1
	wave_spirit_gained += reward

func mark_enemy_leaked() -> void:
	wave_leaked_enemies += 1
	anchor_danger_flash = 1.0
	anchor_pulse = 1.0

func mark_enemy_suppressed() -> void:
	wave_suppressed_enemies += 1

func mark_madness_spawned() -> void:
	wave_total_enemies += 1
	wave_spawned_enemies += 1
	madness_alert_age = 1.0
	madness_event_count += 1

func _build_route_plan(definitions: Array, route_count: int) -> Array[int]:
	var plan: Array[int] = []
	if route_count <= 0:
		return plan
	for entry_variant in definitions:
		var entry: Dictionary = entry_variant
		var enemy_id := String(entry.get("id", ""))
		var count := int(entry.get("count", 0))
		var preferred_routes := Array(entry.get("routes", BattlefieldLayout.route_bias_for_enemy(enemy_id)))
		for index in range(count):
			if preferred_routes.is_empty():
				plan.append(index % route_count)
			else:
				plan.append(int(preferred_routes[index % preferred_routes.size()]) % route_count)
	return plan
