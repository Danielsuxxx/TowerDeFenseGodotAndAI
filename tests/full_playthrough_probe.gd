extends SceneTree

## 全流程可玩性探针：模拟一个"合理但不完美"的玩家打满四波。
## 策略：备战期按优先级部署到灵性不足 30，然后给最早的单位升序列（保留 20 灵性应急）。
## 输出每波指标与最终结论，作为 M1 数值调校的基准线。固定种子保证确定性。

const MainScene = preload("res://scenes/main.tscn")

const SLOT_PRIORITY := [
	"SLOT-02", "SLOT-06", "SLOT-15", "SLOT-17", "SLOT-03", "SLOT-07",
	"SLOT-01", "SLOT-05", "SLOT-18", "SLOT-10", "SLOT-13", "SLOT-04", "SLOT-08", "SLOT-11", "SLOT-14"
]
const PROMOTE_RESERVE := 20
const MAX_STEPS_PER_WAVE := 600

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

func _player_prepare(main: Node) -> Dictionary:
	var session = main.session
	var deployed := 0
	var promoted := 0
	# 先升序列一次（灵性宽裕时），再铺开部署——贴近真实玩家的"投资核心位"思路
	for slot_id in SLOT_PRIORITY:
		if not session.slot_occupants.has(slot_id):
			continue
		var unit: Dictionary = session.slot_occupants[slot_id]
		if int(unit.get("sequence", 9)) != 9:
			continue
		var cost := int(session.PROMOTION_COSTS.get(9, 40))
		if session.current_spirit - cost < PROMOTE_RESERVE:
			continue
		session.select_unit(slot_id)
		var result: Dictionary = session.try_promote(slot_id)
		if bool(result.get("success", false)):
			promoted += 1
			if bool(result.get("madness", false)):
				main._remove_unit(slot_id)
				main._spawn_madness_enemy(slot_id, result["unit"])
		break
	# 部署：先按角色优先级排序手牌（阻挡水手 > 猎人 > 观众 > 仲裁 > 占卜），再按格位优先级
	var sorted_hand: Array = session.hand.duplicate()
	var order := {"CARD_SAILOR_S9": 0, "CARD_HUNTER_S9": 1, "CARD_MINDREADER_S9": 2, "CARD_JUDGE_S9": 3, "CARD_DIVINER_S9": 4}
	sorted_hand.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(order.get(String(a["id"]), 9)) < int(order.get(String(b["id"]), 9))
	)
	for card in sorted_hand:
		if session.current_spirit < session.DEPLOY_COST:
			break
		var placed := false
		for slot_id in SLOT_PRIORITY:
			if session.slot_occupants.has(slot_id):
				continue
			if _deploy(main, String(card["id"]), slot_id):
				deployed += 1
				placed = true
				break
		if not placed:
			break
	return {"deployed": deployed, "promoted": promoted}

func _run_wave(main: Node) -> Dictionary:
	main._start_wave()
	main.combat_intro_age = 0.0
	var steps := 0
	while steps < MAX_STEPS_PER_WAVE:
		_step_world(main, 0.25)
		await process_frame
		steps += 1
		if main.session.phase != main.session.COMBAT:
			break
	return {
		"wave": main.session.wave,
		"phase": main.session.phase,
		"killed": main.wave_killed_enemies,
		"leaked": main.wave_leaked_enemies,
		"total": main.wave_total_enemies,
		"spirit": main.session.current_spirit,
		"anchor": main.session.anchor_integrity,
		"sim_seconds": snappedf(steps * 0.25, 0.01)
	}

func _init() -> void:
	seed(20260805)
	var main: Node = MainScene.instantiate()
	root.add_child(main)
	await process_frame
	# This probe advances the simulation explicitly in fixed 0.25 s steps.
	# Disable inherited automatic processing so each awaited frame cannot inject
	# an extra machine-speed-dependent delta into main, units, enemies, or FX.
	main.process_mode = Node.PROCESS_MODE_DISABLED

	var report: Array[Dictionary] = []
	for wave_index in range(4):
		if main.session.phase == main.session.WAVE_CLEAR:
			main.session.acknowledge_wave_clear()
		var prep := _player_prepare(main)
		var outcome := await _run_wave(main)
		outcome["deployed"] = prep["deployed"]
		outcome["promoted"] = prep["promoted"]
		report.append(outcome)
		if main.session.phase == main.session.DEFEAT or main.session.phase == main.session.VICTORY:
			break

	print("PLAYTHROUGH_JSON_BEGIN")
	print("[")
	for i in range(report.size()):
		var r: Dictionary = report[i]
		var suffix := "," if i < report.size() - 1 else ""
		print("  {\"wave\": %d, \"phase\": \"%s\", \"deployed\": %d, \"promoted\": %d, \"killed\": %d, \"leaked\": %d, \"total\": %d, \"spirit\": %d, \"anchor\": %d, \"sim_seconds\": %.2f}%s" % [int(r["wave"]), String(r["phase"]), int(r["deployed"]), int(r["promoted"]), int(r["killed"]), int(r["leaked"]), int(r["total"]), int(r["spirit"]), int(r["anchor"]), float(r["sim_seconds"]), suffix])
	print("]")
	print("PLAYTHROUGH_JSON_END")

	var final_phase: String = main.session.phase
	var final_anchor: int = main.session.anchor_integrity
	print("PLAYTHROUGH_RESULT: phase=%s anchor=%d/10" % [final_phase, final_anchor])
	if final_phase == main.session.VICTORY:
		print("PLAYTHROUGH_PASS: default numbers are winnable with a reasonable policy.")
	else:
		print("PLAYTHROUGH_NOTE: policy run did not reach victory; tune numbers or policy.")
	# Audio players hold imported streams until their scene exits. Give runtime
	# subsystems one mixer turn to release resources before the probe terminates.
	main.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
