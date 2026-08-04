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

	main.session.select_card("CARD_HUNTER_S9")
	var deployed: Dictionary = main.session.try_deploy("SLOT-02")
	if not deployed.success:
		_fail("COMBAT_RESOLVE_FAIL: deploy failed.")
		return
	main._spawn_unit("SLOT-02", deployed.unit)

	var spirit_before_wave: int = main.session.current_spirit
	main._start_wave()
	main.spawn_queue.clear()
	main.spawn_queue.append({"id":"fog_zombie", "route":0})
	main.spawn_active = true
	main.spawn_elapsed = 0.8
	main.combat_intro_age = 0.0

	for _i in range(60):
		main._process(0.25)
		for enemy: Node in main.get_node("World/RuntimeEnemies").get_children():
			if enemy is TowerDefenseEnemy:
				enemy._process(0.25)
		await process_frame
		if main.session.phase == main.session.WAVE_CLEAR:
			if main.session.current_spirit <= spirit_before_wave:
				_fail("COMBAT_RESOLVE_FAIL: wave cleared without spirit gain.")
				return
			if main.session.anchor_integrity != main.session.INITIAL_ANCHOR_INTEGRITY:
				_fail("COMBAT_RESOLVE_FAIL: anchor integrity changed during a supposed clean resolve.")
				return
			if main.get_node("World/RuntimeEnemies").get_child_count() != 0:
				_fail("COMBAT_RESOLVE_FAIL: wave settled while runtime enemies still existed.")
				return
			print("COMBAT_RESOLVE_PASS: unit killed enemy and wave settled.")
			quit(0)
			return

	_fail("COMBAT_RESOLVE_FAIL: wave did not settle within deterministic combat stepping.")
