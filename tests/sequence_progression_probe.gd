extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	seed(20260802)
	var session: GameSession = GameSessionScript.new()
	session.current_spirit = 999

	session.select_card("CARD_SAILOR_S9")
	var sailor := session.try_deploy("SLOT-01")
	if not bool(sailor["success"]):
		_fail("SEQUENCE_PROGRESSION_FAIL: sailor deploy failed.")
		return
	session.select_unit("SLOT-01")
	var sailor_8 := session.try_promote("SLOT-01", 0.99)
	if not bool(sailor_8["success"]) or String(sailor_8["unit"]["name"]) != "暴怒之民":
		_fail("SEQUENCE_PROGRESSION_FAIL: 水手未晋升为暴怒之民。")
		return
	var sailor_7 := session.try_promote("SLOT-01", 0.99)
	if not bool(sailor_7["success"]) or String(sailor_7["unit"]["name"]) != "航海家":
		_fail("SEQUENCE_PROGRESSION_FAIL: 暴怒之民未晋升为航海家。")
		return
	if float(sailor_7["unit"].get("storm_bounce_ratio", 0.0)) <= 0.0:
		_fail("SEQUENCE_PROGRESSION_FAIL: Seafarer did not gain storm bounce pressure.")
		return

	session.select_card("CARD_MINDREADER_S9")
	var spectator := session.try_deploy("SLOT-02")
	if not bool(spectator["success"]):
		_fail("SEQUENCE_PROGRESSION_FAIL: spectator deploy failed.")
		return
	session.select_unit("SLOT-02")
	var spectator_8 := session.try_promote("SLOT-02", 0.99)
	if not bool(spectator_8["success"]) or String(spectator_8["unit"]["name"]) != "读心者":
		_fail("SEQUENCE_PROGRESSION_FAIL: 观众未晋升为读心者。")
		return
	var spectator_7 := session.try_promote("SLOT-02", 0.99)
	if not bool(spectator_7["success"]) or String(spectator_7["unit"]["name"]) != "心理医生":
		_fail("SEQUENCE_PROGRESSION_FAIL: 读心者未晋升为心理医生。")
		return
	if int(spectator_7["unit"].get("suppression_discount", 0)) < 4:
		_fail("SEQUENCE_PROGRESSION_FAIL: Psychiatrist did not gain full suppression discount.")
		return

	session.select_card("CARD_HUNTER_S9")
	var hunter := session.try_deploy("SLOT-03")
	if not bool(hunter["success"]):
		_fail("SEQUENCE_PROGRESSION_FAIL: hunter deploy failed.")
		return
	session.select_unit("SLOT-03")
	session.try_promote("SLOT-03", 0.99)
	var hunter_7 := session.try_promote("SLOT-03", 0.99)
	if not bool(hunter_7["success"]) or String(hunter_7["unit"]["name"]) != "纵火家":
		_fail("SEQUENCE_PROGRESSION_FAIL: 猎人途径未晋升为纵火家。")
		return
	if float(hunter_7["unit"].get("flame_burst_ratio", 0.0)) <= 0.0:
		_fail("SEQUENCE_PROGRESSION_FAIL: Pyromaniac did not gain flame burst.")
		return

	session.select_card("CARD_JUDGE_S9")
	var arbiter := session.try_deploy("SLOT-04")
	if not bool(arbiter["success"]):
		_fail("SEQUENCE_PROGRESSION_FAIL: arbiter deploy failed.")
		return
	session.select_unit("SLOT-04")
	session.try_promote("SLOT-04", 0.99)
	var arbiter_7 := session.try_promote("SLOT-04", 0.99)
	if not bool(arbiter_7["success"]) or String(arbiter_7["unit"]["name"]) != "审讯者":
		_fail("SEQUENCE_PROGRESSION_FAIL: 仲裁人途径未晋升为审讯者。")
		return
	if float(arbiter_7["unit"].get("splash_ratio", 0.0)) <= 0.0:
		_fail("SEQUENCE_PROGRESSION_FAIL: Interrogator did not gain ripple verdict damage.")
		return

	session.select_card("CARD_DIVINER_S9")
	var seer := session.try_deploy("SLOT-05")
	if not bool(seer["success"]):
		_fail("SEQUENCE_PROGRESSION_FAIL: seer deploy failed.")
		return
	session.select_unit("SLOT-05")
	session.try_promote("SLOT-05", 0.99)
	var seer_7 := session.try_promote("SLOT-05", 0.99)
	if not bool(seer_7["success"]) or String(seer_7["unit"]["name"]) != "魔术师":
		_fail("SEQUENCE_PROGRESSION_FAIL: 占卜家途径未晋升为魔术师。")
		return
	if float(seer_7["unit"].get("fate_bonus", 1.0)) <= 1.0:
		_fail("SEQUENCE_PROGRESSION_FAIL: Magician did not gain stronger fate pressure.")
		return

	print("SEQUENCE_PROGRESSION_PASS: all five pathways gain visible 8->7 gameplay shifts.")
	quit(0)
