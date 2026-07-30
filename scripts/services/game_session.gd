class_name GameSession
extends RefCounted

signal changed

const PREPARE := "PREPARE"
const COMBAT := "COMBAT"
const WAVE_CLEAR := "WAVE_CLEAR"
const VICTORY := "VICTORY"
const DEFEAT := "DEFEAT"
const INITIAL_SPIRIT := 100
const INITIAL_ANCHOR_INTEGRITY := 10
const DEPLOY_COST := 30
const MAX_UNITS := 8
const WAVE_CLEAR_REWARD := 15
const SELL_REFUND_RATIO := 0.5
const SUPPRESSION_COST := 20
const PROMOTION_COSTS := {9: 40, 8: 70, 7: 110, 6: 160, 5: 230, 4: 320, 3: 440, 2: 600}
const MADNESS_RATES := {8: 0.02, 7: 0.05, 6: 0.10, 5: 0.20, 4: 0.35, 3: 0.45, 2: 0.60, 1: 0.80}

const CARD_DEFINITIONS := [
	{"id":"CARD_SAILOR_S9", "name":"水手", "pathway":"隐士", "silhouette":"sailor", "color":Color("#3d8fad"), "attack":18.0, "range_tiles":1.2, "attacks_per_second":0.85, "slows":true},
	{"id":"CARD_MINDREADER_S9", "name":"读心者", "pathway":"隐士", "silhouette":"reader", "color":Color("#80c6c6"), "attack":14.0, "range_tiles":3.0, "attacks_per_second":0.75, "slows":false},
	{"id":"CARD_HUNTER_S9", "name":"猎人", "pathway":"猎人", "silhouette":"hunter", "color":Color("#c86f58"), "attack":28.0, "range_tiles":3.5, "attacks_per_second":0.6, "slows":false},
	{"id":"CARD_JUDGE_S9", "name":"审判者", "pathway":"审判", "silhouette":"judge", "color":Color("#dec67a"), "attack":20.0, "range_tiles":2.5, "attacks_per_second":0.7, "slows":false},
	{"id":"CARD_DIVINER_S9", "name":"占卜家", "pathway":"占卜", "silhouette":"diviner", "color":Color("#aa91d1"), "attack":16.0, "range_tiles":3.0, "attacks_per_second":0.8, "slows":false}
]

const WAVE_DEFINITIONS := [
	[{"id":"fog_zombie", "count":10}],
	[{"id":"fog_zombie", "count":6}, {"id":"mirror_wraith", "count":4}],
	[{"id":"fog_zombie", "count":4}, {"id":"iron_abomination", "count":2}, {"id":"corruption_preacher", "count":1}],
	[{"id":"fog_zombie", "count":8}, {"id":"ritual_berserker", "count":1}]
]

var phase := PREPARE
var current_spirit := INITIAL_SPIRIT
var total_earned := INITIAL_SPIRIT
var total_spent := 0
var anchor_integrity := INITIAL_ANCHOR_INTEGRITY
var wave := 0
var hand: Array[Dictionary] = []
var selected_card_id := ""
var selected_slot_id := ""
var slot_occupants: Dictionary = {}
var event_log: Array[String] = []

func _init() -> void:
	reset()

func reset() -> void:
	phase = PREPARE
	current_spirit = INITIAL_SPIRIT
	total_earned = INITIAL_SPIRIT
	total_spent = 0
	anchor_integrity = INITIAL_ANCHOR_INTEGRITY
	wave = 0
	selected_card_id = ""
	selected_slot_id = ""
	slot_occupants.clear()
	hand.clear()
	for card in CARD_DEFINITIONS:
		hand.append(card.duplicate(true))
	event_log = ["准备期开始：选择一张非凡者卡牌，再点击空闲部署格。"]
	changed.emit()

func select_card(card_id: String) -> void:
	if phase != PREPARE:
		return
	for card in hand:
		if card.id == card_id:
			selected_card_id = card_id
			selected_slot_id = ""
			event_log.push_front("已选择「%s」，请选择部署格。" % card.name)
			changed.emit()
			return

func select_unit(slot_id: String) -> void:
	if slot_occupants.has(slot_id):
		selected_card_id = ""
		selected_slot_id = slot_id
		event_log.push_front("已选择 %s。按 U 升序列，按 S 出售。" % slot_occupants[slot_id].name)
		changed.emit()

func try_deploy(slot_id: String) -> Dictionary:
	var result := {"success": false, "reason": "未知错误"}
	if phase != PREPARE:
		result.reason = "当前不是准备期"
		return result
	if selected_card_id.is_empty():
		result.reason = "请先选择一张手牌"
		return result
	if slot_occupants.has(slot_id):
		result.reason = "该部署格已被占用"
		return result
	if slot_occupants.size() >= MAX_UNITS:
		result.reason = "已达到场上单位上限"
		return result
	if current_spirit < DEPLOY_COST:
		result.reason = "灵性不足"
		return result
	var card_index := _hand_index(selected_card_id)
	if card_index < 0:
		result.reason = "所选卡牌已不在手牌中"
		return result
	var unit: Dictionary = hand[card_index].duplicate(true)
	unit.sequence = 9
	unit.invested_spirit = DEPLOY_COST
	unit.madness = false
	unit.cooperation = false
	unit.slow_multiplier = 1.0
	current_spirit -= DEPLOY_COST
	total_spent += DEPLOY_COST
	hand.remove_at(card_index)
	slot_occupants[slot_id] = unit
	selected_card_id = ""
	selected_slot_id = slot_id
	_recalculate_cooperation()
	event_log.push_front("部署成功：%s 驻守 %s，消耗 30 灵性。" % [unit.name, slot_id])
	changed.emit()
	return {"success": true, "reason": "部署成功", "unit": unit}

func try_sell(slot_id: String) -> Dictionary:
	var result := {"success": false, "reason": "未知错误"}
	if phase != PREPARE:
		result.reason = "出售只允许在准备期"
		return result
	if not slot_occupants.has(slot_id):
		result.reason = "该部署格没有可出售单位"
		return result
	var unit: Dictionary = slot_occupants[slot_id]
	var refund := int(round(float(unit.invested_spirit) * SELL_REFUND_RATIO))
	slot_occupants.erase(slot_id)
	current_spirit += refund
	total_earned += refund
	selected_slot_id = ""
	_recalculate_cooperation()
	event_log.push_front("出售 %s，返还 %d 灵性。" % [unit.name, refund])
	changed.emit()
	return {"success": true, "reason": "出售成功", "refund": refund}

func try_promote(slot_id: String, roll: float = -1.0) -> Dictionary:
	var result := {"success": false, "reason": "未知错误", "madness": false}
	if phase != PREPARE:
		result.reason = "升序列只允许在准备期"
		return result
	if not slot_occupants.has(slot_id):
		result.reason = "请先选择场上单位"
		return result
	var unit: Dictionary = slot_occupants[slot_id]
	var sequence: int = unit.sequence
	if sequence <= 1:
		result.reason = "已经达到一序"
		return result
	var cost: int = PROMOTION_COSTS[sequence]
	if current_spirit < cost:
		result.reason = "灵性不足"
		return result
	var target_sequence := sequence - 1
	current_spirit -= cost
	total_spent += cost
	unit.invested_spirit += cost
	var rate := _madness_rate(slot_id, target_sequence)
	var resolved_roll := randf() if roll < 0.0 else roll
	if resolved_roll < rate:
		slot_occupants.erase(slot_id)
		selected_slot_id = ""
		_recalculate_cooperation()
		event_log.push_front("%s 升至 %d 序时失控（%.0f%%）。" % [unit.name, target_sequence, rate * 100.0])
		changed.emit()
		return {"success": true, "reason": "失控", "madness": true, "unit": unit, "target_sequence": target_sequence, "rate": rate}
	unit.sequence = target_sequence
	unit.attack *= 1.6
	unit.attacks_per_second *= 1.2
	slot_occupants[slot_id] = unit
	event_log.push_front("%s 稳定升至 %d 序（失控率 %.0f%%）。" % [unit.name, target_sequence, rate * 100.0])
	changed.emit()
	return {"success": true, "reason": "升序列成功", "madness": false, "unit": unit, "rate": rate}

func start_next_wave() -> Dictionary:
	if phase != PREPARE:
		return {"success": false, "reason": "当前不能开始波次"}
	if wave >= WAVE_DEFINITIONS.size():
		return {"success": false, "reason": "所有波次已完成"}
	wave += 1
	phase = COMBAT
	selected_card_id = ""
	event_log.push_front("第 %d 波开始：战斗期禁止部署、出售和升序列。" % wave)
	changed.emit()
	return {"success": true, "reason": "波次开始", "wave": wave, "definitions": WAVE_DEFINITIONS[wave - 1]}

func resolve_enemy_killed(reward: int) -> void:
	current_spirit += reward
	total_earned += reward
	event_log.push_front("敌人已击败，获得 %d 灵性。" % reward)
	changed.emit()

func resolve_enemy_reached_anchor() -> void:
	anchor_integrity = max(0, anchor_integrity - 1)
	if anchor_integrity <= 0:
		phase = DEFEAT
		event_log.push_front("现实锚点破碎：防线失守。")
	else:
		event_log.push_front("敌人抵达锚点，完整度 %d / %d。" % [anchor_integrity, INITIAL_ANCHOR_INTEGRITY])
	changed.emit()

func complete_wave() -> void:
	if phase != COMBAT:
		return
	current_spirit += WAVE_CLEAR_REWARD
	total_earned += WAVE_CLEAR_REWARD
	while hand.size() < CARD_DEFINITIONS.size():
		hand.append(CARD_DEFINITIONS[hand.size()].duplicate(true))
	if wave >= WAVE_DEFINITIONS.size():
		phase = VICTORY
		event_log.push_front("四波敌潮已清除：首轮胜利。")
	else:
		phase = WAVE_CLEAR
		event_log.push_front("第 %d 波结算：获得 15 灵性，手牌已补满。按空格继续。" % wave)
		phase = PREPARE
	changed.emit()

func selected_card() -> Dictionary:
	var index := _hand_index(selected_card_id)
	return hand[index] if index >= 0 else {}

func _hand_index(card_id: String) -> int:
	for index in hand.size():
		if hand[index].id == card_id:
			return index
	return -1

func _madness_rate(slot_id: String, target_sequence: int) -> float:
	var neighbors := 0
	for other_slot in slot_occupants:
		if other_slot != slot_id and _are_orthogonal_neighbors(slot_id, other_slot):
			neighbors += 1
	return clamp(float(MADNESS_RATES[target_sequence]) - neighbors * 0.08, 0.05, 0.80)

func _recalculate_cooperation() -> void:
	for slot_id in slot_occupants:
		var unit: Dictionary = slot_occupants[slot_id]
		unit.cooperation = false
		unit.slow_multiplier = 1.0
		for other_slot in slot_occupants:
			if other_slot != slot_id and _are_orthogonal_neighbors(slot_id, other_slot):
				var other: Dictionary = slot_occupants[other_slot]
				if unit.pathway == other.pathway and unit.slows:
					unit.cooperation = true
					unit.slow_multiplier = 1.15
		slot_occupants[slot_id] = unit

func _are_orthogonal_neighbors(a: String, b: String) -> bool:
	var ai := int(a.get_slice("-", 1)) - 1
	var bi := int(b.get_slice("-", 1)) - 1
	var ar := ai / 5
	var ac := ai % 5
	var br := bi / 5
	var bc := bi % 5
	return abs(ar - br) + abs(ac - bc) == 1
