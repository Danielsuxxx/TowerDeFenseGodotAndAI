class_name CombatFxLayer
extends Node2D

## 战斗特效层 v2：途径专属攻击表现，纯视觉、零玩法依赖。
## 暴君=投矛突刺 / 空想家=心灵涟漪 / 红祭司=枪火曳光 / 审判者=裁决光柱 / 愚者=灵视飞星。
## 通用：命中火花、阻挡撞击、死亡消散、锚点震击。

var bolts: Array[Dictionary] = []
var sparks: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var motes: Array[Dictionary] = []
var beams: Array[Dictionary] = []
var atlas_bursts: Array[Dictionary] = []
var shake_strength := 0.0
var pathway_atlas: Texture2D = null

const BOLT_SPEED := 680.0
const SPARK_LIFE := 0.22
const RING_LIFE := 0.5
const MOTE_LIFE := 0.65
const BEAM_LIFE := 0.34
const ATLAS_CELL := Vector2(256, 256)
const ATLAS_COLUMNS := 4
const PATHWAY_ATLAS_PATH := "res://assets/generated/runtime/fx/pathway_skill_fx_atlas.png"
const PATHWAY_ROWS := {
	"tyrant": 0,
	"visionary": 1,
	"red_priest": 2,
	"justiciar": 3,
	"fool": 4
}

func _ready() -> void:
	add_to_group("combat_fx")
	z_index = 1000
	if ResourceLoader.exists(PATHWAY_ATLAS_PATH):
		pathway_atlas = load(PATHWAY_ATLAS_PATH) as Texture2D

## 途径分发：一次攻击的完整表现
func spawn_pathway_attack(pathway: String, from_pos: Vector2, to_pos: Vector2, color: Color) -> void:
	var direction := (to_pos - from_pos).normalized()
	if _spawn_atlas_burst(pathway, to_pos, direction):
		queue_redraw()
		return
	_spawn_legacy_pathway_attack(pathway, from_pos, to_pos, color)
	queue_redraw()

func _spawn_legacy_pathway_attack(pathway: String, from_pos: Vector2, to_pos: Vector2, color: Color) -> void:
	match pathway:
		"tyrant":
			# 风暴投矛：源点蓄电、矛形弹体、落点海啸冲击。
			bolts.append({"from": from_pos, "to": to_pos, "pos": from_pos, "color": color, "style": "spear"})
			rings.append({"pos": from_pos, "color": color, "age": 0.0, "max_radius": 16.0, "life": 0.24})
		"visionary":
			# 心灵冲击：短暂精神连线，把视觉注意力从施法者交给目标。
			beams.append({"from": from_pos, "to": to_pos, "color": color, "age": 0.0, "style": "mind_link"})
			rings.append({"pos": to_pos, "color": color, "age": 0.0, "max_radius": 38.0, "life": 0.38})
			rings.append({"pos": to_pos, "color": Color.WHITE, "age": 0.0, "max_radius": 16.0, "life": 0.22})
			sparks.append({"pos": to_pos + Vector2(0, -16), "color": color, "age": 0.0})
		"red_priest":
			# 枪火：高速双层曳光、方向明确的枪口焰、紧凑爆点。
			beams.append({"from": from_pos, "to": to_pos, "color": color, "age": 0.0, "style": "tracer"})
			sparks.append({"pos": from_pos + (to_pos - from_pos).normalized() * 20.0, "color": Color("#ffd98a"), "age": 0.0, "block": true})
			sparks.append({"pos": to_pos, "color": color, "age": 0.0})
		"justiciar":
			# 裁决：竖直轴线压过战场流向，建立最强的终局轮廓。
			beams.append({"from": to_pos + Vector2(0, -220), "to": to_pos, "color": color, "age": 0.0, "style": "pillar"})
			rings.append({"pos": to_pos, "color": color, "age": 0.0, "max_radius": 42.0, "life": 0.44})
		"fool":
			# 灵视飞星：漂移弹体与占卜星盘在命中点完成闭环。
			bolts.append({"from": from_pos, "to": to_pos, "pos": from_pos, "color": color, "style": "orb"})
		_:
			bolts.append({"from": from_pos, "to": to_pos, "pos": from_pos, "color": color, "style": "bolt"})

func _spawn_atlas_burst(pathway: String, pos: Vector2, direction: Vector2) -> bool:
	if pathway_atlas == null or not PATHWAY_ROWS.has(pathway):
		return false
	var oriented := pathway == "tyrant" or pathway == "red_priest"
	var scale_by_pathway := {
		"tyrant": 0.44,
		"visionary": 0.42,
		"red_priest": 0.44,
		"justiciar": 0.54,
		"fool": 0.48
	}
	atlas_bursts.append({
		"pathway": pathway,
		"row": int(PATHWAY_ROWS[pathway]),
		"pos": pos,
		"rotation": direction.angle() if oriented and direction != Vector2.ZERO else 0.0,
		"scale": float(scale_by_pathway.get(pathway, 0.44)),
		"age": 0.0,
		"life": 0.48 if pathway != "justiciar" else 0.58
	})
	return true

func spawn_bolt(from_pos: Vector2, to_pos: Vector2, color: Color) -> void:
	bolts.append({"from": from_pos, "to": to_pos, "pos": from_pos, "color": color, "style": "bolt"})
	queue_redraw()

func spawn_hit_spark(pos: Vector2, color: Color, style: String = "") -> void:
	sparks.append({"pos": pos, "color": color, "age": 0.0})
	if style == "spear":
		rings.append({"pos": pos, "color": Color("#8ff7ff"), "age": 0.0, "max_radius": 34.0, "life": 0.32})
	elif style == "orb":
		for i in range(5):
			var angle := TAU * float(i) / 5.0
			motes.append({"pos": pos, "vel": Vector2.from_angle(angle) * 38.0, "color": color, "age": 0.0})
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
		var speed: float = BOLT_SPEED if String(bolt.get("style", "bolt")) != "orb" else BOLT_SPEED * 0.72
		var to: Vector2 = bolt["to"]
		var pos: Vector2 = bolt["pos"]
		var step := to - pos
		var dist := step.length()
		var travel := speed * delta
		if dist <= travel:
			spawn_hit_spark(to, bolt["color"], String(bolt.get("style", "")))
			bolts.remove_at(bolt_i)
		else:
			bolt["pos"] = pos + step.normalized() * travel
		bolt_i -= 1
	_age_list(sparks, delta, SPARK_LIFE)
	_age_list(beams, delta, BEAM_LIFE)
	for ring in rings:
		var life := float(ring.get("life", RING_LIFE))
		ring["age"] = float(ring["age"]) + delta
	var ring_i := rings.size() - 1
	while ring_i >= 0:
		if float(rings[ring_i]["age"]) >= float(rings[ring_i].get("life", RING_LIFE)):
			rings.remove_at(ring_i)
		ring_i -= 1
	for mote in motes:
		mote["pos"] = mote["pos"] + mote["vel"] * delta
		mote["vel"] = mote["vel"] * (1.0 - delta * 2.4)
	_age_list(motes, delta, MOTE_LIFE)
	for burst in atlas_bursts:
		burst["age"] = float(burst["age"]) + delta
	var burst_i := atlas_bursts.size() - 1
	while burst_i >= 0:
		if float(atlas_bursts[burst_i]["age"]) >= float(atlas_bursts[burst_i]["life"]):
			atlas_bursts.remove_at(burst_i)
		burst_i -= 1
	if bolts.is_empty() and sparks.is_empty() and rings.is_empty() and motes.is_empty() and beams.is_empty() and atlas_bursts.is_empty():
		return
	queue_redraw()

func _age_list(list: Array[Dictionary], delta: float, life: float) -> void:
	var i := list.size() - 1
	while i >= 0:
		list[i]["age"] = float(list[i]["age"]) + delta
		if float(list[i]["age"]) >= life:
			list.remove_at(i)
		i -= 1

func _draw_bolt(bolt: Dictionary) -> void:
	var pos: Vector2 = bolt["pos"]
	var color: Color = bolt["color"]
	var dir: Vector2 = (Vector2(bolt["to"]) - Vector2(bolt["from"])).normalized()
	match String(bolt.get("style", "bolt")):
		"spear":
			var tip := pos + dir * 14.0
			var tail := pos - dir * 12.0
			var side := dir.orthogonal() * 3.2
			draw_line(tail, tip, color, 3.0, true)
			draw_colored_polygon(PackedVector2Array([tip + dir * 7.0, tip - dir * 4.0 + side, tip - dir * 4.0 - side]), Color.WHITE)
		"orb":
			draw_circle(pos, 6.5, Color(color.r, color.g, color.b, 0.32))
			draw_circle(pos, 3.6, color)
			draw_circle(pos - dir * 10.0, 2.0, Color(color.r, color.g, color.b, 0.5))
			draw_circle(pos - dir * 17.0, 1.4, Color(color.r, color.g, color.b, 0.3))
		_:
			var tail := Vector2(bolt["from"]).lerp(pos, 0.55)
			draw_line(tail, pos, Color(color.r, color.g, color.b, 0.55), 3.0, true)
			draw_circle(pos, 4.5, color)
			draw_circle(pos, 2.0, Color.WHITE)

func _draw_beam(beam: Dictionary) -> void:
	var t := float(beam["age"]) / BEAM_LIFE
	var alpha := 1.0 - t
	var color: Color = beam["color"]
	match String(beam.get("style", "tracer")):
		"tracer":
			draw_line(beam["from"], beam["to"], Color(color.r, color.g, color.b, alpha * 0.34), 7.0, true)
			draw_line(beam["from"], beam["to"], Color(1, 1, 1, alpha * 0.95), 2.0, true)
		"mind_link":
			var from: Vector2 = beam["from"]
			var to: Vector2 = beam["to"]
			var delta := to - from
			for i in range(7):
				var start := from + delta * (float(i) / 7.0)
				var finish := from + delta * ((float(i) + 0.52) / 7.0)
				draw_line(start, finish, Color(color.r, color.g, color.b, alpha * 0.55), 1.8, true)
		"pillar":
			var to: Vector2 = beam["to"]
			var w := 16.0 * (1.0 - t * 0.5)
			var top := to + Vector2(0, -220)
			draw_colored_polygon(PackedVector2Array([
				top + Vector2(-w * 0.4, 0), top + Vector2(w * 0.4, 0),
				to + Vector2(w, 0), to + Vector2(-w, 0)
			]), Color(color.r, color.g, color.b, alpha * 0.45))
			draw_line(top, to, Color(1, 1, 1, alpha * 0.8), 2.5, true)

func _draw_atlas_burst(burst: Dictionary) -> void:
	if pathway_atlas == null:
		return
	var life: float = float(burst["life"])
	var t := clampf(float(burst["age"]) / life, 0.0, 0.999)
	var frame := mini(ATLAS_COLUMNS - 1, int(t * float(ATLAS_COLUMNS)))
	var row := int(burst["row"])
	var region := Rect2(Vector2(frame, row) * ATLAS_CELL, ATLAS_CELL)
	var size := ATLAS_CELL * float(burst["scale"])
	var alpha := 1.0 if t < 0.72 else (1.0 - t) / 0.28
	draw_set_transform(Vector2(burst["pos"]), float(burst["rotation"]), Vector2.ONE)
	draw_texture_rect_region(pathway_atlas, Rect2(-size * 0.5, size), region, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw() -> void:
	for beam in beams:
		_draw_beam(beam)
	for burst in atlas_bursts:
		_draw_atlas_burst(burst)
	for bolt in bolts:
		_draw_bolt(bolt)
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
		var life := float(ring.get("life", RING_LIFE))
		var t := float(ring["age"]) / life
		var pos: Vector2 = ring["pos"]
		var color: Color = ring["color"]
		var radius := lerpf(6.0, float(ring["max_radius"]), t)
		draw_arc(pos, radius, 0.0, TAU, 24, Color(color.r, color.g, color.b, (1.0 - t) * 0.9), 2.5, true)
	for mote in motes:
		var t := float(mote["age"]) / MOTE_LIFE
		var color: Color = mote["color"]
		draw_circle(mote["pos"], 2.2 * (1.0 - t * 0.6), Color(color.r, color.g, color.b, 1.0 - t))

static func instance_for(node: Node) -> CombatFxLayer:
	if node == null or not node.is_inside_tree():
		return null
	var tree := node.get_tree()
	if tree == null:
		return null
	var found := tree.get_first_node_in_group("combat_fx")
	return found as CombatFxLayer
