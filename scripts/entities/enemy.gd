class_name TowerDefenseEnemy
extends Node2D

signal defeated(enemy: TowerDefenseEnemy)
signal reached_anchor(enemy: TowerDefenseEnemy)

var enemy_id := "fog_zombie"
var max_health := 72.0
var health := 72.0
var speed := 44.0
var reward := 5
var route: Array[Vector2] = []
var waypoint_index := 0
var settled := false
var tint := Color("#9baeb2")

func configure(definition: Dictionary, route_points: Array[Vector2]) -> void:
	enemy_id = definition.id
	max_health = definition.max_health
	health = max_health
	speed = definition.move_speed
	reward = definition.reward
	tint = definition.color
	route = route_points.duplicate()
	position = route[0] if not route.is_empty() else Vector2.ZERO
	waypoint_index = 1
	queue_redraw()

func _process(delta: float) -> void:
	if settled or waypoint_index >= route.size():
		return
	var destination := route[waypoint_index]
	position = position.move_toward(destination, speed * delta)
	if position.distance_to(destination) < 0.5:
		waypoint_index += 1
		if waypoint_index >= route.size():
			settled = true
			reached_anchor.emit(self)

func take_damage(amount: float) -> void:
	if settled:
		return
	health -= amount
	if health <= 0.0:
		settled = true
		defeated.emit(self)
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 14.0, Color("#111920"))
	draw_circle(Vector2.ZERO, 11.0, tint)
	draw_rect(Rect2(-8, -6, 16, 16), tint.darkened(0.20))
	draw_circle(Vector2(-4, -8), 2.0, Color("#ebd5a5"))
	draw_circle(Vector2(4, -8), 2.0, Color("#ebd5a5"))
	var ratio: float = clampf(health / max_health, 0.0, 1.0)
	draw_rect(Rect2(-16, -25, 32, 4), Color("#1a1116"))
	draw_rect(Rect2(-15, -24, 30 * ratio, 2), Color("#d45b66"))
