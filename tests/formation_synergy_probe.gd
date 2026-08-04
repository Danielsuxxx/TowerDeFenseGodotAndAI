extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const EnemyScript = preload("res://scripts/entities/enemy.gd")
const UnitScript = preload("res://scripts/entities/transcendent_unit.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _spawn_enemy() -> TowerDefenseEnemy:
	var enemy: TowerDefenseEnemy = EnemyScript.new()
	enemy.configure({
		"id": "fog_zombie",
		"max_health": 500.0,
		"move_speed": 0.0,
		"reward": 0,
		"color": Color("#9baeb2")
	}, [Vector2(40, 0), Vector2(120, 0)])
	return enemy

func _spawn_unit(card: Dictionary, slot_id: String) -> TranscendentUnit:
	var unit := UnitScript.new()
	unit.position = Vector2.ZERO
	unit.configure(card, slot_id)
	return unit

func _init() -> void:
	var session: GameSession = GameSessionScript.new()
	session.current_spirit = 999

	session.select_card("CARD_HUNTER_S9")
	var hunter := session.try_deploy("SLOT-03")
	if not bool(hunter["success"]):
		_fail("FORMATION_SYNERGY_FAIL: hunter deploy failed.")
		return
	session.select_card("CARD_MINDREADER_S9")
	var spectator := session.try_deploy("SLOT-04")
	if not bool(spectator["success"]):
		_fail("FORMATION_SYNERGY_FAIL: spectator deploy failed.")
		return

	var linked_hunter: Dictionary = session.slot_occupants["SLOT-03"]
	var linked_spectator: Dictionary = session.slot_occupants["SLOT-04"]
	if int(linked_hunter.get("linked_allies", 0)) < 1:
		_fail("FORMATION_SYNERGY_FAIL: linked ally count did not register.")
		return
	if float(linked_hunter.get("formation_attack_bonus", 1.0)) <= 1.0:
		_fail("FORMATION_SYNERGY_FAIL: universal formation bonus did not register.")
		return

	var enemy_a := _spawn_enemy()
	var enemy_b := _spawn_enemy()
	var linked_unit := _spawn_unit(linked_hunter, "SLOT-03")
	var isolated_unit := _spawn_unit(GameSession.CARD_DEFINITIONS[2], "SLOT-08")

	linked_unit.tick_attack(2.0, [enemy_a], null)
	isolated_unit.tick_attack(2.0, [enemy_b], null)

	if enemy_a.health >= enemy_b.health:
		_fail("FORMATION_SYNERGY_FAIL: linked unit did not outperform isolated baseline.")
		return

	linked_unit.queue_free()
	isolated_unit.queue_free()
	enemy_a.queue_free()
	enemy_b.queue_free()
	await process_frame

	print("FORMATION_SYNERGY_PASS: adjacent allies now grant a reachable baseline formation bonus.")
	quit(0)
