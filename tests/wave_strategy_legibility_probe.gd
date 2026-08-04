extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const MainScene = preload("res://scenes/main.tscn")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var session: GameSession = GameSessionScript.new()
	var first_preview := session.next_wave_preview()
	if String(first_preview.get("dominant_enemy_id", "")) != "fog_zombie":
		_fail("WAVE_STRATEGY_FAIL: wave 1 should still open on swarm pressure.")
		return
	if not String(first_preview.get("intent_hint", "")).contains("fast intruders"):
		_fail("WAVE_STRATEGY_FAIL: wave 1 intent should explain the swarm-plus-fast mix.")
		return

	session.wave = 1
	var second_preview := session.next_wave_preview()
	if String(second_preview.get("dominant_enemy_id", "")) != "fog_zombie":
		_fail("WAVE_STRATEGY_FAIL: wave 2 should remain swarm-led while introducing a control piece.")
		return
	if not String(second_preview.get("headline", "")).contains("Corruption Preachers x1"):
		_fail("WAVE_STRATEGY_FAIL: wave 2 headline should surface the control threat.")
		return

	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame
	var payload: Dictionary = main._hud_message_payload()
	if String(payload.get("source", "")) != "prepare_advice":
		_fail("WAVE_STRATEGY_FAIL: prepare state should surface formation advice by default.")
		return

	print("WAVE_STRATEGY_PASS: early waves now surface clearer enemy-role pressure and prepare advice.")
	quit(0)
