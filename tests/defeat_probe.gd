extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _init() -> void:
	seed(20260731)
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	main.enemy_definitions["fog_zombie"] = {
		"id": "fog_zombie",
		"max_health": 72.0,
		"move_speed": 480.0,
		"reward": 0,
		"color": Color("#9baeb2")
	}

	for _wave_index in range(main.session.WAVE_DEFINITIONS.size()):
		main._start_wave()
		main.spawn_queue.clear()
		for i in range(main.session.anchor_integrity):
			main.spawn_queue.append({"id":"fog_zombie", "route":i % main.ENEMY_ROUTES.size()})
		main.spawn_active = true
		main.spawn_elapsed = 0.8

		# Fixed simulation steps keep defeat verification deterministic in headless mode.
		for _i in range(80):
			main._process(0.25)
			for enemy: Node in main.get_node("World/RuntimeEnemies").get_children():
				if enemy is TowerDefenseEnemy:
					enemy._process(0.25)
			await process_frame
			if main.session.phase == main.session.DEFEAT:
				break
			if main.session.phase == main.session.WAVE_CLEAR:
				break

		if main.session.phase == main.session.DEFEAT:
			break
		if main.session.phase == main.session.WAVE_CLEAR:
			var advanced: Dictionary = main.session.acknowledge_wave_clear()
			assert(advanced.success)

	assert(main.session.phase == main.session.DEFEAT)
	assert(main.session.anchor_integrity == 0)
	print("DEFEAT_PROBE_PASS: full run reached defeat.")
	quit(0)
