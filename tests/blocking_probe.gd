extends SceneTree

const EnemyScript = preload("res://scripts/entities/enemy.gd")
const UnitScript = preload("res://scripts/entities/transcendent_unit.gd")
const PathwayRoster = preload("res://scripts/config/pathway_roster.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _make_enemy(position: Vector2) -> TowerDefenseEnemy:
	var enemy := EnemyScript.new()
	enemy.configure({
		"id": "fog_zombie",
		"max_health": 999.0,
		"move_speed": 120.0,
		"reward": 0,
		"color": Color("#9baeb2"),
		"traits": ["swarm"]
	}, [position, position + Vector2(120, 0)])
	enemy.position = position
	return enemy

func _make_unit(card: Dictionary, slot_id: String, position: Vector2) -> TranscendentUnit:
	var unit := UnitScript.new()
	unit.position = position
	var data := card.duplicate(true)
	PathwayRoster.apply_sequence_state(data, 9)
	data["facing"] = "left"
	data["effective_block_count"] = int(data.get("block_count", 0))
	data["effective_range_tiles"] = float(data.get("range_tiles", 0.0))
	data["effective_attack_speed"] = float(data.get("attacks_per_second", 0.0))
	unit.configure(data, slot_id)
	return unit

func _init() -> void:
	var sailor := _make_unit(PathwayRoster.CARD_DEFINITIONS[0], "SLOT-03", Vector2(520, 360))
	var front_enemy := _make_enemy(Vector2(500, 360))
	sailor.tick_attack(0.25, [front_enemy], null)
	if front_enemy.blocked_by_slot_id != "SLOT-03":
		_fail("BLOCKING_PROBE_FAIL: melee unit did not apply block.")
		return
	front_enemy._process(0.10)
	if front_enemy.blocked_by_slot_id != "SLOT-03":
		_fail("BLOCKING_PROBE_FAIL: melee block did not persist through the expected block window.")
		return

	var seer := _make_unit(PathwayRoster.CARD_DEFINITIONS[4], "SLOT-07", Vector2(692, 320))
	var ranged_enemy := _make_enemy(Vector2(660, 320))
	seer.tick_attack(0.25, [ranged_enemy], null)
	ranged_enemy._process(0.10)
	if ranged_enemy.blocked_by_slot_id == "SLOT-07":
		_fail("BLOCKING_PROBE_FAIL: ranged unit should not apply block.")
		return

	sailor.queue_free()
	seer.queue_free()
	front_enemy.queue_free()
	ranged_enemy.queue_free()
	await process_frame

	print("BLOCKING_PROBE_PASS: melee units block and ranged units do not.")
	quit(0)
