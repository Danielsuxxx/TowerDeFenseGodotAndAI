extends SceneTree

const EnemyScript = preload("res://scripts/entities/enemy.gd")
const UnitScript = preload("res://scripts/entities/transcendent_unit.gd")
const PathwayRoster = preload("res://scripts/config/pathway_roster.gd")
const BattlefieldStanceService = preload("res://scripts/services/battlefield_stance_service.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _unit_for(card_index: int, slot_id: String, position_x: float) -> TranscendentUnit:
	var data: Dictionary = PathwayRoster.CARD_DEFINITIONS[card_index].duplicate(true)
	data["sequence"] = 9
	PathwayRoster.apply_sequence_state(data, 9)
	data = BattlefieldStanceService.apply_stance(data, slot_id)
	var unit := UnitScript.new()
	unit.position = Vector2(position_x, 0)
	unit.configure(data, slot_id)
	return unit

func _enemy_with_pressure(enemy_id: String, pressure_kind: String) -> TowerDefenseEnemy:
	var definition := {
		"id": enemy_id,
		"max_health": 200.0,
		"move_speed": 40.0,
		"reward": 0,
		"color": Color("#9baeb2"),
		"traits": ["durable"] if enemy_id == "iron_abomination" else ["fast"]
	}
	var enemy := EnemyScript.new()
	enemy.configure(definition, [Vector2(80, 0), Vector2(120, 0)], {
		"label": pressure_kind,
		"kind": pressure_kind
	})
	return enemy

func _damage_done(unit: TranscendentUnit, enemy: TowerDefenseEnemy) -> float:
	var before := enemy.health
	unit.tick_attack(2.0, [enemy], null)
	return before - enemy.health

func _init() -> void:
	var north_enemy := _enemy_with_pressure("mirror_wraith", "north_pressure")
	if north_enemy.speed <= 40.0 or not north_enemy.has_trait("fast"):
		_fail("PRESSURE_TACTICS_FAIL: north pressure did not become a faster pressure profile.")
		return

	var south_enemy := _enemy_with_pressure("iron_abomination", "south_pressure")
	if south_enemy.max_health <= 200.0 or not south_enemy.has_trait("durable"):
		_fail("PRESSURE_TACTICS_FAIL: south pressure did not become a heavier pressure profile.")
		return

	var hunter_flank := _unit_for(2, "SLOT-04", 0.0)
	var hunter_front := _unit_for(2, "SLOT-03", 0.0)
	var heavy_target_for_flank := _enemy_with_pressure("iron_abomination", "south_pressure")
	heavy_target_for_flank.position = Vector2(90, 0)
	var heavy_target_for_front := _enemy_with_pressure("iron_abomination", "south_pressure")
	heavy_target_for_front.position = Vector2(90, 0)
	var flank_damage := _damage_done(hunter_flank, heavy_target_for_flank)
	var front_damage := _damage_done(hunter_front, heavy_target_for_front)
	if flank_damage <= front_damage:
		_fail("PRESSURE_TACTICS_FAIL: flank hunter did not outperform a plain front hunter into south pressure.")
		return

	var spectator_weave := _unit_for(1, "SLOT-15", 0.0)
	var spectator_rear := _unit_for(1, "SLOT-10", 0.0)
	var south_focus_a := _enemy_with_pressure("corruption_preacher", "south_pressure")
	south_focus_a.position = Vector2(90, 0)
	var south_focus_b := _enemy_with_pressure("corruption_preacher", "south_pressure")
	south_focus_b.position = Vector2(90, 0)
	spectator_weave.tick_attack(2.0, [south_focus_a], south_focus_a)
	spectator_rear.tick_attack(2.0, [south_focus_b], south_focus_b)
	if south_focus_a.exposed_multiplier <= south_focus_b.exposed_multiplier:
		_fail("PRESSURE_TACTICS_FAIL: weave spectator did not create stronger pressure reading on south pressure.")
		return

	hunter_flank.queue_free()
	hunter_front.queue_free()
	spectator_weave.queue_free()
	spectator_rear.queue_free()
	north_enemy.queue_free()
	south_enemy.queue_free()
	heavy_target_for_flank.queue_free()
	heavy_target_for_front.queue_free()
	south_focus_a.queue_free()
	south_focus_b.queue_free()
	await process_frame

	print("PRESSURE_TACTICS_PASS: route pressure now changes enemy profiles and makes slot duties tactically distinct.")
	quit(0)
