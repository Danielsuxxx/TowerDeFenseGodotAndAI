extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _step_world(main: Node, delta: float) -> void:
	main._process(delta)
	for enemy: Node in main.get_node("World/RuntimeEnemies").get_children():
		if enemy is TowerDefenseEnemy:
			enemy._process(delta)

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	main.session.select_card("CARD_HUNTER_S9")
	var deployed: Dictionary = main.session.try_deploy("SLOT-04")
	if not deployed.success:
		_fail("MADNESS_SUPPRESSION_FAIL: deploy failed.")
		return
	main._spawn_unit("SLOT-04", deployed.unit)

	main.session.current_spirit = 999
	main.session.select_unit("SLOT-04")
	var promotion: Dictionary = main.session.try_promote("SLOT-04", 0.0)
	if not promotion.success or not promotion.madness:
		_fail("MADNESS_SUPPRESSION_FAIL: forced madness promotion did not occur.")
		return

	main._remove_unit("SLOT-04")
	main._spawn_madness_enemy("SLOT-04", promotion.unit)
	await process_frame

	if main.get_node("World/RuntimeEnemies").get_child_count() != 1:
		_fail("MADNESS_SUPPRESSION_FAIL: madness enemy was not spawned.")
		return

	var madness_enemy := main.get_node("World/RuntimeEnemies").get_child(0)
	if not (madness_enemy is TowerDefenseEnemy):
		_fail("MADNESS_SUPPRESSION_FAIL: runtime madness enemy type mismatch.")
		return

	main.session.phase = main.session.COMBAT
	main.focused_enemy = madness_enemy
	var spirit_before: int = main.session.current_spirit
	main._activate_action("suppress")
	await process_frame

	if main.session.current_spirit != spirit_before - main.session.SUPPRESSION_COST:
		_fail("MADNESS_SUPPRESSION_FAIL: suppression did not spend exactly 20 spirit.")
		return
	if main.wave_suppressed_enemies != 1:
		_fail("MADNESS_SUPPRESSION_FAIL: suppression counter did not increment.")
		return

	_step_world(main, 0.25)
	await process_frame

	if main.get_node("World/RuntimeEnemies").get_child_count() != 0:
		_fail("MADNESS_SUPPRESSION_FAIL: madness enemy still existed after suppression.")
		return
	if main.wave_spirit_gained != 0:
		_fail("MADNESS_SUPPRESSION_FAIL: suppression incorrectly granted enemy reward.")
		return

	print("MADNESS_SUPPRESSION_PASS: focused madness enemy was suppressed for 20 spirit without reward payout.")
	quit(0)

