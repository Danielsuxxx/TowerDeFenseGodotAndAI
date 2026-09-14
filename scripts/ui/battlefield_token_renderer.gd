extends RefCounted
class_name BattlefieldTokenRenderer

func draw_route_flow(host: Node2D, rect: Rect2, direction: Vector2i, alpha: float = 0.24) -> void:
	var center := rect.get_center()
	var dir := Vector2(direction)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	dir = dir.normalized()
	var route_color := Color(0.86, 0.92, 0.94, clampf(alpha, 0.0, 1.0))
	var start := center - dir * 18.0
	var finish := center + dir * 18.0
	host.draw_line(start, finish, route_color, 2.0, false)
	var side := Vector2(-dir.y, dir.x) * 6.0
	host.draw_colored_polygon(PackedVector2Array([
		finish,
		finish - dir * 10.0 + side,
		finish - dir * 10.0 - side
	]), route_color)

func draw_deploy_badge(host: Node2D, rect: Rect2, surface: String, ui_font: Font, alpha: float = 0.42) -> void:
	# 高地=叠三角图标，平地=单点菱形；不再用小字（10px 中文糊且每格重复）。
	if surface == "highground":
		var c := Color("#7ec4d7")
		c.a = alpha
		var base := rect.position + Vector2(10, 12)
		host.draw_colored_polygon(PackedVector2Array([base + Vector2(0, 6), base + Vector2(5, 12), base + Vector2(-5, 12)]), c)
		host.draw_colored_polygon(PackedVector2Array([base + Vector2(0, 0), base + Vector2(5, 6), base + Vector2(-5, 6)]), c)
	else:
		var c := Color("#cfb179")
		c.a = alpha
		var center := rect.position + Vector2(10, 16)
		host.draw_colored_polygon(PackedVector2Array([center + Vector2(0, -5), center + Vector2(5, 0), center + Vector2(0, 5), center + Vector2(-5, 0)]), c)

func draw_facing_arrow(host: Node2D, rect: Rect2, facing: String, color: Color, alpha: float = 0.72) -> void:
	var center := rect.get_center()
	var points: PackedVector2Array
	match facing:
		"left":
			points = PackedVector2Array([center + Vector2(-26, 0), center + Vector2(-10, -8), center + Vector2(-10, 8)])
		"up":
			points = PackedVector2Array([center + Vector2(0, -26), center + Vector2(-8, -10), center + Vector2(8, -10)])
		"down":
			points = PackedVector2Array([center + Vector2(0, 26), center + Vector2(-8, 10), center + Vector2(8, 10)])
		_:
			points = PackedVector2Array([center + Vector2(26, 0), center + Vector2(10, -8), center + Vector2(10, 8)])
	host.draw_colored_polygon(points, Color(color.r, color.g, color.b, clampf(alpha, 0.0, 1.0)))

func draw_unit(host: Node2D, center: Vector2, card: Dictionary, facing: String, ui_font: Font) -> void:
	var body_color: Color = card["color"]
	host.draw_circle(center + Vector2(0, -16), 12, body_color)
	host.draw_rect(Rect2(center + Vector2(-12, -4), Vector2(24, 30)), body_color.darkened(0.18))
	match String(card["silhouette"]):
		"sailor":
			host.draw_rect(Rect2(center + Vector2(-18, -26), Vector2(36, 5)), Color("#d9e3df"))
			host.draw_line(center + Vector2(8, 2), center + Vector2(22, 10), Color("#d9e3df"), 3.0, false)
		"reader":
			host.draw_rect(Rect2(center + Vector2(-16, -8), Vector2(12, 16)), Color("#dbe8d8"))
		"hunter":
			host.draw_line(center + Vector2(8, -10), center + Vector2(28, -22), Color("#e4c48d"), 3.0, false)
		"judge":
			host.draw_line(center + Vector2(0, -30), center + Vector2(0, 6), Color("#f1e2a2"), 3.0, false)
		"diviner":
			host.draw_circle(center + Vector2(16, -15), 6, Color("#d7d4ef"))
	host.draw_circle(center + Vector2(0, -16), 4, Color("#ecf5d8"))
	draw_facing_arrow(host, Rect2(center - Vector2(32, 32), Vector2(64, 64)), facing, Color("#f0f7f7"))
	var block_count := int(card.get("effective_block_count", card.get("block_count", 0)))
	if block_count > 0:
		host.draw_string(ui_font, center + Vector2(-26, 42), "BLK %d" % block_count, HORIZONTAL_ALIGNMENT_LEFT, 56, 10, Color("#d9c690"))
