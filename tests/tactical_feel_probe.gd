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

func _deploy(main: Node, card_id: String, slot_id: String) -> bool:
	main.session.select_card(card_id)
	var result: Dictionary = main.session.try_deploy(slot_id)
	if not bool(result.get("success", false)):
		return false
	main._spawn_unit(slot_id, result["unit"])
	return true

func _run_scenario(scenario_id: String, deployments: Array) -> Dictionary:
	seed(20260804)
	var main: Node = MainScene.instantiate()
	root.add_child(main)
	await process_frame

	main.session.current_spirit = 999
	for deployment_variant in deployments:
		var deployment: Dictionary = deployment_variant
		if not _deploy(main, String(deployment["card"]), String(deployment["slot"])):
			root.remove_child(main)
			main.free()
			_fail("TACTICAL_FEEL_FAIL: %s could not deploy %s to %s." % [scenario_id, String(deployment["card"]), String(deployment["slot"])])
			return {}

	var damage_dealt: Array[float] = [0.0]
	var tracked_enemies: Dictionary = {}
	main._start_wave()
	main.combat_intro_age = 0.0
	var steps: int = 0
	while steps < 400:
		_step_world(main, 0.25)
		for enemy: Node in main.get_node("World/RuntimeEnemies").get_children():
			if enemy is TowerDefenseEnemy and not tracked_enemies.has(enemy.get_instance_id()):
				tracked_enemies[enemy.get_instance_id()] = true
				enemy.damaged.connect(func(_e: TowerDefenseEnemy, amount: float) -> void: damage_dealt[0] += amount)
		await process_frame
		steps += 1
		if main.session.phase == main.session.WAVE_CLEAR or main.session.phase == main.session.DEFEAT or main.session.phase == main.session.VICTORY:
			break

	var outcome := {
		"scenario": scenario_id,
		"phase": main.session.phase,
		"sim_seconds": snappedf(steps * 0.25, 0.01),
		"total": main.wave_total_enemies,
		"spawned": main.wave_spawned_enemies,
		"killed": main.wave_killed_enemies,
		"leaked": main.wave_leaked_enemies,
		"damage_dealt": snappedf(damage_dealt[0], 0.1),
		"spirit_gained": main.wave_spirit_gained,
		"anchor_integrity": main.session.anchor_integrity
	}
	root.remove_child(main)
	main.free()
	await process_frame
	return outcome

func _init() -> void:
	var outcomes: Array[Dictionary] = []
	outcomes.append(await _run_scenario("no_defense", []))
	outcomes.append(await _run_scenario("front_intercept", [
		{"card": "CARD_SAILOR_S9", "slot": "SLOT-02"},
		{"card": "CARD_HUNTER_S9", "slot": "SLOT-06"}
	]))
	outcomes.append(await _run_scenario("merge_weave", [
		{"card": "CARD_SAILOR_S9", "slot": "SLOT-15"},
		{"card": "CARD_HUNTER_S9", "slot": "SLOT-17"}
	]))
	outcomes.append(await _run_scenario("rear_highground", [
		{"card": "CARD_SAILOR_S9", "slot": "SLOT-10"},
		{"card": "CARD_HUNTER_S9", "slot": "SLOT-13"}
	]))

	print("TACTICAL_FEEL_JSON_BEGIN")
	print("[")
	for index in range(outcomes.size()):
		var outcome: Dictionary = outcomes[index]
		var suffix := "," if index < outcomes.size() - 1 else ""
		print("  {\"scenario\": \"%s\", \"phase\": %d, \"sim_seconds\": %.2f, \"total\": %d, \"killed\": %d, \"leaked\": %d, \"damage_dealt\": %.1f, \"spirit_gained\": %d, \"anchor_integrity\": %d}%s" % [String(outcome["scenario"]), int(outcome["phase"]), float(outcome["sim_seconds"]), int(outcome["total"]), int(outcome["killed"]), int(outcome["leaked"]), float(outcome["damage_dealt"]), int(outcome["spirit_gained"]), int(outcome["anchor_integrity"]), suffix])
	print("]")
	print("TACTICAL_FEEL_JSON_END")

	var distinct_kills := {}
	for outcome_variant in outcomes:
		var outcome: Dictionary = outcome_variant
		distinct_kills["%d/%d" % [int(outcome["killed"]), int(outcome["leaked"])]] = true
	if distinct_kills.size() <= 1:
		_fail("TACTICAL_FEEL_FAIL: all deployment positions produced identical outcomes; the grid offers no positional leverage.")
		return
	print("TACTICAL_FEEL_PASS: deployment position changes combat outcomes; distinct kill/leak profiles = %d." % distinct_kills.size())
	quit(0)
