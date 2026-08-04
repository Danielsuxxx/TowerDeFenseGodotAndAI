extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const EnemyScript = preload("res://scripts/entities/enemy.gd")
const UnitScript = preload("res://scripts/entities/transcendent_unit.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	seed(20260802)
	var session: GameSession = GameSessionScript.new()
	session.current_spirit = 999

	session.select_card("CARD_MINDREADER_S9")
	var spectator := session.try_deploy("SLOT-02")
	if not bool(spectator["success"]):
		_fail("ROLE_IDENTITY_FAIL: spectator deploy failed.")
		return
	var spectator_promo_1 := session.try_promote("SLOT-02", 0.99)
	if not bool(spectator_promo_1["success"]):
		_fail("ROLE_IDENTITY_FAIL: spectator first promotion failed.")
		return
	var spectator_promo_2 := session.try_promote("SLOT-02", 0.99)
	if not bool(spectator_promo_2["success"]):
		_fail("ROLE_IDENTITY_FAIL: spectator second promotion failed.")
		return

	session.select_card("CARD_HUNTER_S9")
	var hunter := session.try_deploy("SLOT-03")
	if not bool(hunter["success"]):
		_fail("ROLE_IDENTITY_FAIL: hunter deploy failed.")
		return

	var hunter_unit: Dictionary = session.slot_occupants["SLOT-03"]
	hunter_unit["sequence"] = 4
	session.slot_occupants["SLOT-03"] = hunter_unit
	var preview := session.promotion_preview("SLOT-03")
	if preview.is_empty() or int(preview["cost"]) != 320:
		_fail("ROLE_IDENTITY_FAIL: promotion preview missing or incorrect.")
		return
	if int(round(float(preview["rate"]) * 100.0)) >= 30:
		_fail("ROLE_IDENTITY_FAIL: adjacent spectator did not calm promotion risk enough.")
		return
	if session.suppression_cost() != 16:
		_fail("ROLE_IDENTITY_FAIL: spectator suppression discount was not applied.")
		return

	var enemy: TowerDefenseEnemy = EnemyScript.new()
	enemy.configure({
		"id": "fog_zombie",
		"max_health": 100.0,
		"move_speed": 40.0,
		"reward": 0,
		"color": Color("#9baeb2")
	}, [Vector2(40, 0), Vector2(120, 0)])

	var sailor_unit := UnitScript.new()
	sailor_unit.position = Vector2.ZERO
	sailor_unit.configure(GameSession.CARD_DEFINITIONS[0], "SLOT-01")
	sailor_unit.tick_attack(0.25, [enemy], null)
	if enemy.slow_multiplier >= 1.0:
		_fail("ROLE_IDENTITY_FAIL: sailor did not apply a slow.")
		return

	var seer_unit := UnitScript.new()
	seer_unit.position = Vector2.ZERO
	seer_unit.configure(GameSession.CARD_DEFINITIONS[4], "SLOT-02")
	seer_unit.tick_attack(0.25, [enemy], null)
	if enemy.exposed_multiplier <= 1.0:
		_fail("ROLE_IDENTITY_FAIL: seer did not apply omen exposure.")
		return

	sailor_unit.queue_free()
	seer_unit.queue_free()
	enemy.queue_free()
	await process_frame

	print("ROLE_IDENTITY_PASS: calm support, suppression discount, storm drag, and omen differences are active.")
	quit(0)
