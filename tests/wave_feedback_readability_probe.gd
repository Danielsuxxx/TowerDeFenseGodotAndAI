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

	main._start_wave()
	if not String(main.feedback).contains("Wave 1 begins"):
		_fail("WAVE_FEEDBACK_READABILITY_FAIL: wave start feedback did not surface wave intent.")
		return
	if not String(main.feedback).contains("Front test"):
		_fail("WAVE_FEEDBACK_READABILITY_FAIL: wave start feedback is missing the tactical title.")
		return
	var combat_hint := String(main._combat_tactical_hint())
	if not combat_hint.contains("Front test"):
		_fail("WAVE_FEEDBACK_READABILITY_FAIL: combat hint is missing the current tactical intent.")
		return

	main.session.resolve_enemy_reached_anchor()
	main.combat_state.current_wave_intent_title = "Front test"
	main._set_feedback("", main.warning)
	main._on_enemy_reached_anchor(main.combat_runtime.spawn_madness_enemy(Vector2(0, 0), Vector2(0, 0), main.ANCHOR_POSITION, {"id":"probe","invested_spirit":0,"sequence":9,"pathway":"tyrant","name":"Probe"}, main.get_node("World/RuntimeEnemies"), main._on_enemy_damaged, main._on_enemy_defeated, main._on_enemy_reached_anchor))
	if not String(main.feedback).contains("leaking"):
		_fail("WAVE_FEEDBACK_READABILITY_FAIL: anchor-hit feedback did not explain the leak state.")
		return

	print("WAVE_FEEDBACK_READABILITY_PASS: start, combat, and anchor-hit feedback now carry tactical readability.")
	quit(0)
