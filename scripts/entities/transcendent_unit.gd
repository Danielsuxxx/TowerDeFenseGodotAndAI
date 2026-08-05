class_name TranscendentUnit
extends Node2D

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const CombatFxLayer = preload("res://scripts/ui/combat_fx_layer.gd")
const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")

var slot_id: String = ""
var unit: Dictionary = {}
var attack_cooldown: float = 0.0
var attack_flash: float = 0.0
var last_attack_target_local: Vector2 = Vector2.ZERO
var sprite_sheet: Texture2D = null

func configure(source_unit: Dictionary, assigned_slot: String) -> void:
	unit = source_unit.duplicate(true)
	slot_id = assigned_slot
	sprite_sheet = UnitSpriteLibrary.sheet_for_card(String(unit.get("id", "")))
	queue_redraw()

func tick_attack(delta: float, enemies: Array[Node], focused_target: TowerDefenseEnemy = null) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if attack_flash > 0.0:
		attack_flash = maxf(0.0, attack_flash - delta * 3.0)
		queue_redraw()
	_apply_blocking(enemies)
	if attack_cooldown > 0.0:
		return

	var target: TowerDefenseEnemy = null
	var max_range: float = float(unit.get("effective_range_tiles", unit["range_tiles"])) * BattlefieldLayout.TILE_SIZE.x
	if focused_target != null and is_instance_valid(focused_target) and position.distance_to(focused_target.position) <= max_range:
		if _is_target_within_facing(focused_target):
			target = focused_target
	for candidate: Node in enemies:
		if target != null:
			break
		if not is_instance_valid(candidate):
			continue
		if position.distance_to(candidate.position) > max_range:
			continue
		if not _is_target_within_facing(candidate):
			continue
		if target == null or position.distance_squared_to(candidate.position) < position.distance_squared_to(target.position):
			target = candidate

	if target != null:
		var attack_damage := _damage_against_target(target, focused_target)
		target.take_damage(attack_damage)
		_apply_on_hit_effects(target, enemies, attack_damage, focused_target)
		attack_cooldown = 1.0 / maxf(0.05, float(unit.get("effective_attack_speed", unit["attacks_per_second"])))
		attack_flash = 1.0
		last_attack_target_local = to_local(target.global_position)
		var fx := CombatFxLayer.instance_for(self)
		if fx != null:
			fx.spawn_pathway_attack(String(unit.get("pathway", "")), global_position + Vector2(0, -18), target.global_position + Vector2(0, -12), Color(unit.get("color", "#69d9dc")))
		target.hit_react()
		queue_redraw()

func _apply_blocking(enemies: Array[Node]) -> void:
	var block_count := int(unit.get("effective_block_count", unit.get("block_count", 0)))
	if block_count <= 0:
		return
	var blocked := 0
	for candidate: Node in enemies:
		if blocked >= block_count:
			break
		if not is_instance_valid(candidate):
			continue
		if not (candidate is TowerDefenseEnemy):
			continue
		var enemy: TowerDefenseEnemy = candidate
		if position.distance_to(enemy.position) > 46.0:
			continue
		if not _is_target_within_facing(enemy):
			continue
		enemy.apply_block(slot_id, position + Vector2(_facing_sign() * 18.0, 0), 0.22)
		blocked += 1

func _is_target_within_facing(target: Node2D) -> bool:
	var role := String(unit.get("combat_role", ""))
	if role == "ranged":
		return true
	var dx := target.position.x - position.x
	var dy := absf(target.position.y - position.y)
	if dy > BattlefieldLayout.TILE_SIZE.y:
		return false
	return dx * _facing_sign() >= -8.0

func _facing_sign() -> float:
	return -1.0 if String(unit.get("facing", "right")) == "left" else 1.0

func _damage_against_target(target: TowerDefenseEnemy, focused_target: TowerDefenseEnemy) -> float:
	var attack_damage := float(unit["attack"]) * target.exposed_multiplier * float(unit.get("formation_attack_bonus", 1.0))
	var pathway := String(unit["pathway"])
	var zone := String(unit.get("slot_zone", ""))
	var pressure_kind := String(target.route_pressure_kind)
	if pathway == "tyrant":
		if target.has_trait("swarm"):
			attack_damage *= 1.12
		if zone == "INTERCEPT" and pressure_kind == "north_pressure":
			attack_damage *= 1.16
		elif zone == "ANCHOR" and pressure_kind == "south_pressure":
			attack_damage *= 1.10
	elif pathway == "visionary":
		if focused_target != null and target == focused_target:
			attack_damage *= float(unit.get("focus_bonus", 1.0))
		if target.has_trait("fast") or target.has_trait("control"):
			attack_damage *= 1.10
		if zone == "WEAVE" and pressure_kind == "south_pressure":
			attack_damage *= 1.12
		elif zone == "REAR" and pressure_kind == "north_pressure":
			attack_damage *= 1.08
	elif pathway == "red_priest":
		if target.health_ratio() <= float(unit.get("execute_threshold", 0.0)):
			attack_damage *= float(unit.get("execute_bonus", 1.0))
		if target.has_trait("durable") or target.has_trait("boss"):
			attack_damage *= 1.12
		if zone == "FLANK" and pressure_kind == "south_pressure":
			attack_damage *= 1.18
		elif zone == "WEAVE" and pressure_kind == "north_pressure":
			attack_damage *= 1.06
	elif pathway == "justiciar":
		if target.is_madness() or target.has_trait("madness"):
			attack_damage *= float(unit.get("madness_bonus", 1.0))
		if target.has_trait("control"):
			attack_damage *= 1.10
		if zone == "ANCHOR" and pressure_kind == "south_pressure":
			attack_damage *= 1.16
		elif zone == "WEAVE" and pressure_kind == "north_pressure":
			attack_damage *= 1.08
	elif pathway == "fool":
		if focused_target != null and target == focused_target:
			attack_damage *= float(unit.get("fate_bonus", 1.0))
		if target.has_trait("boss") or target.has_trait("control"):
			attack_damage *= 1.08
		if zone == "WEAVE" and pressure_kind == "north_pressure":
			attack_damage *= 1.12
		elif zone == "REAR" and pressure_kind == "south_pressure":
			attack_damage *= 1.08
	return attack_damage

func _apply_on_hit_effects(target: TowerDefenseEnemy, enemies: Array[Node], attack_damage: float, focused_target: TowerDefenseEnemy) -> void:
	var pathway := String(unit["pathway"])
	var zone := String(unit.get("slot_zone", ""))
	var pressure_kind := String(target.route_pressure_kind)
	if pathway == "tyrant" and bool(unit.get("slows", false)):
		var base_slow := float(unit.get("slow_strength", 1.0))
		if target.has_trait("fast"):
			base_slow = minf(base_slow, 0.72)
		if zone == "INTERCEPT" and pressure_kind == "north_pressure":
			base_slow = minf(base_slow, 0.66)
		var amplified_slow := 1.0 - ((1.0 - base_slow) * float(unit.get("slow_multiplier", 1.0)))
		target.apply_slow(maxf(0.35, amplified_slow), float(unit.get("slow_duration", 0.9)))
		var storm_bounce_radius := float(unit.get("storm_bounce_radius", 0.0))
		var storm_bounce_ratio := float(unit.get("storm_bounce_ratio", 0.0))
		if storm_bounce_radius > 0.0 and storm_bounce_ratio > 0.0:
			for candidate: Node in enemies:
				if not is_instance_valid(candidate) or candidate == target:
					continue
				if candidate.position.distance_to(target.position) > storm_bounce_radius:
					continue
				candidate.take_damage(attack_damage * storm_bounce_ratio)
	elif pathway == "visionary" and focused_target != null and target == focused_target:
		var focus_exposure := float(unit.get("focus_exposure", 1.0))
		if target.has_trait("fast") or target.has_trait("control"):
			focus_exposure += 0.08
		if zone == "WEAVE" and pressure_kind == "south_pressure":
			focus_exposure += 0.10
		target.apply_exposure(focus_exposure, float(unit.get("focus_exposure_duration", 0.9)))
	elif pathway == "red_priest":
		var flame_burst_radius := float(unit.get("flame_burst_radius", 0.0))
		var flame_burst_ratio := float(unit.get("flame_burst_ratio", 0.0))
		if flame_burst_radius > 0.0 and flame_burst_ratio > 0.0:
			for candidate: Node in enemies:
				if not is_instance_valid(candidate) or candidate == target:
					continue
				if candidate.position.distance_to(target.position) > flame_burst_radius:
					continue
				candidate.take_damage(attack_damage * flame_burst_ratio)
	elif pathway == "fool":
		var omen_multiplier := float(unit.get("omen_multiplier", 1.0))
		if target.has_trait("boss") or target.has_trait("control"):
			omen_multiplier += 0.10
		if zone == "WEAVE" and pressure_kind == "north_pressure":
			omen_multiplier += 0.08
		target.apply_exposure(omen_multiplier, float(unit.get("omen_duration", 1.0)))
	elif pathway == "justiciar":
		var verdict_exposure := float(unit.get("verdict_exposure", 1.0))
		if target.has_trait("control"):
			verdict_exposure += 0.08
		if zone == "ANCHOR" and pressure_kind == "south_pressure":
			verdict_exposure += 0.08
		target.apply_exposure(verdict_exposure, float(unit.get("verdict_exposure_duration", 0.9)))
		var splash_radius := float(unit.get("splash_radius", 0.0))
		var splash_ratio := float(unit.get("splash_ratio", 0.0))
		if splash_radius > 0.0 and splash_ratio > 0.0:
			for candidate: Node in enemies:
				if not is_instance_valid(candidate) or candidate == target:
					continue
				if candidate.position.distance_to(target.position) > splash_radius:
					continue
				candidate.take_damage(attack_damage * splash_ratio)

func _draw() -> void:
	if unit.is_empty():
		return
	if sprite_sheet != null:
		_draw_sprite_body()
		return
	var tint: Color = Color(unit["color"])
	var body_tint: Color = tint.lerp(Color("#eff5d8"), attack_flash * 0.35)
	var sequence: int = int(unit.get("sequence", 9))
	var pathway := String(unit.get("pathway", ""))
	var facing_sign := _facing_sign()
	draw_circle(Vector2(0, -12), 11.0, body_tint)
	draw_rect(Rect2(-11, -3, 22, 25), body_tint.darkened(0.18))
	if String(unit["silhouette"]) == "sailor":
		draw_rect(Rect2(-16, -23, 32, 5), Color("#d9e3df"))
		draw_line(Vector2(10 * facing_sign, 1), Vector2(22 * facing_sign, 10), Color("#d9e3df"), 3.0)
	draw_circle(Vector2(0, -12), 3.0, Color("#ecf5d8"))
	_draw_pathway_marks(pathway, sequence, tint)
	if bool(unit.get("cooperation", false)):
		draw_arc(Vector2.ZERO, 25.0, 0.0, TAU, 24, Color("#69d9dc"), 2.0)
	if attack_flash > 0.0:
		draw_line(Vector2.ZERO, last_attack_target_local, Color(0.91, 0.86, 0.60, 0.65 * attack_flash), 2.0, false)
		draw_circle(last_attack_target_local, 4.0 + 4.0 * attack_flash, Color(0.91, 0.86, 0.60, 0.16 * attack_flash))

func _draw_sprite_body() -> void:
	var facing_row := UnitSpriteLibrary.row_for_facing(String(unit.get("facing", "right")))
	var column := UnitSpriteLibrary.attack_column() if attack_flash > 0.0 else UnitSpriteLibrary.idle_column()
	var region := UnitSpriteLibrary.frame_region(facing_row, column)
	var cell := UnitSpriteLibrary.CELL_SIZE
	var target := Rect2(Vector2(-cell.x * 0.5, -cell.y * 0.78), cell)
	var flash_tint: Color = Color.WHITE.lerp(Color("#fff0c4"), attack_flash * 0.45)
	draw_texture_rect_region(sprite_sheet, target, region, flash_tint)
	var sequence: int = int(unit.get("sequence", 9))
	if sequence <= 8:
		draw_arc(Vector2(0, 6), 30.0, 0.0, TAU, 28, Color(0.91, 0.83, 0.61, 0.42), 1.4)
	if bool(unit.get("cooperation", false)):
		draw_arc(Vector2(0, 6), 34.0, 0.0, TAU, 28, Color("#69d9dc"), 1.6)
	if attack_flash > 0.0:
		draw_line(Vector2(0, -6), last_attack_target_local, Color(0.91, 0.86, 0.60, 0.65 * attack_flash), 2.0, false)
		draw_circle(last_attack_target_local, 4.0 + 4.0 * attack_flash, Color(0.91, 0.86, 0.60, 0.16 * attack_flash))

func _draw_pathway_marks(pathway: String, sequence: int, tint: Color) -> void:
	var facing_sign := _facing_sign()
	if sequence <= 8:
		draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 24, Color(tint.r, tint.g, tint.b, 0.36), 1.2)
	if sequence <= 7:
		draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 24, Color("#e8d39b"), 1.4)
	match pathway:
		"tyrant":
			if sequence <= 8:
				draw_line(Vector2(-15 * facing_sign, -18), Vector2(-4 * facing_sign, -28), Color("#d8f1f4"), 2.0, false)
				draw_line(Vector2(-4 * facing_sign, -28), Vector2(4 * facing_sign, -16), Color("#d8f1f4"), 2.0, false)
			if sequence <= 7:
				draw_line(Vector2(6 * facing_sign, -26), Vector2(16 * facing_sign, -10), Color("#9fe8f0"), 2.0, false)
		"visionary":
			if sequence <= 8:
				draw_circle(Vector2(0, -26), 4.0, Color("#d6fbf6"))
			if sequence <= 7:
				draw_arc(Vector2(0, -26), 9.0, PI * 0.15, PI * 0.85, 12, Color("#b9fff3"), 1.5)
		"red_priest":
			if sequence <= 8:
				draw_line(Vector2(-12 * facing_sign, 4), Vector2(-2 * facing_sign, -8), Color("#f5c17d"), 2.0, false)
			if sequence <= 7:
				draw_circle(Vector2(12 * facing_sign, -6), 4.0, Color("#ffb06f"))
				draw_circle(Vector2(16 * facing_sign, -12), 3.0, Color("#ffd28a"))
		"justiciar":
			if sequence <= 8:
				draw_line(Vector2(-8, -26), Vector2(8, -26), Color("#f4e8b4"), 2.0, false)
			if sequence <= 7:
				draw_line(Vector2(0, -32), Vector2(0, -20), Color("#fff4c8"), 2.0, false)
		"fool":
			if sequence <= 8:
				draw_circle(Vector2(-12 * facing_sign, -22), 3.5, Color("#e0d4ff"))
				draw_circle(Vector2(12 * facing_sign, -22), 3.5, Color("#e0d4ff"))
			if sequence <= 7:
				draw_line(Vector2(-6 * facing_sign, -28), Vector2(6 * facing_sign, -16), Color("#f1e9ff"), 1.8, false)
