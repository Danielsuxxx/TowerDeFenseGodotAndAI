extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _promote_to_seven(session: GameSession, slot_id: String) -> void:
	session.select_unit(slot_id)
	var first := session.try_promote(slot_id, 0.99)
	if not bool(first["success"]):
		_fail("PROMOTION_TENSION_FAIL: first promotion failed for %s." % slot_id)
	var second := session.try_promote(slot_id, 0.99)
	if not bool(second["success"]):
		_fail("PROMOTION_TENSION_FAIL: second promotion failed for %s." % slot_id)

func _build_session(adjacent_card_id: String) -> GameSession:
	var session: GameSession = GameSessionScript.new()
	session.current_spirit = 999
	session.select_card("CARD_HUNTER_S9")
	var primary := session.try_deploy("SLOT-01")
	if not bool(primary["success"]):
		_fail("PROMOTION_TENSION_FAIL: primary deploy failed.")
	session.select_card(adjacent_card_id)
	var support := session.try_deploy("SLOT-02")
	if not bool(support["success"]):
		_fail("PROMOTION_TENSION_FAIL: support deploy failed.")
	if adjacent_card_id == "CARD_DIVINER_S9":
		session.select_unit("SLOT-02")
		var support_promotion := session.try_promote("SLOT-02", 0.99)
		if not bool(support_promotion["success"]):
			_fail("PROMOTION_TENSION_FAIL: fate support promotion failed.")
	_promote_to_seven(session, "SLOT-01")
	return session

func _init() -> void:
	seed(20260803)

	var baseline: GameSession = _build_session("CARD_JUDGE_S9")
	var baseline_preview := baseline.promotion_preview("SLOT-01")
	if int(round(float(baseline_preview.get("formation_guard", 0.0)) * 100.0)) < 8:
		_fail("PROMOTION_TENSION_FAIL: adjacent support did not create formation guard.")
		return

	var damaged_anchor: GameSession = _build_session("CARD_JUDGE_S9")
	damaged_anchor.anchor_integrity = 8
	var damaged_preview := damaged_anchor.promotion_preview("SLOT-01")
	if float(damaged_preview["anchor_pressure"]) <= 0.0:
		_fail("PROMOTION_TENSION_FAIL: anchor damage did not add promotion pressure.")
		return
	if float(damaged_preview["rate"]) <= float(baseline_preview["rate"]):
		_fail("PROMOTION_TENSION_FAIL: anchor pressure did not raise promotion risk.")
		return

	var fate_support: GameSession = _build_session("CARD_DIVINER_S9")
	fate_support.anchor_integrity = 8
	var fate_preview := fate_support.promotion_preview("SLOT-01")
	if float(fate_preview["fate_guard"]) <= 0.0:
		_fail("PROMOTION_TENSION_FAIL: Fool pathway support did not add fate guard.")
		return
	if float(fate_preview["rate"]) >= float(damaged_preview["rate"]):
		_fail("PROMOTION_TENSION_FAIL: fate guard did not lower pressured promotion risk.")
		return

	var suppress_cost := damaged_anchor.suppression_cost()
	if suppress_cost != damaged_anchor.SUPPRESSION_COST + 4:
		_fail("PROMOTION_TENSION_FAIL: suppression cost did not scale with anchor damage.")
		return

	print("PROMOTION_TENSION_PASS: anchor damage raises promotion/suppression pressure and fate support helps stabilize it.")
	quit(0)
