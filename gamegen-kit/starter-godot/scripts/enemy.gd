extends Node2D
class_name TdEnemy

signal killed(reward: int)
signal reached_core(damage: int)

var health := 30
var speed := 80.0
var reward := 10
var core_damage := 1
var _route_points: Array[Vector2] = []
var _route_index := 1

func setup(route_points: Array[Vector2], max_health: int, move_speed: float, kill_reward: int, leak_damage: int) -> void:
    _route_points = route_points.duplicate()
    health = max_health
    speed = move_speed
    reward = kill_reward
    core_damage = leak_damage
    if not _route_points.is_empty():
        global_position = _route_points[0]
    queue_redraw()

func take_damage(amount: int) -> void:
    if is_queued_for_deletion():
        return
    health -= max(amount, 0)
    if health <= 0:
        killed.emit(reward)
        queue_free()
    else:
        queue_redraw()

func _process(delta: float) -> void:
    if _route_points.size() < 2 or _route_index >= _route_points.size():
        return
    var target := _route_points[_route_index]
    global_position = global_position.move_toward(target, speed * delta)
    if global_position.distance_to(target) <= 1.0:
        _route_index += 1
        if _route_index >= _route_points.size():
            reached_core.emit(core_damage)
            queue_free()

func _draw() -> void:
    draw_circle(Vector2.ZERO, 13.0, Color(0.86, 0.30, 0.28))
    var health_ratio := clampf(float(health) / 30.0, 0.0, 1.0)
    draw_rect(Rect2(-14.0, -22.0, 28.0, 4.0), Color(0.18, 0.18, 0.18))
    draw_rect(Rect2(-14.0, -22.0, 28.0 * health_ratio, 4.0), Color(0.30, 0.85, 0.38))
