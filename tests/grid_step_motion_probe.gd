extends SceneTree

const EnemyScript = preload("res://scripts/entities/enemy.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var enemy := EnemyScript.new()
	enemy.configure({
		"id": "fog_zombie",
		"max_health": 50.0,
		"move_speed": 96.0,
		"reward": 0,
		"color": Color("#9baeb2")
	}, [
		Vector2(0, 0),
		Vector2(96, 0),
		Vector2(192, 0)
	])

	enemy._process(1.0)
	if enemy.position.distance_to(Vector2(96, 0)) > 0.01:
		_fail("GRID_STEP_FAIL: enemy did not snap to the first grid center.")
		return
	if enemy.waypoint_pause_timer <= 0.0:
		_fail("GRID_STEP_FAIL: enemy did not enter a step pause after reaching a grid center.")
		return

	var paused_position := enemy.position
	enemy._process(0.02)
	if enemy.position.distance_to(paused_position) > 0.01:
		_fail("GRID_STEP_FAIL: enemy drifted during the grid step pause.")
		return

	enemy._process(1.0)
	if enemy.position.distance_to(Vector2(192, 0)) > 0.01:
		_fail("GRID_STEP_FAIL: enemy did not resume into the next grid step.")
		return

	print("GRID_STEP_PASS: enemy movement now snaps and pauses at grid centers.")
	quit(0)
