class_name TowerDefenseEnemy
extends Node2D

const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")
const CombatFxLayer = preload("res://scripts/ui/combat_fx_layer.gd")

signal defeated(enemy: TowerDefenseEnemy)
signal reached_anchor(enemy: TowerDefenseEnemy)
signal damaged(enemy: TowerDefenseEnemy, amount: float)

var enemy_id: String = "fog_zombie"
var max_health: float = 72.0
var health: float = 72.0
var speed: float = 44.0
var reward: int = 5
var route: Array[Vector2] = []
var waypoint_index: int = 0
var settled: bool = false
var tint: Color = Color("#9baeb2")
var traits: Array[String] = []
var damage_flash: float = 0.0
var health_bar_timer: float = 0.0
var hit_react_timer: float = 0.0
var hit_stop_timer: float = 0.0

func hit_react() -> void:
	if settled:
		return
	hit_react_timer = 0.14
	hit_stop_timer = 0.045
var danger_scale: float = 1.0
var slow_multiplier: float = 1.0
var slow_timer: float = 0.0
var exposed_multiplier: float = 1.0
var exposed_timer: float = 0.0
var madness_pathway: String = ""
var madness_sequence_name: String = ""
var route_pressure_label: String = ""
var route_pressure_kind: String = ""
var route_pressure_tint: Color = Color.TRANSPARENT
var blocked_by_slot_id: String = ""
var block_position: Vector2 = Vector2.ZERO
var block_timer: float = 0.0
var waypoint_pause_timer: float = 0.0
var step_pause_duration: float = 0.075
var move_heading: Vector2 = Vector2.RIGHT
var sprite_sheet: Texture2D = null
var anim_time: float = 0.0
var visual_offset: Vector2 = Vector2.ZERO

const VISUAL_FORMATION_OFFSETS: Array[Vector2] = [
	Vector2(0, -8),
	Vector2(-10, 4),
	Vector2(9, 8),
	Vector2(-8, -7),
	Vector2(9, -3)
]

static func visual_offset_for_index(index: int, route_index: int) -> Vector2:
	var offset := VISUAL_FORMATION_OFFSETS[posmod(index, VISUAL_FORMATION_OFFSETS.size())]
	# Opposing pressure lanes fan in opposite orders, so silhouettes do not form
	# a single artificial diagonal when both entrances are active.
	return Vector2(offset.x, -offset.y) if route_index == 1 else offset

func configure(definition: Dictionary, route_points: Array, pressure_context: Dictionary = {}) -> void:
	enemy_id = String(definition["id"])
	max_health = float(definition["max_health"])
	health = max_health
	speed = float(definition["move_speed"])
	reward = int(definition["reward"])
	tint = Color(definition["color"])
	traits.clear()
	for trait_variant in definition.get("traits", []):
		traits.append(String(trait_variant))
	danger_scale = float(definition.get("danger_scale", 1.0))
	madness_pathway = String(definition.get("madness_pathway", ""))
	madness_sequence_name = String(definition.get("madness_sequence_name", ""))
	route_pressure_label = String(pressure_context.get("label", ""))
	route_pressure_kind = String(pressure_context.get("kind", ""))
	route_pressure_tint = Color(pressure_context.get("tint", Color.TRANSPARENT))
	visual_offset = visual_offset_for_index(int(pressure_context.get("visual_index", 0)), int(pressure_context.get("route_index", 0)))
	route.clear()
	for point: Variant in route_points:
		route.append(point)
	position = route[0] if not route.is_empty() else Vector2.ZERO
	waypoint_index = 1
	sprite_sheet = UnitSpriteLibrary.sheet_for_enemy(enemy_id)
	anim_time = 0.0
	damage_flash = 0.0
	slow_multiplier = 1.0
	slow_timer = 0.0
	exposed_multiplier = 1.0
	exposed_timer = 0.0
	blocked_by_slot_id = ""
	block_position = Vector2.ZERO
	block_timer = 0.0
	waypoint_pause_timer = 0.0
	move_heading = _route_heading()
	z_index = clampi(int(round(position.y)), -4096, 4095)
	_apply_route_pressure_profile()
	queue_redraw()

func _apply_route_pressure_profile() -> void:
	match route_pressure_kind:
		"north_pressure":
			speed *= 1.16
			danger_scale *= 0.98
			if not traits.has("fast"):
				traits.append("fast")
		"south_pressure":
			max_health *= 1.18
			health = max_health
			danger_scale *= 1.08
			speed *= 0.95
			if not traits.has("durable"):
				traits.append("durable")

func _process(delta: float) -> void:
	z_index = clampi(int(round(position.y)), -4096, 4095)
	if hit_stop_timer > 0.0:
		hit_stop_timer = maxf(0.0, hit_stop_timer - delta)
		queue_redraw()
	elif sprite_sheet != null and not settled:
		anim_time += delta
		queue_redraw()
	if damage_flash > 0.0:
		damage_flash = maxf(0.0, damage_flash - delta * 4.0)
		queue_redraw()
	if hit_stop_timer > 0.0:
		scale = Vector2(1.10, 0.86)
	elif hit_react_timer > 0.0:
		hit_react_timer = maxf(0.0, hit_react_timer - delta)
		# 受击顿挫：先压扁再回弹
		var t := 1.0 - hit_react_timer / 0.14
		var squash := 1.0 - 0.22 * sin(t * PI)
		scale = Vector2(2.0 - squash, squash) * 0.5 + Vector2(0.5, 0.5)
		queue_redraw()
		if hit_react_timer <= 0.0:
			scale = Vector2.ONE
	if health_bar_timer > 0.0:
		health_bar_timer = maxf(0.0, health_bar_timer - delta)
		queue_redraw()
	if slow_timer > 0.0:
		slow_timer = maxf(0.0, slow_timer - delta)
		if slow_timer <= 0.0:
			slow_multiplier = 1.0
			queue_redraw()
	if exposed_timer > 0.0:
		exposed_timer = maxf(0.0, exposed_timer - delta)
		if exposed_timer <= 0.0:
			exposed_multiplier = 1.0
			queue_redraw()
	if block_timer > 0.0:
		block_timer = maxf(0.0, block_timer - delta)
		position = position.move_toward(block_position, speed * 1.8 * delta)
		if block_timer > 0.0:
			return
		blocked_by_slot_id = ""
	if waypoint_pause_timer > 0.0:
		waypoint_pause_timer = maxf(0.0, waypoint_pause_timer - delta)
		if waypoint_pause_timer > 0.0:
			return
	if settled or waypoint_index >= route.size():
		return
	var destination: Vector2 = route[waypoint_index]
	move_heading = (destination - position).normalized()
	position = position.move_toward(destination, speed * slow_multiplier * delta)
	if position.distance_to(destination) < 0.5:
		position = destination
		waypoint_index += 1
		if waypoint_index >= route.size():
			settled = true
			reached_anchor.emit(self)
		else:
			move_heading = _route_heading()
			waypoint_pause_timer = _step_pause_duration()

func take_damage(amount: float) -> void:
	if settled:
		return
	health -= amount
	damage_flash = 1.0
	health_bar_timer = 3.0
	damaged.emit(self, amount)
	if health <= 0.0:
		settled = true
		defeated.emit(self)
	queue_redraw()

func apply_slow(multiplier: float, duration: float) -> void:
	slow_multiplier = minf(slow_multiplier, multiplier)
	slow_timer = maxf(slow_timer, duration)
	queue_redraw()

func apply_exposure(multiplier: float, duration: float) -> void:
	exposed_multiplier = maxf(exposed_multiplier, multiplier)
	exposed_timer = maxf(exposed_timer, duration)
	queue_redraw()

func health_ratio() -> float:
	return clampf(health / max_health, 0.0, 1.0)

func is_madness() -> bool:
	return enemy_id.begins_with("madness_")

func has_trait(trait_id: String) -> bool:
	return traits.has(trait_id)

func apply_block(slot_id: String, world_position: Vector2, duration: float = 0.2) -> void:
	if settled:
		return
	blocked_by_slot_id = slot_id
	block_position = world_position
	block_timer = maxf(block_timer, duration)
	waypoint_pause_timer = 0.0
	var fx := CombatFxLayer.instance_for(self)
	if fx != null:
		fx.spawn_block_clash(world_position)

func _route_heading() -> Vector2:
	if waypoint_index >= route.size():
		return move_heading if move_heading != Vector2.ZERO else Vector2.RIGHT
	var destination: Vector2 = route[waypoint_index]
	var delta := destination - position
	if delta.length_squared() <= 0.0001:
		return move_heading if move_heading != Vector2.ZERO else Vector2.RIGHT
	return delta.normalized()

func visual_world_position() -> Vector2:
	return to_global(visual_offset)

func _step_pause_duration() -> float:
	if traits.has("fast"):
		return step_pause_duration * 0.5
	if traits.has("durable") or traits.has("boss"):
		return step_pause_duration * 1.2
	return step_pause_duration

func _draw() -> void:
	draw_set_transform(visual_offset, 0.0, Vector2.ONE)
	_draw_ground_marker()
	draw_set_transform(_body_visual_offset(), 0.0, Vector2.ONE)
	if sprite_sheet != null:
		_draw_sprite_body()
		return
	var flash_mix: float = damage_flash * 0.75
	var body_color: Color = tint.lerp(Color("#f4d3cb"), flash_mix)
	var shadow_color: Color = Color("#111920").lerp(Color("#5a1d25"), flash_mix * 0.45)
	draw_circle(Vector2.ZERO, 14.0 * danger_scale, shadow_color)
	draw_circle(Vector2.ZERO, 11.0 * danger_scale, body_color)
	draw_rect(Rect2(Vector2(-8, -6) * danger_scale, Vector2(16, 16) * danger_scale), body_color.darkened(0.20))
	draw_circle(Vector2(-4, -8), 2.0, Color("#ebd5a5"))
	draw_circle(Vector2(4, -8), 2.0, Color("#ebd5a5"))
	if damage_flash > 0.0:
		draw_circle(Vector2.ZERO, 18.0 * danger_scale, Color(1.0, 0.66, 0.62, 0.12 * damage_flash))
	if enemy_id.begins_with("madness_"):
		draw_arc(Vector2.ZERO, 20.0 * danger_scale, 0.0, TAU, 24, Color("#cc6e8f"), 2.0)
		_draw_madness_marks()
	if slow_multiplier < 1.0:
		draw_arc(Vector2.ZERO, 24.0 * danger_scale, 0.0, TAU, 24, Color("#75d6ce"), 2.0)
	if exposed_multiplier > 1.0:
		draw_arc(Vector2.ZERO, 28.0 * danger_scale, 0.0, TAU, 24, Color("#caa8ff"), 2.0)
	if route_pressure_tint.a > 0.0:
		draw_arc(Vector2.ZERO, 22.0 * danger_scale, 0.0, TAU, 24, route_pressure_tint, 1.6)
	if health_bar_timer > 0.0:
		var ratio: float = clampf(health / max_health, 0.0, 1.0)
		draw_rect(Rect2(-16, -25, 32, 4), Color("#1a1116"))
		draw_rect(Rect2(-15, -24, 30 * ratio, 2), Color("#d45b66"))
	_draw_heading_mark()

func _draw_ground_marker() -> void:
	var marker_color := Color(0.43, 0.12, 0.18, 0.48) if not is_madness() else Color(0.66, 0.20, 0.40, 0.62)
	var center := Vector2(0, 15.0 * danger_scale)
	var side := 15.0 * danger_scale
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-side, 0),
		center + Vector2(0, 6.0 * danger_scale),
		center + Vector2(side, 0),
		center + Vector2(0, -3.0 * danger_scale)
	]), marker_color)
	draw_line(center + Vector2(-side * 0.65, 1), center + Vector2(side * 0.65, 1), Color(0.96, 0.54, 0.55, 0.34), 1.2, true)

func _body_visual_offset() -> Vector2:
	var impact_strength := 1.0 if hit_stop_timer > 0.0 else clampf(hit_react_timer / 0.14, 0.0, 1.0)
	return visual_offset - move_heading * (4.0 * impact_strength)


func _draw_sprite_body() -> void:
	var pose := UnitSpriteLibrary.pose_for_heading(move_heading)
	var row := int(pose["row"])
	var column := int(anim_time * 8.0) % UnitSpriteLibrary.COLUMNS
	var region := UnitSpriteLibrary.frame_region(row, column)
	var crowd_scale := 1.0 if traits.has("boss") else 0.88
	var cell := UnitSpriteLibrary.CELL_SIZE * danger_scale * crowd_scale
	var target := Rect2(Vector2(-cell.x * 0.5, -cell.y * 0.82), cell)
	var flash_tint: Color = Color.WHITE.lerp(Color("#ffd2c8"), damage_flash * 0.5)
	draw_set_transform(_body_visual_offset(), float(pose["lean"]), Vector2.ONE)
	var posed_target := Rect2(target.position + Vector2(0, float(pose["vertical_bias"])), target.size)
	draw_texture_rect_region(sprite_sheet, posed_target, region, flash_tint)
	draw_set_transform(_body_visual_offset(), 0.0, Vector2.ONE)
	if slow_multiplier < 1.0:
		draw_arc(Vector2.ZERO, 26.0 * danger_scale, 0.0, TAU, 24, Color("#75d6ce"), 2.0)
	if exposed_multiplier > 1.0:
		draw_arc(Vector2.ZERO, 30.0 * danger_scale, 0.0, TAU, 24, Color("#caa8ff"), 2.0)
	if route_pressure_tint.a > 0.0:
		draw_arc(Vector2.ZERO, 24.0 * danger_scale, 0.0, TAU, 24, route_pressure_tint, 1.6)
	if health_bar_timer > 0.0:
		var ratio: float = clampf(health / max_health, 0.0, 1.0)
		draw_rect(Rect2(-16, -30, 32, 4), Color("#1a1116"))
		draw_rect(Rect2(-15, -29, 30 * ratio, 2), Color("#d45b66"))

func _draw_heading_mark() -> void:
	var heading := move_heading
	if heading == Vector2.ZERO:
		return
	var axis_heading := Vector2.RIGHT if absf(heading.x) >= absf(heading.y) else Vector2.DOWN * signf(heading.y if heading.y != 0.0 else 1.0)
	if axis_heading == Vector2.RIGHT:
		draw_line(Vector2(6, -2), Vector2(13, -2), Color("#f3edd2"), 1.6, false)
		draw_line(Vector2(13, -2), Vector2(9, -5), Color("#f3edd2"), 1.6, false)
		draw_line(Vector2(13, -2), Vector2(9, 1), Color("#f3edd2"), 1.6, false)
	elif axis_heading == Vector2.LEFT:
		draw_line(Vector2(-6, -2), Vector2(-13, -2), Color("#f3edd2"), 1.6, false)
		draw_line(Vector2(-13, -2), Vector2(-9, -5), Color("#f3edd2"), 1.6, false)
		draw_line(Vector2(-13, -2), Vector2(-9, 1), Color("#f3edd2"), 1.6, false)
	elif axis_heading.y > 0.0:
		draw_line(Vector2(0, 6), Vector2(0, 13), Color("#f3edd2"), 1.6, false)
		draw_line(Vector2(0, 13), Vector2(-3, 9), Color("#f3edd2"), 1.6, false)
		draw_line(Vector2(0, 13), Vector2(3, 9), Color("#f3edd2"), 1.6, false)
	else:
		draw_line(Vector2(0, -6), Vector2(0, -13), Color("#f3edd2"), 1.6, false)
		draw_line(Vector2(0, -13), Vector2(-3, -9), Color("#f3edd2"), 1.6, false)
		draw_line(Vector2(0, -13), Vector2(3, -9), Color("#f3edd2"), 1.6, false)

func _draw_madness_marks() -> void:
	match madness_pathway:
		"tyrant":
			draw_line(Vector2(-14, -20), Vector2(-4, -30), Color("#f2b7c9"), 2.0, false)
			draw_line(Vector2(-4, -30), Vector2(4, -16), Color("#f2b7c9"), 2.0, false)
			draw_line(Vector2(6, -24), Vector2(15, -8), Color("#ff8aa8"), 2.0, false)
		"visionary":
			draw_circle(Vector2(0, -26), 5.0, Color("#ffd7ea"))
			draw_arc(Vector2(0, -26), 10.0, PI * 0.10, PI * 0.90, 14, Color("#ff9fc6"), 1.8)
		"red_priest":
			draw_circle(Vector2(10, -7), 4.5, Color("#ff9d86"))
			draw_circle(Vector2(15, -13), 3.0, Color("#ffd4a6"))
			draw_line(Vector2(-10, 6), Vector2(-1, -10), Color("#ffb26f"), 2.0, false)
		"justiciar":
			draw_line(Vector2(-8, -27), Vector2(8, -27), Color("#ffd9bf"), 2.0, false)
			draw_line(Vector2(0, -32), Vector2(0, -18), Color("#ff8da8"), 2.0, false)
		"fool":
			draw_circle(Vector2(-12, -22), 3.5, Color("#f4d7ff"))
			draw_circle(Vector2(12, -22), 3.5, Color("#f4d7ff"))
			draw_line(Vector2(-7, -29), Vector2(7, -15), Color("#ffc9ef"), 1.8, false)
