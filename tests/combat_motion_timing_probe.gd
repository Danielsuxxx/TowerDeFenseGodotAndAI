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
		"max_health": 500.0,
		"move_speed": 44.0,
		"reward": 0,
		"color": Color("#9baeb2")
	}, [pos, pos + Vector2(120, 0)])
	return enemy

func _init() -> void:
	var headings := [
		Vector2.RIGHT,
		Vector2(1, 1),
		Vector2.DOWN,
		Vector2(-1, 1),
		Vector2.LEFT,
		Vector2(-1, -1),
		Vector2.UP,
		Vector2(1, -1)
	]
	var sectors := {}
	for index in range(headings.size()):
		var pose := UnitSpriteLibrary.pose_for_heading(headings[index])
		var sector := int(pose["sector"])
		sectors[sector] = true
		if sector != index:
			_fail("COMBAT_MOTION_TIMING_FAIL: heading %d mapped to sector %d." % [index, sector])
			return
		if absf(float(pose["lean"])) > 0.04:
			_fail("COMBAT_MOTION_TIMING_FAIL: diagonal pose lean exceeds its readability bound.")
			return
	if sectors.size() != 8:
		_fail("COMBAT_MOTION_TIMING_FAIL: the runtime pose adapter does not cover eight sectors.")
		return

	var columns := [
		UnitSpriteLibrary.animation_column(0.0, 0.0, 0.8),
		UnitSpriteLibrary.animation_column(1.0, 0.0, 0.0),
		UnitSpriteLibrary.animation_column(0.6, 0.0, 0.0),
		UnitSpriteLibrary.animation_column(0.2, 0.0, 0.0)
	]
	if columns != [3, 4, 6, 7]:
		_fail("COMBAT_MOTION_TIMING_FAIL: anticipation/release/recovery columns are not distinct: %s." % [columns])
		return

	var unit: TranscendentUnit = UnitScript.new()
	unit.position = Vector2(100, 100)
	unit.configure(GameSessionScript.CARD_DEFINITIONS[1], "SLOT-15")
	var enemy := _enemy_at(Vector2(160, 100))
	get_root().add_child(unit)
	get_root().add_child(enemy)
	await process_frame
	unit.attack_cooldown = 0.10
	var health_before := enemy.health
	unit.tick_attack(0.05, [enemy], null)
	if unit.attack_windup <= 0.0:
		_fail("COMBAT_MOTION_TIMING_FAIL: cooldown did not produce a pre-fire anticipation pose.")
		return
	if enemy.health != health_before:
		_fail("COMBAT_MOTION_TIMING_FAIL: anticipation dealt damage before the existing cooldown elapsed.")
		return
	unit.tick_attack(0.06, [enemy], null)
	if enemy.health >= health_before or unit.attack_flash <= 0.0 or unit.attack_windup != 0.0:
		_fail("COMBAT_MOTION_TIMING_FAIL: release did not occur at the existing cooldown boundary.")
		return

	var anim_before := enemy.anim_time
	var position_before := enemy.position
	enemy.hit_react()
	enemy._process(0.02)
	if enemy.anim_time != anim_before:
		_fail("COMBAT_MOTION_TIMING_FAIL: target animation advanced during visual hit stop.")
		return
	if enemy.position == position_before:
		_fail("COMBAT_MOTION_TIMING_FAIL: visual hit stop paused logical path movement.")
		return
	if enemy.hit_stop_timer <= 0.0:
		_fail("COMBAT_MOTION_TIMING_FAIL: target-local hit stop ended too early.")
		return

	unit.queue_free()
	enemy.queue_free()
	await process_frame
	print("COMBAT_MOTION_TIMING_PASS: eight-sector poses, anticipation, release, recovery, and visual-only hit stop are deterministic.")
	quit(0)
