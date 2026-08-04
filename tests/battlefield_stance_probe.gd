extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _deploy(session: GameSession, card_id: String, slot_id: String) -> Dictionary:
	session.select_card(card_id)
	var result := session.try_deploy(slot_id)
	if not bool(result["success"]):
		_fail("BATTLEFIELD_STANCE_FAIL: deploy failed for %s in %s." % [card_id, slot_id])
	return session.slot_occupants[slot_id]

func _init() -> void:
	var session: GameSession = GameSessionScript.new()
	session.current_spirit = 999

	var sailor_front := _deploy(session, "CARD_SAILOR_S9", "SLOT-03")
	var spectator_back := _deploy(session, "CARD_MINDREADER_S9", "SLOT-10")
	var hunter_flank := _deploy(session, "CARD_HUNTER_S9", "SLOT-04")
	var arbiter_anchor := _deploy(session, "CARD_JUDGE_S9", "SLOT-17")
	var seer_back := _deploy(session, "CARD_DIVINER_S9", "SLOT-15")

	if String(sailor_front.get("stance_label", "")) != "Intercept Surge":
		_fail("BATTLEFIELD_STANCE_FAIL: sailor frontline stance not applied.")
		return
	if int(sailor_front.get("effective_block_count", 0)) <= int(sailor_front.get("block_count", 0)):
		_fail("BATTLEFIELD_STANCE_FAIL: sailor frontline hold bonus not applied.")
		return
	if String(spectator_back.get("stance_label", "")) != "Rear Reading":
		_fail("BATTLEFIELD_STANCE_FAIL: spectator backline stance not applied.")
		return
	if int(spectator_back.get("suppression_discount", 0)) < 1:
		_fail("BATTLEFIELD_STANCE_FAIL: spectator backline support bonus not applied.")
		return
	if String(hunter_flank.get("stance_label", "")) != "Flank Hunt":
		_fail("BATTLEFIELD_STANCE_FAIL: hunter flank stance not applied.")
		return
	if float(hunter_flank.get("execute_bonus", 1.0)) <= 1.75:
		_fail("BATTLEFIELD_STANCE_FAIL: hunter flank execute bonus not applied.")
		return
	if String(arbiter_anchor.get("stance_label", "")) != "Anchor Ward":
		_fail("BATTLEFIELD_STANCE_FAIL: arbiter anchor stance not applied.")
		return
	if float(arbiter_anchor.get("madness_bonus", 1.0)) <= 1.35 or int(arbiter_anchor.get("effective_block_count", 0)) <= int(arbiter_anchor.get("block_count", 0)):
		_fail("BATTLEFIELD_STANCE_FAIL: arbiter anchor-side madness bonus not applied.")
		return
	if String(seer_back.get("stance_label", "")) != "Weave Divination":
		_fail("BATTLEFIELD_STANCE_FAIL: seer backline stance not applied.")
		return
	if float(seer_back.get("stance_fate_guard_bonus", 0.0)) <= 0.0:
		_fail("BATTLEFIELD_STANCE_FAIL: seer backline fate guard bonus not applied.")
		return

	print("BATTLEFIELD_STANCE_PASS: pathway stances now make frontline, backline, flank, and anchor-side placement meaningfully different.")
	quit(0)
