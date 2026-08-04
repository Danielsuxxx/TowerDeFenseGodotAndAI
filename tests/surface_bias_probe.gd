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
		_fail("SURFACE_BIAS_FAIL: deploy failed for %s in %s." % [card_id, slot_id])
	return session.slot_occupants[slot_id]

func _init() -> void:
	var session: GameSession = GameSessionScript.new()
	session.current_spirit = 999

	var ground_sailor := _deploy(session, "CARD_SAILOR_S9", "SLOT-03")
	var high_spectator := _deploy(session, "CARD_MINDREADER_S9", "SLOT-11")
	var ground_hunter := _deploy(session, "CARD_HUNTER_S9", "SLOT-04")
	var high_seer := _deploy(session, "CARD_DIVINER_S9", "SLOT-14")

	session.select_card("CARD_JUDGE_S9")
	var off_surface_judge_result := session.try_deploy("SLOT-10")
	if not bool(off_surface_judge_result["success"]):
		_fail("SURFACE_BIAS_FAIL: judge off-surface deploy should still be allowed.")
		return
	var off_surface_judge: Dictionary = session.slot_occupants["SLOT-10"]

	if int(ground_sailor.get("effective_block_count", 0)) <= int(ground_sailor.get("block_count", 0)):
		_fail("SURFACE_BIAS_FAIL: preferred-surface sailor did not gain block value.")
		return
	if float(high_spectator.get("effective_range_tiles", 0.0)) <= float(high_spectator.get("range_tiles", 0.0)):
		_fail("SURFACE_BIAS_FAIL: preferred-surface spectator did not gain range value.")
		return
	if float(high_seer.get("effective_range_tiles", 0.0)) <= float(high_seer.get("range_tiles", 0.0)):
		_fail("SURFACE_BIAS_FAIL: preferred-surface seer did not gain range value.")
		return
	if float(ground_hunter.get("effective_attack_speed", 0.0)) <= float(ground_hunter.get("attacks_per_second", 0.0)):
		_fail("SURFACE_BIAS_FAIL: preferred-surface hunter did not gain attack speed.")
		return
	if int(off_surface_judge.get("effective_block_count", 99)) >= int(off_surface_judge.get("block_count", 0)):
		_fail("SURFACE_BIAS_FAIL: off-surface judge did not lose block efficiency.")
		return

	print("SURFACE_BIAS_PASS: preferred surfaces strengthen sequences while off-surface deployment remains possible.")
	quit(0)
