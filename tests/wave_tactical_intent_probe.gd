extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var session: GameSession = GameSessionScript.new()

	var wave_1 := session.next_wave_preview()
	if String(wave_1.get("intent_id", "")) != "front_test":
		_fail("WAVE_TACTICAL_INTENT_FAIL: wave 1 intent id mismatch.")
		return
	if int(wave_1.get("dominant_route", -1)) != 0:
		_fail("WAVE_TACTICAL_INTENT_FAIL: wave 1 should lean north/front.")
		return

	session.wave = 1
	var wave_2 := session.next_wave_preview()
	if String(wave_2.get("intent_id", "")) != "flank_test":
		_fail("WAVE_TACTICAL_INTENT_FAIL: wave 2 intent id mismatch.")
		return
	if not String(wave_2.get("intent_hint", "")).to_lower().contains("side"):
		_fail("WAVE_TACTICAL_INTENT_FAIL: wave 2 intent hint should signal side play.")
		return

	session.wave = 2
	var wave_3 := session.next_wave_preview()
	if String(wave_3.get("intent_id", "")) != "weave_test":
		_fail("WAVE_TACTICAL_INTENT_FAIL: wave 3 intent id mismatch.")
		return
	if int(wave_3.get("dominant_route", -1)) != 1:
		_fail("WAVE_TACTICAL_INTENT_FAIL: wave 3 should lean south/weave.")
		return

	session.wave = 3
	var wave_4 := session.next_wave_preview()
	if String(wave_4.get("intent_id", "")) != "anchor_test":
		_fail("WAVE_TACTICAL_INTENT_FAIL: wave 4 intent id mismatch.")
		return
	if not String(wave_4.get("intent_hint", "")).to_lower().contains("anchor"):
		_fail("WAVE_TACTICAL_INTENT_FAIL: wave 4 intent hint should signal anchor defense.")
		return

	print("WAVE_TACTICAL_INTENT_PASS: four-wave slice now carries front, flank, weave, and anchor tactical identities.")
	quit(0)
