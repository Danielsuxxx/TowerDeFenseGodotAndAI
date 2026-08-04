from pathlib import Path

p = Path("scripts/entities/enemy.gd")
t = p.read_text(encoding="utf-8-sig")

t = t.replace("""class_name TowerDefenseEnemy
extends Node2D

signal defeated""", """class_name TowerDefenseEnemy
extends Node2D

const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")

signal defeated""", 1)

t = t.replace("""var step_pause_duration: float = 0.075
var move_heading: Vector2 = Vector2.RIGHT""", """var step_pause_duration: float = 0.075
var move_heading: Vector2 = Vector2.RIGHT
var sprite_sheet: Texture2D = null
var anim_time: float = 0.0""", 1)

t = t.replace("""	position = route[0] if not route.is_empty() else Vector2.ZERO
	waypoint_index = 1""", """	position = route[0] if not route.is_empty() else Vector2.ZERO
	waypoint_index = 1
	sprite_sheet = UnitSpriteLibrary.sheet_for_enemy(enemy_id)
	anim_time = 0.0""", 1)

t = t.replace("""func _process(delta: float) -> void:
	if damage_flash > 0.0:""", """func _process(delta: float) -> void:
	if sprite_sheet != null and not settled:
		anim_time += delta
		queue_redraw()
	if damage_flash > 0.0:""", 1)

t = t.replace("""func _draw() -> void:
	var flash_mix: float = damage_flash * 0.75""", """func _draw() -> void:
	if sprite_sheet != null:
		_draw_sprite_body()
		return
	var flash_mix: float = damage_flash * 0.75""", 1)

sprite_fn = """
func _draw_sprite_body() -> void:
	var row := UnitSpriteLibrary.row_for_heading(move_heading)
	var column := int(anim_time * 8.0) % UnitSpriteLibrary.COLUMNS
	var region := UnitSpriteLibrary.frame_region(row, column)
	var cell := UnitSpriteLibrary.CELL_SIZE * danger_scale
	var target := Rect2(Vector2(-cell.x * 0.5, -cell.y * 0.82), cell)
	var flash_tint: Color = Color.WHITE.lerp(Color("#ffd2c8"), damage_flash * 0.5)
	draw_texture_rect_region(sprite_sheet, target, region, flash_tint)
	if slow_multiplier < 1.0:
		draw_arc(Vector2.ZERO, 26.0 * danger_scale, 0.0, TAU, 24, Color("#75d6ce"), 2.0)
	if exposed_multiplier > 1.0:
		draw_arc(Vector2.ZERO, 30.0 * danger_scale, 0.0, TAU, 24, Color("#caa8ff"), 2.0)
	if route_pressure_tint.a > 0.0:
		draw_arc(Vector2.ZERO, 24.0 * danger_scale, 0.0, TAU, 24, route_pressure_tint, 1.6)
	var ratio: float = clampf(health / max_health, 0.0, 1.0)
	draw_rect(Rect2(-16, -30, 32, 4), Color("#1a1116"))
	draw_rect(Rect2(-15, -29, 30 * ratio, 2), Color("#d45b66"))

func _draw_heading_mark() -> void:"""

assert "func _draw_heading_mark() -> void:" in t, "anchor missing"
t = t.replace("func _draw_heading_mark() -> void:", sprite_fn, 1)
p.write_text(t, encoding="utf-8")
print("enemy.gd patched")
