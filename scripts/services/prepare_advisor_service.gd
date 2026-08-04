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
			"title": "Spirit reserve under pressure",
			"body": "Boss or control pressure is coming. A reserve for suppression may matter more than one more rushed deploy."
		}

	var deploy_target := _best_deploy_target(session, intercept_slots, flank_slots, weave_slots, rear_slots, anchor_slots, dominant_enemy_id, dominant_route)
	if not deploy_target.is_empty():
		return deploy_target

	return {
		"title": "Formation stable",
		"body": "The board is online. Use this window to read the next wave and adjust at your pace."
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
				"title": "Promotion window: %s" % String(unit.get("name", "unit")),
				"body": "%s in %s has a timely upgrade window before %s pressure arrives." % [String(unit.get("name", "unit")), slot_id, _enemy_label(dominant_enemy_id)]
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
					"title": "Intercept line looks thin",
					"body": "%s would reinforce the intercept ring before %s hits the board." % [String(card.get("name", "unit")), route_label]
				}
	if flank_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) == "red_priest":
				return {
					"title": "A flank angle is still open",
					"body": "%s can take a side-hit lane and cash in on weakened enemies instead of standing in the plain front." % String(card.get("name", "unit"))
				}
	if weave_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["visionary", "fool", "justiciar"]:
				return {
					"title": "The center weave is unused",
					"body": "%s would turn the middle crossing into a real control layer instead of leaving both routes to merge for free." % String(card.get("name", "unit"))
				}
	if dominant_enemy_id == "mirror_wraith":
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["visionary", "red_priest"]:
				return {
					"title": "Fast pressure incoming",
					"body": "%s would improve focus fire and cleanup against the next fast wave from %s." % [String(card.get("name", "unit")), route_label]
				}
	if dominant_route == 0 and flank_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["red_priest", "fool"]:
				return {
					"title": "North pressure wants a side answer",
					"body": "%s can punish the faster upper-lane merge better from a flank or weave lane than from a plain back slot." % String(card.get("name", "unit"))
				}
	if dominant_route == 1 and weave_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["visionary", "justiciar", "fool"]:
				return {
					"title": "South pressure wants the center weave",
					"body": "%s would matter more in the center crossing, where the heavier lower-lane push finally compresses toward the anchor." % String(card.get("name", "unit"))
				}
	if dominant_enemy_id == "ritual_berserker":
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["red_priest", "justiciar", "fool"]:
				return {
					"title": "Boss pressure incoming",
					"body": "%s would add finish power or control before the boss wave starts." % String(card.get("name", "unit"))
				}
	if anchor_slots < 1:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if String(card.get("pathway", "")) in ["justiciar", "fool", "visionary"]:
				return {
					"title": "Anchor ward is exposed",
					"body": "%s would stabilize the anchor side before %s pressure lands." % [String(card.get("name", "unit")), route_label]
				}
	if rear_slots < 2:
		for card_variant in session.hand:
			var card: Dictionary = card_variant
			if preferred_backline.has(String(card.get("pathway", ""))):
				return {
					"title": "Rear support is light",
					"body": "%s would strengthen focus, omen, or cleanup behind the intercept line." % String(card.get("name", "unit"))
				}
	return {
		"title": "Board still has unexplored shape",
		"body": "You still have room to widen the board across front, flank, weave, and anchor duties before the next wave begins."
	}

static func _enemy_label(enemy_id: String) -> String:
	match enemy_id:
		"fog_zombie":
			return "swarm"
		"mirror_wraith":
			return "fast"
		"iron_abomination":
			return "durable"
		"corruption_preacher":
			return "control"
		"ritual_berserker":
			return "boss"
	return "enemy"
