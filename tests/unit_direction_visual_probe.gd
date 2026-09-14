extends SceneTree

const EnemyScript = preload("res://scripts/entities/enemy.gd")
const UnitScript = preload("res://scripts/entities/transcendent_unit.gd")
const GameSessionScript = preload("res://scripts/services/game_session.gd")
const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _enemy_at(pos: Vector2) -> TowerDefenseEnemy:
	var enemy: TowerDefenseEnemy = EnemyScript.new()
	enemy.configure({
		"id": "fog_zombie",
		"max_health": 200.0,
		"move_speed": 1.0,
		"reward": 0,
		"color": Color("#9baeb2")
	}, [pos, pos + Vector2(-40, 0)])
	get_root().add_child(enemy)
	return enemy

func _init() -> void:
	var unit: TranscendentUnit = UnitScript.new()
	unit.position = Vector2(100, 100)
	unit.configure(GameSessionScript.CARD_DEFINITIONS[1], "SLOT-15")
	get_root().add_child(unit)
	var left_enemy := _enemy_at(Vector2(40, 100))
	await process_frame

	unit.tick_attack(0.1, [left_enemy], null)
	if unit.visual_heading.x >= -0.9:
		_fail("UNIT_DIRECTION_VISUAL_FAIL: unit did not visually face the target on its left.")
		return
	if UnitSpriteLibrary.row_for_heading(unit.visual_heading) != UnitSpriteLibrary.ROW_LEFT:
		_fail("UNIT_DIRECTION_VISUAL_FAIL: left heading did not select the left sprite row.")
		return
	if unit.attack_flash <= 0.0 or unit.last_attack_target_local.x >= 0.0:
		_fail("UNIT_DIRECTION_VISUAL_FAIL: attack recovery pose did not retain target direction.")
		return

	left_enemy.settled = true
	var right_enemy := _enemy_at(Vector2(170, 100))
	unit.attack_cooldown = 0.0
	unit.tick_attack(0.1, [right_enemy], null)
	if unit.visual_heading.x <= 0.9:
		_fail("UNIT_DIRECTION_VISUAL_FAIL: unit did not turn back toward a target on its right.")
		return

	unit.queue_free()
	left_enemy.queue_free()
	right_enemy.queue_free()
	await process_frame
	print("UNIT_DIRECTION_VISUAL_PASS: target-facing rows and attack recovery direction are synchronized.")
	quit(0)
