extends SceneTree

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

const OUTPUT_PATH := "res://work/board-metadata/board-latest.json"

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _segment_for_step(step_index: int, route_tile_count: int) -> String:
	if step_index >= route_tile_count - 2:
		return "convergence"
	match step_index:
		4:
			return "outer_turn"
		5, 6, 7:
			return "inner_lane"
		_:
			return "outer_lane"

func _init() -> void:
	var route_tiles: Array = BattlefieldLayout.ROUTE_TILES
	var direction_map: Dictionary = BattlefieldLayout.route_direction_map()
	var blocked: Dictionary = BattlefieldLayout.blocked_tile_key_set()
	var slot_by_tile := {}
	for slot: Dictionary in BattlefieldLayout.build_slots():
		slot_by_tile[BattlefieldLayout.tile_key(slot["tile"])] = slot

	var route_info_by_key := {}
	for route_index in range(route_tiles.size()):
		var tiles: Array = route_tiles[route_index]
		for step_index in range(tiles.size()):
			var tile: Vector2i = tiles[step_index]
			var key := BattlefieldLayout.tile_key(tile)
			if not route_info_by_key.has(key):
				route_info_by_key[key] = {
					"routes": [],
					"step": step_index,
					"steps_to_anchor": tiles.size() - step_index,
					"segment": _segment_for_step(step_index, tiles.size())
				}
			var info: Dictionary = route_info_by_key[key]
			info["routes"].append(route_index)

	var tiles_json: Array[Dictionary] = []
	for row in range(BattlefieldLayout.GRID_ROWS):
		for column in range(BattlefieldLayout.GRID_COLUMNS):
			var tile := Vector2i(column, row)
			var key := BattlefieldLayout.tile_key(tile)
			var center := BattlefieldLayout.tile_center(tile)
			var entry := {
				"key": key,
				"col": column,
				"row": row,
				"center": {"x": int(center.x), "y": int(center.y)}
			}
			if route_info_by_key.has(key):
				var info: Dictionary = route_info_by_key[key]
				var direction: Vector2i = direction_map.get(key, Vector2i.RIGHT)
				entry["terrain"] = "route"
				entry["route"] = {
					"routes": info["routes"],
					"step": info["step"],
					"direction": {"dx": direction.x, "dy": direction.y},
					"steps_to_anchor": info["steps_to_anchor"],
					"segment": String(info["segment"]),
					"shared": info["routes"].size() > 1
				}
			elif blocked.has(key):
				entry["terrain"] = "blocked"
			elif slot_by_tile.has(key):
				var slot: Dictionary = slot_by_tile[key]
				entry["terrain"] = "slot"
				entry["slot"] = {
					"id": String(slot["id"]),
					"zone": String(slot["zone"]),
					"surface": String(slot["surface"]),
					"facing": String(slot["facing"]),
					"links": Array(BattlefieldLayout.SLOT_LINKS.get(String(slot["id"]), []))
				}
			else:
				entry["terrain"] = "open"
			tiles_json.append(entry)

	var document := {
		"schema": "board-metadata/v1",
		"generated_by": "res://tests/board_metadata_probe.gd",
		"authority": "res://scripts/config/battlefield_layout.gd",
		"grid": {
			"columns": BattlefieldLayout.GRID_COLUMNS,
			"rows": BattlefieldLayout.GRID_ROWS,
			"tile_size": {"x": int(BattlefieldLayout.TILE_SIZE.x), "y": int(BattlefieldLayout.TILE_SIZE.y)},
			"origin": {"x": int(BattlefieldLayout.GRID_ORIGIN.x), "y": int(BattlefieldLayout.GRID_ORIGIN.y)}
		},
		"anchor": {"x": int(BattlefieldLayout.ANCHOR_POSITION.x), "y": int(BattlefieldLayout.ANCHOR_POSITION.y)},
		"routes": [
			{"index": 0, "pressure": BattlefieldLayout.route_pressure_kind(0), "tile_count": Array(route_tiles[0]).size()},
			{"index": 1, "pressure": BattlefieldLayout.route_pressure_kind(1), "tile_count": Array(route_tiles[1]).size()}
		],
		"tiles": tiles_json
	}

	var json_text := JSON.stringify(document, "  ")
	var absolute_path := ProjectSettings.globalize_path(OUTPUT_PATH)
	DirAccess.make_dir_recursive_absolute(absolute_path.get_base_dir())
	var file := FileAccess.open(absolute_path, FileAccess.WRITE)
	if file == null:
		_fail("BOARD_METADATA_FAIL: cannot open %s for writing." % absolute_path)
		return
	file.store_string(json_text)
	file.close()

	var readback := FileAccess.open(absolute_path, FileAccess.READ)
	if readback == null:
		_fail("BOARD_METADATA_FAIL: cannot read back %s." % absolute_path)
		return
	var parsed: Variant = JSON.parse_string(readback.get_as_text())
	readback.close()
	if not (parsed is Dictionary) or Array(parsed["tiles"]).size() != BattlefieldLayout.GRID_COLUMNS * BattlefieldLayout.GRID_ROWS:
		_fail("BOARD_METADATA_FAIL: readback did not parse into a full tile grid.")
		return

	var route_count := 0
	var slot_count := 0
	for tile_entry: Dictionary in tiles_json:
		if tile_entry["terrain"] == "route":
			route_count += 1
		elif tile_entry["terrain"] == "slot":
			slot_count += 1
	print("BOARD_METADATA_PASS: %s (%d tiles: %d route, %d slot, %d blocked)" % [absolute_path, tiles_json.size(), route_count, slot_count, blocked.size()])
	quit(0)
