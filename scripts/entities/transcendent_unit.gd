class_name TranscendentUnit
extends Node2D

var slot_id := ""
var unit: Dictionary = {}
var attack_cooldown := 0.0

func configure(source_unit: Dictionary, assigned_slot: String) -> void:
	unit = source_unit.duplicate(true)
	slot_id = assigned_slot
	queue_redraw()

func tick_attack(delta: float, enemies: Array[Node]) -> void:
	attack_cooldown = max(0.0, attack_cooldown - delta)
	if attack_cooldown > 0.0:
		return
	var target: TowerDefenseEnemy = null
	var max_range := float(unit.range_tiles) * 78.0
	for candidate in enemies:
		if is_instance_valid(candidate) and position.distance_to(candidate.position) <= max_range:
			if target == null or position.distance_squared_to(candidate.position) < position.distance_squared_to(target.position):
				target = candidate
	if target != null:
		target.take_damage(float(unit.attack))
		attack_cooldown = 1.0 / float(unit.attacks_per_second)

func _draw() -> void:
	if unit.is_empty():
		return
	var tint: Color = unit.color
	draw_circle(Vector2(0, -12), 11.0, tint)
	draw_rect(Rect2(-11, -3, 22, 25), tint.darkened(0.18))
	if unit.silhouette == "sailor":
		draw_rect(Rect2(-16, -23, 32, 5), Color("#d9e3df"))
		draw_line(Vector2(10, 1), Vector2(22, 10), Color("#d9e3df"), 3.0)
	draw_circle(Vector2(0, -12), 3.0, Color("#ecf5d8"))
	if unit.cooperation:
		draw_arc(Vector2.ZERO, 25.0, 0.0, TAU, 24, Color("#69d9dc"), 2.0)
