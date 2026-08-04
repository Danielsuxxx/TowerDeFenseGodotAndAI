extends RefCounted
class_name FormationOverlayRenderer

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

func draw(host: Node2D, slots: Array[Dictionary], slot_size: Vector2, session: GameSession, ui_font: Font, brass: Color, spirit: Color) -> void:
	if session.phase != GameSession.PREPARE:
		return
	_draw_zone_bands(host, slots, slot_size)
	_draw_cooperation_links(host, slots, session, spirit)
	_draw_slot_roles(host, slots, session, ui_font, brass, spirit)

func _draw_zone_bands(host: Node2D, slots: Array[Dictionary], slot_size: Vector2) -> void:
	for slot_variant in slots:
		var zone := String(slot_variant.get("zone", ""))
		var center: Vector2 = slot_variant["center"]
		var tint := Color(0.38, 0.60, 0.66, 0.035)
		match zone:
			"INTERCEPT":
				tint = Color(0.79, 0.58, 0.36, 0.05)
			"FLANK":
				tint = Color(0.68, 0.46, 0.34, 0.04)
			"WEAVE":
				tint = Color(0.42, 0.70, 0.72, 0.045)
			"REAR":
				tint = Color(0.36, 0.54, 0.72, 0.04)
			"ANCHOR":
				tint = Color(0.82, 0.74, 0.46, 0.05)
		host.draw_rect(Rect2(center - slot_size * 0.62, slot_size * 1.24), tint)

func _draw_cooperation_links(host: Node2D, slots: Array[Dictionary], session: GameSession, spirit: Color) -> void:
	for link in build_links(slots, session):
		var from_center: Vector2 = link["from"]
		var to_center: Vector2 = link["to"]
		var active := bool(link.get("active_synergy", false))
		var alpha := 0.20 if active else 0.09
		var width := 3.0 if active else 2.0
		host.draw_line(from_center, to_center, Color(spirit.r, spirit.g, spirit.b, alpha), width, false)
		host.draw_circle(from_center.lerp(to_center, 0.5), 4.0 if active else 3.0, Color(spirit.r, spirit.g, spirit.b, alpha + 0.10))

func _draw_slot_roles(host: Node2D, slots: Array[Dictionary], session: GameSession, ui_font: Font, brass: Color, spirit: Color) -> void:
	for slot_variant in slots:
		var slot_id := String(slot_variant["id"])
		var center: Vector2 = slot_variant["center"]
		if not session.slot_occupants.has(slot_id) and slot_id != session.selected_slot_id:
			continue
		var role_text := BattlefieldLayout.slot_zone_label(slot_id)
		var color := Color("#8dcad1")
		if role_text == "FRONT":
			color = Color("#cfb282")
		elif role_text == "ANCHOR":
			color = brass
		if slot_id == session.selected_slot_id:
			color = spirit
		host.draw_string(ui_font, center + Vector2(-28, -42), role_text, HORIZONTAL_ALIGNMENT_LEFT, 56, 11, color)
		if session.slot_occupants.has(slot_id):
			var unit: Dictionary = session.slot_occupants[slot_id]
			if bool(unit.get("cooperation", false)):
				host.draw_string(ui_font, center + Vector2(-36, 44), "LINKED", HORIZONTAL_ALIGNMENT_LEFT, 72, 11, spirit)

func build_links(slots: Array[Dictionary], session: GameSession) -> Array[Dictionary]:
	var links: Array[Dictionary] = []
	for slot_variant in slots:
		var slot_id := String(slot_variant["id"])
		if not session.slot_occupants.has(slot_id):
			continue
		var unit: Dictionary = session.slot_occupants[slot_id]
		var center: Vector2 = slot_variant["center"]
		for other_variant in slots:
			var other_id := String(other_variant["id"])
			if other_id <= slot_id:
				continue
			if not session.slot_occupants.has(other_id):
				continue
			if not BattlefieldLayout.are_linked_slots(slot_id, other_id):
				continue
			var other_center: Vector2 = other_variant["center"]
			var other_unit: Dictionary = session.slot_occupants[other_id]
			var same_pathway := String(other_unit.get("pathway", "")) == String(unit.get("pathway", ""))
			links.append({
				"from": center,
				"to": other_center,
				"active_synergy": same_pathway and bool(unit.get("cooperation", false))
			})
	return links
