extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	main.session.select_card("CARD_HUNTER_S9")
	var first_unit: Dictionary = main.session.try_deploy("SLOT-04")
	if not bool(first_unit.success):
		_fail("MADNESS_ACTION_FAIL: deploy failed.")
		return
	main._spawn_unit("SLOT-04", first_unit.unit)

	main.session.current_spirit = 999
	main.session.select_unit("SLOT-04")
	main._activate_action("promote", 0.0)
	await process_frame
	await process_frame

	if main.units_by_slot.has("SLOT-04"):
		_fail("MADNESS_ACTION_FAIL: tower visual survived the madness promotion through the UI action path.")
		return
	var unit_node_found := false
	for child in main.get_node("World/RuntimeUnits").get_children():
		if is_instance_valid(child) and not child.is_queued_for_deletion():
			unit_node_found = true
	if unit_node_found:
		_fail("MADNESS_ACTION_FAIL: a unit node is still alive in RuntimeUnits after madness.")
		return

	var enemies := main.get_node("World/RuntimeEnemies").get_children()
	if enemies.size() != 1:
		_fail("MADNESS_ACTION_FAIL: expected exactly one madness enemy, found %d." % enemies.size())
		return
	var enemy: TowerDefenseEnemy = enemies[0]
	if not enemy.is_madness():
		_fail("MADNESS_ACTION_FAIL: spawned enemy is not flagged as madness.")
		return
	var slot_center := BattlefieldLayout.tile_center(Vector2i(3, 1))
	if enemy.position.distance_to(slot_center) > 200.0:
		_fail("MADNESS_ACTION_FAIL: madness enemy spawned at %s, far from its origin slot %s." % [enemy.position, slot_center])
		return

	print("MADNESS_ACTION_PASS: UI promote action removes the tower and spawns the madness enemy at the origin slot.")
	quit(0)
