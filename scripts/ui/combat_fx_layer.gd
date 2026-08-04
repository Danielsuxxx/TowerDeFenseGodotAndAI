class_name CombatFxLayer
extends Node2D

## 战斗特效层：纯视觉、零玩法依赖。
## 弹道（途径色光矢）、命中火花、阻挡撞击、死亡消散、锚点震击。
## 所有特效从瓦片/单位世界坐标出发，不涉及任何布局重定义。

var bolts: Array[Dictionary] = []
var sparks: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var motes: Array[Dictionary] = []
var shake_strength := 0.0

const BOLT_SPEED := 620.0
const SPARK_LIFE := 0.22
const RING_LIFE := 0.5
const MOTE_LIFE := 0.65

func _ready() -> void:
	add_to_group("combat_fx")

func spawn_bolt(from_pos: Vector2, to_pos: Vector2, color: Color) -> void:
	bolts.append({"from": from_pos, "to": to_pos, "pos": from_pos, "color": color})
	queue_redraw()

func spawn_hit_spark(pos: Vector2, color: Color) -> void:
	sparks.append({"pos": pos, "color": color, "age": 0.0})
	queue_redraw()

func spawn_block_clash(pos: Vector2) -> void:
	sparks.append({"pos": pos, "color": Color("#f2e2a8"), "age": 0.0, "block": true})
	queue_redraw()

func spawn_death_dissolve(pos: Vector2, color: Color) -> void:
	rings.append({"pos": pos, "color": color, "age": 0.0, "max_radius": 34.0})
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		motes.append({
			"pos": pos,
			"vel": Vector2(cos(angle), sin(angle)) * (34.0 + 12.0 * (i % 3)),
			"color": color,
			"age": 0.0
		})
	queue_redraw()

func spawn_anchor_hit(pos: Vector2) -> void:
	rings.append({"pos": pos, "color": Color("#d45b66"), "age": 0.0, "max_radius": 64.0})
	shake_strength = 6.0
	queue_redraw()

func _process(delta: float) -> void:
	shake_strength = maxf(0.0, shake_strength - delta * 14.0)
	var bolt_i := bolts.size() - 1
	while bolt_i >= 0:
		var bolt := bolts[bolt_i]
		var to: Vector2 = bolt["to"]
		var pos: Vector2 = bolt["pos"]
		var step := to - pos
		var dist := step.length()
		var travel := BOLT_SPEED * delta
		if dist <= travel:
			spawn_hit_spark(to, bolt["color"])
			bolts.remove_at(bolt_i)
		else:
			bolt["pos"] = pos + step.normalized() * travel
		bolt_i -= 1
	_age_list(sparks, delta, SPARK_LIFE)
	_age_list(rings, delta, RING_LIFE)
	for mote in motes:
		mote["pos"] = mote["pos"] + mote["vel"] * delta
		mote["vel"] = mote["vel"] * (1.0 - delta * 2.4)
	_age_list(motes, delta, MOTE_LIFE)
	if bolts.is_empty() and sparks.is_empty() and rings.is_empty() and motes.is_empty():
		return
	queue_redraw()

func _age_list(list: Array[Dictionary], delta: float, life: float) -> void:
	var i := list.size() - 1
	while i >= 0:
		list[i]["age"] = float(list[i]["age"]) + delta
		if float(list[i]["age"]) >= life:
			list.remove_at(i)
		i -= 1

func _draw() -> void:
	for bolt in bolts:
		var from_pos: Vector2 = bolt["from"]
		var pos: Vector2 = bolt["pos"]
		var color: Color = bolt["color"]
		var tail := from_pos.lerp(pos, 0.55)
		draw_line(tail, pos, Color(color.r, color.g, color.b, 0.55), 3.0, true)
		draw_circle(pos, 4.5, color)
		draw_circle(pos, 2.0, Color.WHITE)
	for spark in sparks:
		var t := float(spark["age"]) / SPARK_LIFE
		var pos: Vector2 = spark["pos"]
		var color: Color = spark["color"]
		var alpha := 1.0 - t
		if spark.get("block", false):
			draw_arc(pos, 8.0 + t * 10.0, -0.6, 0.6, 8, Color(color.r, color.g, color.b, alpha), 2.5, true)
			draw_arc(pos, 8.0 + t * 10.0, PI - 0.6, PI + 0.6, 8, Color(color.r, color.g, color.b, alpha), 2.5, true)
		else:
			draw_circle(pos, (1.0 - t * 0.5) * 9.0, Color(color.r, color.g, color.b, alpha * 0.7))
			draw_arc(pos, 4.0 + t * 14.0, 0.0, TAU, 12, Color(1, 1, 1, alpha), 1.5, true)
	for ring in rings:
		var t := float(ring["age"]) / RING_LIFE
		var pos: Vector2 = ring["pos"]
		var color: Color = ring["color"]
		var radius := lerpf(6.0, float(ring["max_radius"]), t)
		draw_arc(pos, radius, 0.0, TAU, 24, Color(color.r, color.g, color.b, (1.0 - t) * 0.9), 2.5, true)
	for mote in motes:
		var t := float(mote["age"]) / MOTE_LIFE
		var color: Color = mote["color"]
		draw_circle(mote["pos"], 2.2 * (1.0 - t * 0.6), Color(color.r, color.g, color.b, 1.0 - t))

static func instance_for(node: Node) -> CombatFxLayer:
	if node == null or node.get_tree() == null:
		return null
	var found := node.get_tree().get_first_node_in_group("combat_fx")
	return found as CombatFxLayer
