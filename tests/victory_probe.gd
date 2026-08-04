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
	seed(20260731)
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	# 注意：本探针用低血量敌人做"完整四波流程"的结构验证（快速、确定）。
	# 数值平衡权威是 full_playthrough_probe.gd——它用默认数值模拟真实策略通关。
	main.enemy_definitions["fog_zombie"] = {
		"id": "fog_zombie",
		"max_health": 12.0,
		"move_speed": 12.0,
		"reward": 5,
		"color": Color("#9baeb2")
	}
	main.enemy_definitions["mirror_wraith"] = {
		"id": "mirror_wraith",
		"max_health": 14.0,
		"move_speed": 12.0,
		"reward": 6,
		"color": Color("#b7a9d4")
	}
	main.enemy_definitions["iron_abomination"] = {
		"id": "iron_abomination",
		"max_health": 18.0,
		"move_speed": 10.0,
		"reward": 8,
		"color": Color("#958a77")
	}
	main.enemy_definitions["corruption_preacher"] = {
		"id": "corruption_preacher",
		"max_health": 16.0,
		"move_speed": 10.0,
		"reward": 8,
		"color": Color("#9f6174")
	}
	main.enemy_definitions["ritual_berserker"] = {
		"id": "ritual_berserker",
		"max_health": 24.0,
		"move_speed": 10.0,
		"reward": 12,
		"color": Color("#bc4f4f")
	}

	main.session.current_spirit = 999

	main.session.select_card("CARD_SAILOR_S9")
	var sailor: Dictionary = main.session.try_deploy("SLOT-03")
	if not sailor.success:
		_fail("VICTORY_PROBE_FAIL: sailor deploy failed.")
		return
	main._spawn_unit("SLOT-03", sailor.unit)

	main.session.select_card("CARD_HUNTER_S9")
	var hunter: Dictionary = main.session.try_deploy("SLOT-04")
	if not hunter.success:
		_fail("VICTORY_PROBE_FAIL: hunter deploy failed.")
		return
	main._spawn_unit("SLOT-04", hunter.unit)

	main.session.select_card("CARD_MINDREADER_S9")
	var spectator: Dictionary = main.session.try_deploy("SLOT-15")
	if not spectator.success:
		_fail("VICTORY_PROBE_FAIL: spectator deploy failed.")
		return
	main._spawn_unit("SLOT-15", spectator.unit)

	main.session.select_card("CARD_JUDGE_S9")
	var judge: Dictionary = main.session.try_deploy("SLOT-17")
	if not judge.success:
		_fail("VICTORY_PROBE_FAIL: judge deploy failed.")
		return
	main._spawn_unit("SLOT-17", judge.unit)

	for wave_index in range(main.session.WAVE_DEFINITIONS.size()):
		main._start_wave()
		main.combat_intro_age = 0.0
		for _i in range(240):
			_step_world(main, 0.25)
			await process_frame
			if main.session.phase == main.session.WAVE_CLEAR or main.session.phase == main.session.VICTORY:
				break
		if wave_index < main.session.WAVE_DEFINITIONS.size() - 1:
			if main.session.phase != main.session.WAVE_CLEAR:
				_fail("VICTORY_PROBE_FAIL: wave %d did not settle into WAVE_CLEAR." % [wave_index + 1])
				return
			var advanced: Dictionary = main.session.acknowledge_wave_clear()
			if not advanced.success or main.session.phase != main.session.PREPARE:
				_fail("VICTORY_PROBE_FAIL: wave %d clear could not advance back to PREPARE." % [wave_index + 1])
				return

	if main.session.phase != main.session.VICTORY:
		_fail("VICTORY_PROBE_FAIL: full run did not reach VICTORY.")
		return
	if main.session.anchor_integrity <= 0:
		_fail("VICTORY_PROBE_FAIL: victory run exhausted the anchor.")
		return
	print("VICTORY_PROBE_PASS: full run reached victory.")
	quit(0)
