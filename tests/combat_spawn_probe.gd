extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	main.session.select_card("CARD_SAILOR_S9")
	var deployed: Dictionary = main.session.try_deploy("SLOT-01")
	if not deployed.success:
		_fail("SPAWN_PROBE_FAIL: deploy failed.")
		return
	main._spawn_unit("SLOT-01", deployed.unit)

	main._start_wave()
	if main.session.phase != main.session.COMBAT or main.spawn_queue.is_empty() or not main.spawn_active:
		_fail("SPAWN_PROBE_FAIL: wave did not enter COMBAT with an active spawn queue.")
		return
	main.combat_intro_age = 0.0

	for _i in range(12):
		main._process(0.25)
		for enemy: Node in main.get_node("World/RuntimeEnemies").get_children():
			if enemy is TowerDefenseEnemy:
				enemy._process(0.25)
		await process_frame
		if main.wave_spawned_enemies > 0 or main.get_node("World/RuntimeEnemies").get_child_count() > 0:
			var runtime_enemy: TowerDefenseEnemy = main.get_node("World/RuntimeEnemies").get_child(0)
			if runtime_enemy.route_pressure_label.is_empty():
				_fail("SPAWN_PROBE_FAIL: spawned enemy is missing route pressure context.")
				return
			print("SPAWN_PROBE_PASS: combat wave enqueued and at least one enemy advanced through runtime spawn.")
			quit(0)
			return

	_fail("SPAWN_PROBE_FAIL: no enemy spawn evidence after deterministic combat stepping.")
