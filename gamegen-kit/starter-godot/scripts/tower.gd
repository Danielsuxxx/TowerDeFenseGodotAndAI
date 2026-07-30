extends Node2D
class_name TdTower

const ATTACK_RANGE := 130.0
const DAMAGE := 10
const COOLDOWN_SECONDS := 0.8

var _cooldown_left := 0.0
var _has_target := false

func update_combat(delta: float, enemy_nodes: Array[Node]) -> void:
    _cooldown_left = maxf(_cooldown_left - delta, 0.0)
    var nearest: Node2D = null
    var nearest_distance := INF
    for candidate in enemy_nodes:
        if not is_instance_valid(candidate) or not candidate is Node2D:
            continue
        var enemy := candidate as Node2D
        var distance := global_position.distance_to(enemy.global_position)
        if distance <= ATTACK_RANGE and distance < nearest_distance:
            nearest = enemy
            nearest_distance = distance
    _has_target = nearest != null
    if nearest != null and _cooldown_left <= 0.0 and nearest.has_method("take_damage"):
        nearest.call("take_damage", DAMAGE)
        _cooldown_left = COOLDOWN_SECONDS
    queue_redraw()

func _draw() -> void:
    var range_color := Color(0.25, 0.55, 0.95, 0.10)
    draw_circle(Vector2.ZERO, ATTACK_RANGE, range_color)
    draw_circle(Vector2.ZERO, 18.0, Color(0.25, 0.55, 0.95))
    draw_circle(Vector2.ZERO, 7.0, Color(0.92, 0.92, 0.95))
    if _has_target:
        draw_arc(Vector2.ZERO, 23.0, 0.0, TAU, 24, Color(1.0, 0.82, 0.25), 3.0, true)
