extends SceneTree

const EnemyScript = preload("res://scripts/entities/enemy.gd")
const BoardDecorationsScript = preload("res://scripts/ui/board_decorations.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var seen := {}
	for index in range(5):
		var offset := EnemyScript.visual_offset_for_index(index, 0)
		if offset.length() > 14.0:
			_fail("BATTLEFIELD_VISUAL_HIERARCHY_FAIL: enemy visual offset can escape its logical tile.")
			return
		seen[str(offset)] = true
	if seen.size() < 5:
		_fail("BATTLEFIELD_VISUAL_HIERARCHY_FAIL: enemy formation offsets are not distinct.")
		return
	if EnemyScript.visual_offset_for_index(1, 0).y == EnemyScript.visual_offset_for_index(1, 1).y:
		_fail("BATTLEFIELD_VISUAL_HIERARCHY_FAIL: opposing lanes do not fan in opposite orders.")
		return

	var enemy: TowerDefenseEnemy = EnemyScript.new()
	enemy.configure({
		"id": "fog_zombie",
		"max_health": 52.0,
		"move_speed": 44.0,
		"reward": 5,
		"color": Color("#9baeb2")
	}, [Vector2(100, 260), Vector2(200, 260)], {"visual_index": 3, "route_index": 0})
	get_root().add_child(enemy)
	await process_frame
	if enemy.position != Vector2(100, 260):
		_fail("BATTLEFIELD_VISUAL_HIERARCHY_FAIL: visual separation changed the logical path position.")
		return
	if enemy.visual_world_position() == enemy.position:
		_fail("BATTLEFIELD_VISUAL_HIERARCHY_FAIL: configured enemy has no visual-only separation.")
		return
	if enemy.z_index != 260:
		_fail("BATTLEFIELD_VISUAL_HIERARCHY_FAIL: enemy depth does not follow foot position.")
		return

	var decorations: BoardDecorations = BoardDecorationsScript.new()
	get_root().add_child(decorations)
	await process_frame
	var portal := decorations._cutout_texture("3:1", "3:1".split(":"))
	if portal == null:
		_fail("BATTLEFIELD_VISUAL_HIERARCHY_FAIL: portal cutout texture was not built.")
		return
	var portal_image := portal.get_image()
	var corner_pixel := portal_image.get_pixel(0, 0)
	if corner_pixel.a > 0.01:
		_fail("BATTLEFIELD_VISUAL_HIERARCHY_FAIL: portal chroma-key backdrop remains opaque: %s." % corner_pixel)
		return

	enemy.queue_free()
	decorations.queue_free()
	await process_frame
	print("BATTLEFIELD_VISUAL_HIERARCHY_PASS: deterministic crowd spacing, foot-depth, and portal cutout are active.")
	quit(0)
