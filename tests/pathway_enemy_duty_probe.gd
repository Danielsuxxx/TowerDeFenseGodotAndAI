extends SceneTree

const UnitScene = preload("res://scenes/towers/transcendent_unit.tscn")
const EnemyScene = preload("res://scenes/enemies/enemy.tscn")
const PathwayRoster = preload("res://scripts/config/pathway_roster.gd")
const CombatRuntimeCoordinator = preload("res://scripts/services/combat_runtime_coordinator.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _build_unit(card_index: int) -> TranscendentUnit:
	var data: Dictionary = PathwayRoster.CARD_DEFINITIONS[card_index].duplicate(true)
	PathwayRoster.apply_sequence_state(data, 9)
	data["formation_attack_bonus"] = 1.0
	var unit: TranscendentUnit = UnitScene.instantiate()
	unit.configure(data, "SLOT-01")
	return unit

func _build_enemy(enemy_id: String) -> TowerDefenseEnemy:
	var definitions: Dictionary = CombatRuntimeCoordinator.new().enemy_definitions
	var enemy: TowerDefenseEnemy = EnemyScene.instantiate()
	enemy.configure(definitions[enemy_id], [Vector2.ZERO, Vector2(100, 0)])
	return enemy

func _damage(unit: TranscendentUnit, enemy_id: String) -> float:
	var enemy := _build_enemy(enemy_id)
	return float(unit._damage_against_target(enemy, null))

func _init() -> void:
	var sailor := _build_unit(0)
	var spectator := _build_unit(1)
	var hunter := _build_unit(2)
	var arbiter := _build_unit(3)
	var seer := _build_unit(4)

	if _damage(sailor, "fog_zombie") <= _damage(sailor, "iron_abomination"):
		_fail("PATHWAY_ENEMY_DUTY_FAIL: tyrant did not show better pressure into swarm targets.")
		return
	if _damage(spectator, "mirror_wraith") <= _damage(spectator, "fog_zombie"):
		_fail("PATHWAY_ENEMY_DUTY_FAIL: visionary did not prefer fast/control threats.")
		return
	if _damage(hunter, "ritual_berserker") <= _damage(hunter, "fog_zombie"):
		_fail("PATHWAY_ENEMY_DUTY_FAIL: red priest did not show better pressure into durable/boss threats.")
		return
	if _damage(arbiter, "corruption_preacher") <= _damage(arbiter, "fog_zombie"):
		_fail("PATHWAY_ENEMY_DUTY_FAIL: justiciar did not show better pressure into control threats.")
		return
	if _damage(seer, "ritual_berserker") <= _damage(seer, "fog_zombie"):
		_fail("PATHWAY_ENEMY_DUTY_FAIL: fool did not show better pressure into boss/control threats.")
		return

	print("PATHWAY_ENEMY_DUTY_PASS: pathways now react more distinctly to swarm, fast, durable, control, boss, and madness threat classes.")
	quit(0)
