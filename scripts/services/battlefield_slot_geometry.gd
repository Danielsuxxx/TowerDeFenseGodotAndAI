class_name BattlefieldSlotGeometry
extends RefCounted

static func slot_center(slots: Array[Dictionary], slot_id: String) -> Vector2:
	for slot in slots:
		if String(slot["id"]) == slot_id:
			return Vector2(slot["center"])
	return Vector2.ZERO

static func closest_other_slot_center(slots: Array[Dictionary], slot_id: String) -> Vector2:
	var origin := slot_center(slots, slot_id)
	var best := Vector2.ZERO
	var best_distance := INF
	for other_slot in slots:
		if String(other_slot["id"]) == slot_id:
			continue
		var center: Vector2 = Vector2(other_slot["center"])
		var distance := origin.distance_squared_to(center)
		if distance < best_distance:
			best_distance = distance
			best = center
	return best
