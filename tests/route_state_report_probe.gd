extends SceneTree

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const CombatRuntimeCoordinatorScript = preload("res://scripts/services/combat_runtime_coordinator.gd")

var _anchor_arrival_count: int = 0

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var runtime_enemies: Node2D = Node2D.new()
	get_root().add_child(runtime_enemies)

	var coordinator: CombatRuntimeCoordinator = CombatRuntimeCoordinatorScript.new()
	coordinator.configure_runtime(
		BattlefieldLayout.ENEMY_ROUTES,
		runtime_enemies,
		Callable(self, "_on_enemy_damaged"),
		Callable(self, "_on_enemy_defeated"),
		Callable(self, "_on_enemy_reached_anchor")
	)

	var route_reports: Array[String] = []
	var route_index: int = 0
	while route_index < BattlefieldLayout.ENEMY_ROUTES.size():
		var expected_arrivals: int = _anchor_arrival_count + 1
		var request: Dictionary = {
			"id": "fog_zombie",
			"route": route_index,
			"pressure_label": BattlefieldLayout.route_pressure_label(route_index),
			"pressure_kind": BattlefieldLayout.route_pressure_kind(route_index),
			"pressure_tint": BattlefieldLayout.route_pressure_tint(route_index)
		}
		var spawn_result: Dictionary = coordinator.spawn_enemy(request)
		var enemy: TowerDefenseEnemy = spawn_result["enemy"] as TowerDefenseEnemy
		if enemy == null:
			_fail("ROUTE_STATE_FAIL: route %d did not instantiate a TowerDefenseEnemy." % route_index)
			return
		if enemy.get_parent() != runtime_enemies:
			_fail("ROUTE_STATE_FAIL: route %d enemy was not added to the runtime container." % route_index)
			return

		var configured_waypoints: Array[Vector2] = enemy.route
		var observed_waypoints: Array[Vector2] = [enemy.position]
		var previous_waypoint_index: int = enemy.waypoint_index
		var step_count: int = 0
		while not enemy.settled and step_count < 600:
			enemy._process(0.25)
			if enemy.waypoint_index != previous_waypoint_index:
				observed_waypoints.append(enemy.position)
				previous_waypoint_index = enemy.waypoint_index
			step_count += 1

		if not enemy.settled:
			_fail("ROUTE_STATE_FAIL: route %d did not settle within the deterministic step budget." % route_index)
			return
		if _anchor_arrival_count != expected_arrivals:
			_fail("ROUTE_STATE_FAIL: route %d did not emit exactly one anchor-arrival signal." % route_index)
			return
		if observed_waypoints.size() != configured_waypoints.size():
			_fail("ROUTE_STATE_FAIL: route %d observed %d waypoints, expected %d." % [route_index, observed_waypoints.size(), configured_waypoints.size()])
			return

		var waypoint_index: int = 0
		while waypoint_index < configured_waypoints.size():
			var expected_point: Vector2 = configured_waypoints[waypoint_index]
			var observed_point: Vector2 = observed_waypoints[waypoint_index]
			if observed_point.distance_to(expected_point) > 0.01:
				_fail("ROUTE_STATE_FAIL: route %d waypoint %d diverged: observed %s expected %s." % [route_index, waypoint_index, observed_point, expected_point])
				return
			waypoint_index += 1

		route_reports.append(_route_report_json(route_index, configured_waypoints, observed_waypoints, step_count))
		route_index += 1

	_print_json_report(route_reports)
	_print_ascii_grid()
	print("ROUTE_STATE_PASS: two runtime enemies advanced through every configured waypoint and reached the shared anchor.")
	quit(0)

func _on_enemy_damaged(enemy: TowerDefenseEnemy, amount: float) -> void:
	pass

func _on_enemy_defeated(enemy: TowerDefenseEnemy) -> void:
	pass

func _on_enemy_reached_anchor(enemy: TowerDefenseEnemy) -> void:
	_anchor_arrival_count += 1

func _route_report_json(route_index: int, configured_waypoints: Array[Vector2], observed_waypoints: Array[Vector2], step_count: int) -> String:
	var configured_json: Array[String] = _point_array_json(configured_waypoints)
	var observed_json: Array[String] = _point_array_json(observed_waypoints)
	var segment_json: Array[String] = []
	var segment_index: int = 0
	while segment_index < configured_waypoints.size() - 1:
		var from_point: Vector2 = configured_waypoints[segment_index]
		var to_point: Vector2 = configured_waypoints[segment_index + 1]
		var delta: Vector2 = to_point - from_point
		segment_json.append("      {\"from\": %d, \"to\": %d, \"dx\": %.0f, \"dy\": %.0f}" % [segment_index, segment_index + 1, delta.x, delta.y])
		segment_index += 1
	return "    {\n      \"route_index\": %d,\n      \"pressure\": \"%s\",\n      \"runtime_steps\": %d,\n      \"configured_waypoints\": [\n%s\n      ],\n      \"observed_waypoints\": [\n%s\n      ],\n      \"direction_vectors\": [\n%s\n      ],\n      \"anchor_reached\": true\n    }" % [route_index, BattlefieldLayout.route_pressure_kind(route_index), step_count, ",\n".join(configured_json), ",\n".join(observed_json), ",\n".join(segment_json)]

func _point_array_json(points: Array[Vector2]) -> Array[String]:
	var result: Array[String] = []
	var point_index: int = 0
	while point_index < points.size():
		var point: Vector2 = points[point_index]
		result.append("        {\"index\": %d, \"x\": %.0f, \"y\": %.0f}" % [point_index, point.x, point.y])
		point_index += 1
	return result

func _print_json_report(route_reports: Array[String]) -> void:
	print("ROUTE_STATE_REPORT_JSON_BEGIN")
	print("{")
	print("  \"probe\": \"route_state_report\",")
	print("  \"strategy\": \"fixed_waypoints\",")
	print("  \"anchor\": {\"x\": %.0f, \"y\": %.0f}," % [BattlefieldLayout.ANCHOR_POSITION.x, BattlefieldLayout.ANCHOR_POSITION.y])
	print("  \"routes\": [")
	print(",\n".join(route_reports))
	print("  ]")
	print("}")
	print("ROUTE_STATE_REPORT_JSON_END")

func _print_ascii_grid() -> void:
	print("ROUTE_STATE_REPORT_ASCII_BEGIN")
	print("map=%s  Legend: 0/1=route index, M=shared, #=blocked, .=open" % BattlefieldLayout.active_map_id())
	var owner := {}
	for route_index in range(BattlefieldLayout.ROUTE_TILES.size()):
		for tile_variant in BattlefieldLayout.ROUTE_TILES[route_index]:
			var key := BattlefieldLayout.tile_key(tile_variant)
			owner[key] = "M" if owner.has(key) else str(route_index)
	var blocked := BattlefieldLayout.blocked_tile_key_set()
	var header := "      "
	for column in range(BattlefieldLayout.GRID_COLUMNS):
		header += "c%d " % column
	print(header)
	for row in range(BattlefieldLayout.GRID_ROWS):
		var line := "r%d | " % row
		for column in range(BattlefieldLayout.GRID_COLUMNS):
			var key := BattlefieldLayout.tile_key(Vector2i(column, row))
			if owner.has(key):
				line += " %s " % owner[key]
			elif blocked.has(key):
				line += " # "
			else:
				line += " . "
		print(line)
	print("anchor -> (%.0f, %.0f)" % [BattlefieldLayout.ANCHOR_POSITION.x, BattlefieldLayout.ANCHOR_POSITION.y])
	print("ROUTE_STATE_REPORT_ASCII_END")
