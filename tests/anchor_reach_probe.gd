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
		"move_speed": 420.0,
		"reward": 5,
		"color": Color("#9baeb2")
	}

	main._start_wave()
	main.spawn_queue.clear()
	main.spawn_queue.append({"id":"fog_zombie", "route":0})
	main.spawn_active = true
	main.spawn_elapsed = 0.8

	# Fixed simulation steps keep this probe independent of headless frame rate.
	for _i in range(32):
		main._process(0.25)
		for enemy: Node in main.get_node("World/RuntimeEnemies").get_children():
			if enemy is TowerDefenseEnemy:
				enemy._process(0.25)
		await process_frame
		if main.session.phase == main.session.WAVE_CLEAR:
			break

	assert(main.session.anchor_integrity == main.session.INITIAL_ANCHOR_INTEGRITY - 1)
	assert(main.session.phase == main.session.WAVE_CLEAR)
	assert(main.get_node("World/RuntimeEnemies").get_child_count() == 0)
	print("ANCHOR_PROBE_PASS: enemy reached anchor and wave settled.")
	quit(0)
