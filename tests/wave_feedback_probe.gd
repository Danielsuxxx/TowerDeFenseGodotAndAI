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

	main.enemy_definitions["fog_zombie"] = {
		"id": "fog_zombie",
		"max_health": 18.0,
		"move_speed": 16.0,
		"reward": 5,
		"color": Color("#9baeb2")
	}

	main.session.current_spirit = 999
	main.session.select_card("CARD_HUNTER_S9")
	var hunter: Dictionary = main.session.try_deploy("SLOT-04")
	if not hunter.success:
		_fail("WAVE_FEEDBACK_FAIL: hunter deploy failed.")
		return
	main._spawn_unit("SLOT-04", hunter.unit)

	main.session.select_card("CARD_MINDREADER_S9")
	var spectator: Dictionary = main.session.try_deploy("SLOT-15")
	if not spectator.success:
		_fail("WAVE_FEEDBACK_FAIL: spectator deploy failed.")
		return
	main._spawn_unit("SLOT-15", spectator.unit)

	main._start_wave()
	main.spawn_queue.clear()
	main.spawn_queue.append({"id":"fog_zombie", "route":0})
	main.wave_total_enemies = 1
	main.spawn_active = true
	main.spawn_elapsed = 0.8
	main.combat_intro_age = 0.0

	for _i in range(120):
		main._process(0.25)
		for enemy: Node in main.get_node("World/RuntimeEnemies").get_children():
			if enemy is TowerDefenseEnemy:
				enemy._process(0.25)
		await process_frame
		if main.session.phase == main.session.WAVE_CLEAR:
			if main.wave_total_enemies != 1:
				_fail("WAVE_FEEDBACK_FAIL: total enemy count did not stay at 1.")
				return
			if main.wave_spawned_enemies != 1:
				_fail("WAVE_FEEDBACK_FAIL: spawned counter did not record the runtime enemy.")
				return
			if main.wave_killed_enemies != 1 or main.wave_leaked_enemies != 0:
				_fail("WAVE_FEEDBACK_FAIL: defeated/leaked counters did not match the resolved wave.")
				return
			if main.wave_spirit_gained != 5:
				_fail("WAVE_FEEDBACK_FAIL: spirit gain counter did not match enemy reward.")
				return
			if String(main.last_wave_summary).is_empty():
				_fail("WAVE_FEEDBACK_FAIL: last-wave summary was empty after settlement.")
				return
			print("WAVE_FEEDBACK_PASS: presentation counters and summary match the resolved wave.")
			quit(0)
			return

	_fail("WAVE_FEEDBACK_FAIL: wave did not settle within deterministic combat stepping.")
