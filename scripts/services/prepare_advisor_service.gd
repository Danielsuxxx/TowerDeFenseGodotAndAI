class_name PrepareAdvisorService
extends RefCounted

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

static func build_advice(session: GameSession, slots: Array[Dictionary], wave_preview: Dictionary) -> Dictionary:
	if session.phase not in [GameSession.PREPARE, GameSession.WAVE_CLEAR]:
		return {}
	if wave_preview.is_empty():
		return {}

	var intercept_slots := 0
	var flank_slots := 0
	var weave_slots := 0
	var rear_slots := 0
	var anchor_slots := 0
	for slot_variant in slots:
		var slot: Dictionary = slot_variant
		var slot_id := String(slot["id"])
		if not session.slot_occupants.has(slot_id):
			continue
		var zone := String(slot.get("zone", ""))
		if zone == "INTERCEPT":
			intercept_slots += 1
		elif zone == "FLANK":
			flank_slots += 1
		elif zone == "WEAVE":
			weave_slots += 1
		elif zone == "REAR":
			rear_slots += 1
		elif zone == "ANCHOR":
			anchor_slots += 1

	var dominant_enemy_id := String(wave_preview.get("dominant_enemy_id", ""))
	var dominant_route := int(wave_preview.get("dominant_route", 1))
	var promotion_target := _best_promotion_target(session, dominant_enemy_id)
	if not promotion_target.is_empty():
		return promotion_target

	if dominant_enemy_id in ["ritual_berserker", "corruption_preacher"] and session.current_spirit < session.suppression_cost() + 20:
		return {
			"title": "灵性储备告急",
			"body": "Boss 或控制压力将至。留一笔镇压储备，可能比仓促多放一塔更救命。"
		}

	var deploy_target := _best_deploy_target(session, intercept_slots, flank_slots, weave_slots, rear_slots, anchor_slots, dominant_enemy_id, dominant_route)
	if not deploy_target.is_empty():
		return deploy_target

	return {
		"title": "阵型稳定",
		"body": "棋盘已铺开。利用这个窗口读懂下一波，从容调整。"
	}

static func _best_promotion_target(session: GameSession, dominant_enemy_id: String) -> Dictionary:
	if session.current_spirit <= 0:
		return {}
	var preferred_pathways := {
		"iron_abomination": ["red_priest", "justiciar"],
		"ritual_berserker": ["red_priest", "justiciar", "fool"],
		"mirror_wraith": ["visionary", "red_priest"],
		"fog_zombie": ["tyrant", "justiciar"],
		"corruption_preacher": ["visionary", "fool", "justiciar"]
	}
	var preferred: Array = preferred_pathways.get(dominant_enemy_id, [])
	for slot_id_variant in session.slot_occupants.keys():
		var slot_id := String(slot_id_variant)
		var unit: Dictionary = session.slot_occupants[slot_id]
		var preview := session.promotion_preview(slot_id)
		if preview.is_empty():
			continue
		if int(preview["cost"]) > session.current_spirit:
			continue
		if preferred.has(String(unit.get("pathway", ""))):
			return {
				"title": "晋升窗口：%s" % String(unit.get("name", "单位")),
				"body": "%s 在 %s 有一个恰逢其时的晋升窗口，赶在%s压力到达之前。" % [String(unit.get("name", "单位")), slot_id, _enemy_label(dominant_enemy_id)]
			}
	return {}

static func _best_deploy_target(session: GameSession, intercept_slots: int, flank_slots: int, weave_slots: int, rear_slots: int, anchor_slots: int, dominant_enemy_id: String, dominant_route: int) -> Dictionary:
	if session.hand.is_empty():
		return {}
	var route_label := BattlefieldLayout.route_pressure_label(dominant_route)
	var preferred_frontline := ["tyrant", "justiciar", "red_priest"]
	var preferred_backline := ["visionary", "fool"]
	if intercept_slots < 2:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if preferred_frontline.has(String(card.get("pathway", ""))):
				return {
					"title": "拦截线单薄",
					"body": "%s 可以补强拦截环，赶在%s压上棋盘之前。" % [String(card.get("name", "单位")), route_label]
				}
	if flank_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) == "red_priest":
				return {
					"title": "侧翼空门未补",
					"body": "%s 可以走侧击位收割残血，而不是站在正面硬顶。" % String(card.get("name", "单位"))
				}
	if weave_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["visionary", "fool", "justiciar"]:
				return {
					"title": "中路编织位闲置",
					"body": "%s 能让中路汇合口变成真正的控制层，而不是放任两路免费合流。" % String(card.get("name", "单位"))
				}
	if dominant_enemy_id == "mirror_wraith":
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["visionary", "red_priest"]:
				return {
					"title": "快速压力逼近",
					"body": "%s 能提升集火与收尾效率，应对来自%s的下一波快攻。" % [String(card.get("name", "单位")), route_label]
				}
	if dominant_route == 0 and flank_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["red_priest", "fool"]:
				return {
					"title": "北路压力需要侧翼解法",
					"body": "%s 从侧翼或编织位惩罚上路快速合流，比窝在后排更有效。" % String(card.get("name", "单位"))
				}
	if dominant_route == 1 and weave_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["visionary", "justiciar", "fool"]:
				return {
					"title": "南路压力呼唤中路编织",
					"body": "%s 放在中路汇合口价值更大——下路重装推进最终都会压向锚点。" % String(card.get("name", "单位"))
				}
	if dominant_enemy_id == "ritual_berserker":
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["red_priest", "justiciar", "fool"]:
				return {
					"title": "Boss 压力逼近",
					"body": "%s 能在 Boss 波开之前补上收割或控制。" % String(card.get("name", "单位"))
				}
	if anchor_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["justiciar", "fool", "visionary"]:
				return {
					"title": "锚点卫戍空虚",
					"body": "%s 能稳住锚点一侧，赶在%s压力落下之前。" % [String(card.get("name", "单位")), route_label]
				}
	if rear_slots < 2:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if preferred_backline.has(String(card.get("pathway", ""))):
				return {
					"title": "后排支援不足",
					"body": "%s 能加强拦截线身后的集火、预兆或收尾。" % String(card.get("name", "单位"))
				}
	return {
		"title": "棋盘仍有未尽之形",
		"body": "下一波开始前，你在前场、侧翼、编织和锚点卫戍上都还有铺开空间。"
	}

static func _enemy_label(enemy_id: String) -> String:
	match enemy_id:
		"fog_zombie":
			return "群怪"
		"mirror_wraith":
			return "快速"
		"iron_abomination":
			return "高耐久"
		"corruption_preacher":
			return "控制"
		"ritual_berserker":
			return "Boss"
	return "敌方"
