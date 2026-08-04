extends SceneTree

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	if BattlefieldLayout.ENEMY_ROUTES.size() != BattlefieldLayout.ROUTE_TILES.size():
		_fail("GRID_ROUTE_FAIL: route point arrays and route tile arrays diverged.")
		return

	for route_index in range(BattlefieldLayout.ROUTE_TILES.size()):
		var tile_route: Array = BattlefieldLayout.ROUTE_TILES[route_index]
		var point_route: Array = BattlefieldLayout.ENEMY_ROUTES[route_index]
		if point_route.size() != tile_route.size() + 2:
			_fail("GRID_ROUTE_FAIL: route %d should be ingress + tile centers + anchor." % route_index)
			return
		for tile_index in range(tile_route.size()):
			var expected_center := BattlefieldLayout.tile_center(tile_route[tile_index])
			var actual_point: Vector2 = point_route[tile_index + 1]
			if actual_point.distance_to(expected_center) > 0.01:
				_fail("GRID_ROUTE_FAIL: route %d point %d drifted off its tile center." % [route_index, tile_index])
				return
			if tile_index > 0:
				var previous_tile: Vector2i = tile_route[tile_index - 1]
				var current_tile: Vector2i = tile_route[tile_index]
				var manhattan: int = absi(current_tile.x - previous_tile.x) + absi(current_tile.y - previous_tile.y)
				if manhattan != 1:
					_fail("GRID_ROUTE_FAIL: route %d tile %d is not Manhattan-adjacent to its predecessor (delta=%d,%d)." % [route_index, tile_index, current_tile.x - previous_tile.x, current_tile.y - previous_tile.y])
					return
		if point_route[point_route.size() - 1].distance_to(BattlefieldLayout.ANCHOR_POSITION) > 0.01:
			_fail("GRID_ROUTE_FAIL: route %d no longer terminates at the anchor." % route_index)
			return

	print("GRID_ROUTE_PASS: enemy movement routes align to ingress, tile centers, and anchor, with strict Manhattan continuity.")
	quit(0)
