extends RefCounted
class_name BattlefieldRenderer

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const BattlefieldTokenRenderer = preload("res://scripts/ui/battlefield_token_renderer.gd")

var token_renderer := BattlefieldTokenRenderer.new()

func draw_background(host: Node2D, map_background: Texture2D, view_size: Vector2, session: GameSession, combat_state: CombatState) -> void:
	if map_background != null:
		host.draw_texture_rect(map_background, Rect2(Vector2.ZERO, view_size), false)
	else:
		host.draw_rect(Rect2(Vector2.ZERO, view_size), Color("#101920"))
		host.draw_rect(Rect2(Vector2.ZERO, view_size), Color(0.09, 0.14, 0.18, 0.84))
	host.draw_rect(Rect2(Vector2.ZERO, view_size), Color(0.03, 0.08, 0.11, 0.14))
	var danger_ratio := 1.0 - float(session.anchor_integrity) / float(GameSession.INITIAL_ANCHOR_INTEGRITY)
	if danger_ratio > 0.0 or combat_state.anchor_danger_flash > 0.0:
		var overlay_alpha: float = 0.10 * danger_ratio + 0.16 * combat_state.anchor_danger_flash
		host.draw_rect(Rect2(Vector2.ZERO, view_size), Color(0.30, 0.05, 0.08, overlay_alpha))

func draw_grid_board(host: Node2D, ui_font: Font, slots: Array[Dictionary], session: GameSession, hover_slot_id: String, brass: Color, brass_dark: Color, spirit: Color, tile_terrain_active: bool = false) -> void:
	var board_rect := BattlefieldLayout.board_rect()
	if tile_terrain_active:
		host.draw_rect(board_rect.grow(4), Color("#35505b"), false, 3.0)
	else:
		host.draw_rect(board_rect.grow(12), Color("#081117"))
		host.draw_rect(board_rect.grow(4), Color("#17232b"))
		host.draw_rect(board_rect, Color("#0d171d"))
		host.draw_rect(board_rect, Color("#35505b"), false, 3.0)
	var slot_by_tile := {}
	for slot_variant in slots:
		var slot: Dictionary = slot_variant
		slot_by_tile[BattlefieldLayout.tile_key(slot["tile"])] = slot
	var route_tiles := BattlefieldLayout.route_tile_key_set()
	var blocked_tiles := BattlefieldLayout.blocked_tile_key_set()
	var direction_map := BattlefieldLayout.route_direction_map()
	var route_flow_alpha := 0.12 if session.phase == GameSession.COMBAT else (0.36 if not session.selected_card_id.is_empty() else 0.20)
	for row in range(BattlefieldLayout.GRID_ROWS):
		for column in range(BattlefieldLayout.GRID_COLUMNS):
			var tile := Vector2i(column, row)
			var tile_key := BattlefieldLayout.tile_key(tile)
			var rect := BattlefieldLayout.tile_rect(tile)
			var inner := rect.grow(-5)
			var border := Color("#21343d")
			var fill := Color("#142028")
			var inset := Color("#111a21")
			if route_tiles.has(tile_key):
				fill = Color("#293740")
				inset = Color("#334852")
				border = Color("#6f98a5")
				if column >= 6:
					fill = Color("#33423f")
					inset = Color("#3f5350")
					border = Color("#d2b46e")
			elif blocked_tiles.has(tile_key):
				fill = Color("#1a1618")
				inset = Color("#241d21")
				border = Color("#6d4d58")
			elif slot_by_tile.has(tile_key):
				var slot: Dictionary = slot_by_tile[tile_key]
				if String(slot["surface"]) == "highground":
					fill = Color("#213547")
					inset = Color("#2a4358")
					border = Color("#74abc0")
				else:
					fill = Color("#32413b")
					inset = Color("#3d5249")
					border = Color("#cfb179")
			if not tile_terrain_active:
				host.draw_rect(rect, border, false, 2.0)
				host.draw_rect(inner, fill)
				host.draw_rect(inner.grow(-8), inset)
			if route_tiles.has(tile_key):
				token_renderer.draw_route_flow(host, rect, Vector2i(direction_map.get(tile_key, Vector2i.RIGHT)), route_flow_alpha)
			elif blocked_tiles.has(tile_key):
				if not tile_terrain_active:
					_draw_blocked_tile(host, rect)
			elif slot_by_tile.has(tile_key):
				var slot_id := String(slot_by_tile[tile_key]["id"])
				var occupied := session.slot_occupants.has(slot_id)
				var badge_alpha := 0.08 if session.phase == GameSession.COMBAT else (0.88 if not session.selected_card_id.is_empty() and not occupied else 0.28)
				token_renderer.draw_deploy_badge(host, rect, String(slot_by_tile[tile_key]["surface"]), ui_font, badge_alpha)
			elif not tile_terrain_active:
				host.draw_circle(rect.get_center(), 2.0, Color("#22313a"))
				host.draw_rect(Rect2(rect.get_center() - Vector2(12, 1), Vector2(24, 2)), Color("#21313a"))
	if session.phase == GameSession.PREPARE and not session.selected_card_id.is_empty() and not hover_slot_id.is_empty():
		var selected_card := session.selected_card()
		if not selected_card.is_empty():
			var preview_center := _slot_center(slots, hover_slot_id)
			host.draw_circle(preview_center, float(selected_card["range_tiles"]) * BattlefieldLayout.TILE_SIZE.x, Color(spirit.r, spirit.g, spirit.b, 0.08))
			host.draw_arc(preview_center, float(selected_card["range_tiles"]) * BattlefieldLayout.TILE_SIZE.x, 0.0, TAU, 48, Color(spirit.r, spirit.g, spirit.b, 0.46), 1.5)

func draw_routes(host: Node2D, ingress_points: Dictionary, enemy_routes: Array, route_spawn_flash: Array[float], route_entry: Color) -> void:
	for ingress_id in ingress_points:
		var entry: Vector2 = ingress_points[ingress_id]
		host.draw_circle(entry, 11.0, route_entry)
		host.draw_circle(entry, 6.0, Color(0.76, 0.53, 0.72, 0.34))
	for route_index in range(enemy_routes.size()):
		if route_spawn_flash[route_index] <= 0.0:
			continue
		var flash: float = route_spawn_flash[route_index]
		var flash_entry: Vector2 = enemy_routes[route_index][0]
		host.draw_circle(flash_entry, 22.0 + 14.0 * (1.0 - flash), Color(0.89, 0.78, 0.53, 0.12 * flash))
		host.draw_circle(flash_entry, 11.0 + 5.0 * flash, Color(0.89, 0.78, 0.53, 0.20 * flash))

func draw_ritual_field(host: Node2D, ritual_nodes: Array, approach_nodes: Dictionary) -> void:
	for node_variant in ritual_nodes:
		var ritual_node: Dictionary = node_variant
		var node_position: Vector2 = ritual_node["position"]
		var node_radius: float = float(ritual_node["radius"])
		host.draw_circle(node_position, node_radius, Color(0.35, 0.55, 0.60, 0.025))
		host.draw_arc(node_position, node_radius, 0.0, TAU, 32, Color(0.56, 0.82, 0.84, 0.11), 1.0)

func draw_anchor(host: Node2D, anchor_position: Vector2, brass_dark: Color, spirit: Color, anchor_pulse: float, ui_font: Font, anchor_label: String) -> void:
	var p := anchor_position
	var pulse_color := Color(0.93, 0.42, 0.46, 0.18 * anchor_pulse)
	host.draw_circle(p, 46, Color("#0f1d25"))
	host.draw_circle(p, 39, brass_dark)
	host.draw_circle(p, 31, Color("#20363b"))
	host.draw_circle(p, 17, spirit)
	host.draw_circle(p, 10, Color("#dff5d6"))
	if anchor_pulse > 0.0:
		host.draw_circle(p, 56 - 8 * anchor_pulse, pulse_color)
		host.draw_circle(p, 26 + 8 * anchor_pulse, Color(0.95, 0.82, 0.70, 0.10 * anchor_pulse))
	host.draw_string(ui_font, p + Vector2(-54, 70), anchor_label, HORIZONTAL_ALIGNMENT_LEFT, 140, 16, Color("#d5c291"))

func draw_slots_and_units(host: Node2D, slots: Array[Dictionary], slot_size: Vector2, session: GameSession, hover_slot_id: String, ui_font: Font, brass: Color, brass_dark: Color, spirit: Color) -> void:
	if session.phase == GameSession.PREPARE and not session.selected_slot_id.is_empty() and session.slot_occupants.has(session.selected_slot_id):
		var selected_unit: Dictionary = session.slot_occupants[session.selected_slot_id]
		var selected_center := _slot_center(slots, session.selected_slot_id)
		host.draw_arc(selected_center, float(selected_unit.get("effective_range_tiles", selected_unit["range_tiles"])) * BattlefieldLayout.TILE_SIZE.x, 0.0, TAU, 48, Color("#e8d39b"), 1.5)
	for slot_variant in slots:
		var slot: Dictionary = slot_variant
		var slot_id := String(slot["id"])
		var center: Vector2 = slot["center"]
		var rect := Rect2(center - slot_size * 0.5, slot_size)
		var occupied := session.slot_occupants.has(slot_id)
		var is_selected := slot_id == session.selected_slot_id
		var is_hovered := slot_id == hover_slot_id and not occupied
		var deployment_active := session.phase == GameSession.PREPARE and not session.selected_card_id.is_empty()
		var accent := brass_dark
		if occupied:
			accent = Color("#d6bd86")
		elif is_selected:
			accent = spirit
		elif is_hovered and not session.selected_card_id.is_empty():
			accent = Color("#8fe2dc")
		elif not session.selected_card_id.is_empty() and not occupied:
			# 选中卡牌时：适配该角色表面偏好的空位亮起，不适配的压暗——引导站位
			var card := session.selected_card()
			if not card.is_empty():
				var preferred := String(card.get("preferred_surface", "ground"))
				if String(slot["surface"]) == preferred:
					accent = Color("#69d9dc")
				else:
					accent = brass_dark.darkened(0.45)
		var frame_alpha := 0.92 if occupied or is_selected or is_hovered or deployment_active else (0.10 if session.phase == GameSession.COMBAT else 0.24)
		var frame_color := Color(accent.r, accent.g, accent.b, frame_alpha)
		var idle_mask_alpha := 0.0 if occupied or is_selected or is_hovered or deployment_active else (0.48 if session.phase == GameSession.COMBAT else 0.26)
		if idle_mask_alpha > 0.0:
			host.draw_rect(rect, Color(0.025, 0.055, 0.070, idle_mask_alpha))
		host.draw_rect(rect, frame_color, false, 2.0)
		if occupied or is_selected or is_hovered or deployment_active:
			token_renderer.draw_facing_arrow(host, rect, String(slot["facing"]), accent, 0.78 if deployment_active or is_hovered else 0.28)

func _slot_center(slots: Array[Dictionary], slot_id: String) -> Vector2:
	for slot_variant in slots:
		if String(slot_variant["id"]) == slot_id: return Vector2(slot_variant["center"])
	return Vector2.ZERO

func _draw_blocked_tile(host: Node2D, rect: Rect2) -> void:
	var center := rect.get_center()
	host.draw_line(rect.position + Vector2(12, 12), rect.end - Vector2(12, 12), Color("#8f6773"), 2.0, false)
	host.draw_line(Vector2(rect.end.x - 12, rect.position.y + 12), Vector2(rect.position.x + 12, rect.end.y - 12), Color("#8f6773"), 2.0, false)
	host.draw_circle(center, 6.0, Color("#4b363d"))
