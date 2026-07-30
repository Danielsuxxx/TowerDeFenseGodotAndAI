extends Node2D

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const MAP_BACKGROUND = preload("res://assets/generated/runtime/fog_harbor_outer_1280x720.png")
const UNIT_SCENE = preload("res://scenes/towers/transcendent_unit.tscn")
const ENEMY_SCENE = preload("res://scenes/enemies/enemy.tscn")
const VIEW_SIZE := Vector2(1280, 720)
const SLOT_SIZE := Vector2(92, 64)
const CARD_SIZE := Vector2(190, 96)
const ANCHOR_POSITION := Vector2(930, 360)
const ENEMY_ROUTES := [
	[
		Vector2(78, 238),
		Vector2(184, 238),
		Vector2(262, 298),
		Vector2(408, 298),
		Vector2(500, 236),
		Vector2(620, 236),
		Vector2(714, 322),
		Vector2(846, 322),
		ANCHOR_POSITION
	],
	[
		Vector2(78, 548),
		Vector2(184, 548),
		Vector2(262, 486),
		Vector2(408, 486),
		Vector2(500, 548),
		Vector2(620, 548),
		Vector2(714, 454),
		Vector2(846, 454),
		ANCHOR_POSITION
	]
]

var session: GameSession
var slots: Array[Dictionary] = []
var feedback := ""
var feedback_color := Color("#9dd7d1")
var feedback_age := 0.0
var hover_slot_id := ""
var ui_font: FontFile = FontFile.new()
var units_by_slot: Dictionary = {}
var spawn_queue: Array[Dictionary] = []
var spawn_elapsed := 0.0
var spawn_active := false
var enemy_definitions := {
	"fog_zombie": {"id":"fog_zombie", "max_health":72.0, "move_speed":44.0, "reward":5, "color":Color("#9baeb2")},
	"mirror_wraith": {"id":"mirror_wraith", "max_health":108.0, "move_speed":58.0, "reward":8, "color":Color("#b7a9d4")},
	"iron_abomination": {"id":"iron_abomination", "max_health":240.0, "move_speed":30.0, "reward":15, "color":Color("#958a77")},
	"corruption_preacher": {"id":"corruption_preacher", "max_health":180.0, "move_speed":38.0, "reward":20, "color":Color("#9f6174")},
	"ritual_berserker": {"id":"ritual_berserker", "max_health":620.0, "move_speed":34.0, "reward":50, "color":Color("#bc4f4f")}
}

var ink := Color("#101923")
var fog_dark := Color("#182733")
var fog_mid := Color("#263c49")
var stone := Color("#435764")
var brass_dark := Color("#71562d")
var brass := Color("#c59a51")
var spirit := Color("#69d9dc")
var parchment := Color("#26343b")
var warning := Color("#d45b66")

func _ready() -> void:
	var font_error := ui_font.load_dynamic_font("res://assets/ui/fonts/NotoSansSC-wght.ttf")
	assert(font_error == OK)
	session = GameSessionScript.new()
	session.changed.connect(_on_session_changed)
	_create_slots()
	queue_redraw()

func _create_slots() -> void:
	var positions := [Vector2(200,320),Vector2(350,320),Vector2(500,320),Vector2(650,320),Vector2(800,320),Vector2(200,400),Vector2(350,400),Vector2(500,400),Vector2(650,400),Vector2(800,400)]
	for index in positions.size():
		slots.append({"id":"SLOT-%02d" % (index + 1), "center":positions[index]})

func _process(delta: float) -> void:
	if feedback_age > 0.0:
		feedback_age -= delta
		queue_redraw()
	if session.phase == GameSession.COMBAT:
		_process_combat(delta)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		hover_slot_id = _slot_at(event.position)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var card_index := _card_at(event.position)
		if card_index >= 0:
			session.select_card(session.hand[card_index].id)
			_set_feedback("已选择 %s。点击一座空闲部署格。" % session.hand[card_index].name, spirit)
			return
		var slot_id := _slot_at(event.position)
		if not slot_id.is_empty():
			if session.slot_occupants.has(slot_id) and session.selected_card_id.is_empty():
				session.select_unit(slot_id)
				_set_feedback(session.event_log[0], spirit)
				return
			var result := session.try_deploy(slot_id)
			if result.success:
				_spawn_unit(slot_id, result.unit)
			_set_feedback(result.reason, spirit if result.success else warning)
			return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_start_wave()
		elif event.keycode == KEY_U and not session.selected_slot_id.is_empty():
			var promotion := session.try_promote(session.selected_slot_id)
			if promotion.success and promotion.madness:
				_remove_unit(session.selected_slot_id)
			_set_feedback(promotion.reason, warning if promotion.get("madness", false) else spirit)
		elif event.keycode == KEY_S and not session.selected_slot_id.is_empty():
			var sold := session.try_sell(session.selected_slot_id)
			if sold.success:
				_remove_unit(session.selected_slot_id)
			_set_feedback(sold.reason, spirit if sold.success else warning)

func _on_session_changed() -> void:
	queue_redraw()

func _set_feedback(text: String, color: Color) -> void:
	feedback = text
	feedback_color = color
	feedback_age = 3.0
	queue_redraw()

func _spawn_unit(slot_id: String, unit_data: Dictionary) -> void:
	var instance: TranscendentUnit = UNIT_SCENE.instantiate()
	instance.position = _slot_center(slot_id)
	instance.configure(unit_data, slot_id)
	$World/RuntimeUnits.add_child(instance)
	units_by_slot[slot_id] = instance

func _remove_unit(slot_id: String) -> void:
	if units_by_slot.has(slot_id):
		units_by_slot[slot_id].queue_free()
		units_by_slot.erase(slot_id)

func _start_wave() -> void:
	var started := session.start_next_wave()
	if not started.success:
		_set_feedback(started.reason, warning)
		return
	spawn_queue.clear()
	for entry in started.definitions:
		for count in int(entry.count):
			spawn_queue.append({"id":entry.id, "route":(spawn_queue.size() + count) % 2})
	spawn_elapsed = 0.8
	spawn_active = true
	_set_feedback("第 %d 波开始。战斗期禁止部署。" % started.wave, warning)

func _process_combat(delta: float) -> void:
	if spawn_active:
		spawn_elapsed += delta
		if spawn_elapsed >= 0.8 and not spawn_queue.is_empty():
			spawn_elapsed = 0.0
			_spawn_enemy(spawn_queue.pop_front())
		if spawn_queue.is_empty():
			spawn_active = false
	var enemies: Array[Node] = []
	for child in $World/RuntimeEnemies.get_children():
		enemies.append(child)
	for unit in units_by_slot.values():
		if is_instance_valid(unit):
			unit.tick_attack(delta, enemies)
	if not spawn_active and $World/RuntimeEnemies.get_child_count() == 0:
		session.complete_wave()

func _spawn_enemy(request: Dictionary) -> void:
	var enemy: TowerDefenseEnemy = ENEMY_SCENE.instantiate()
	enemy.configure(enemy_definitions[request.id], ENEMY_ROUTES[request.route])
	enemy.defeated.connect(_on_enemy_defeated)
	enemy.reached_anchor.connect(_on_enemy_reached_anchor)
	$World/RuntimeEnemies.add_child(enemy)

func _on_enemy_defeated(enemy: TowerDefenseEnemy) -> void:
	if is_instance_valid(enemy):
		session.resolve_enemy_killed(enemy.reward)
		enemy.queue_free()

func _on_enemy_reached_anchor(enemy: TowerDefenseEnemy) -> void:
	if is_instance_valid(enemy):
		session.resolve_enemy_reached_anchor()
		enemy.queue_free()

func _slot_center(slot_id: String) -> Vector2:
	for slot in slots:
		if slot.id == slot_id:
			return slot.center
	return Vector2.ZERO

func _slot_at(point: Vector2) -> String:
	for slot in slots:
		var rect := Rect2(slot.center - SLOT_SIZE * 0.5, SLOT_SIZE)
		if rect.has_point(point):
			return slot.id
	return ""

func _card_at(point: Vector2) -> int:
	for index in session.hand.size():
		if _card_rect(index).has_point(point):
			return index
	return -1

func _card_rect(index: int) -> Rect2:
	return Rect2(Vector2(34 + index * 205, 602), CARD_SIZE)

func _draw() -> void:
	_draw_background()
	_draw_routes()
	_draw_anchor()
	_draw_slots_and_units()
	_draw_hud()

func _draw_background() -> void:
	# Approved scene visual only. Gameplay geometry remains code-defined and is drawn afterward.
	draw_texture_rect(MAP_BACKGROUND, Rect2(Vector2.ZERO, VIEW_SIZE), false)
	# Light cool wash preserves route, slot, unit and anchor readability over the detailed backdrop.
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.03, 0.08, 0.11, 0.12))

func _draw_lamp(pos: Vector2) -> void:
	draw_rect(Rect2(pos + Vector2(-2,0),Vector2(4,26)),brass_dark)
	draw_rect(Rect2(pos + Vector2(-7,-8),Vector2(14,10)),brass)
	draw_rect(Rect2(pos + Vector2(-3,-5),Vector2(6,5)),Color("#dff3bd"))

func _draw_routes() -> void:
	for route in ENEMY_ROUTES:
		for index in route.size()-1:
			draw_line(route[index],route[index+1],Color("#0e171f"),26.0,false)
			draw_line(route[index],route[index+1],stone,20.0,false)
			draw_line(route[index],route[index+1],Color("#637782"),2.0,false)
		for point in route:
			draw_circle(point,3.0,Color("#1a272e"),false,1.0,false)
	# Route entries.
	for route in ENEMY_ROUTES:
		var entry: Vector2 = route[0]
		draw_rect(Rect2(entry-Vector2(13,13),Vector2(26,26)),Color("#351f3d"))
		draw_rect(Rect2(entry-Vector2(9,9),Vector2(18,18)),Color("#7a3e73"))

func _draw_anchor() -> void:
	var p := ANCHOR_POSITION
	draw_circle(p,46,Color("#0f1d25"))
	draw_circle(p,39,brass_dark)
	draw_circle(p,31,Color("#20363b"))
	draw_circle(p,17,spirit)
	draw_circle(p,10,Color("#dff5d6"))
	draw_string(ui_font,p+Vector2(-24,70),"\u73b0\u5b9e\u951a\u70b9",HORIZONTAL_ALIGNMENT_LEFT,80,16,Color("#d5c291"))

func _draw_slots_and_units() -> void:
	for slot in slots:
		var id: String = slot.id
		var center: Vector2 = slot.center
		var rect := Rect2(center-SLOT_SIZE*0.5,SLOT_SIZE)
		var occupied := session.slot_occupants.has(id)
		var selected: bool = not session.selected_card_id.is_empty()
		var border := brass_dark
		var fill := Color("#1d3037")
		if id == hover_slot_id and not occupied:
			border = spirit if selected else brass
		if occupied:
			border = Color("#a98b59")
			fill = Color("#151f27")
		draw_rect(rect.grow(3),Color("#0d151b"))
		draw_rect(rect,border)
		draw_rect(rect.grow(-4),fill)
		draw_line(rect.position+Vector2(10,10),rect.end-Vector2(10,10),Color("#2c5960") if not occupied else Color("#3d4e56"),2.0,false)
		draw_line(Vector2(rect.end.x-10,rect.position.y+10),Vector2(rect.position.x+10,rect.end.y-10),Color("#2c5960") if not occupied else Color("#3d4e56"),2.0,false)
		draw_string(ui_font,rect.position+Vector2(7,57),id,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#8fa8a8"))
		if occupied:
			_draw_unit(center,session.slot_occupants[id])

func _draw_unit(center: Vector2, card: Dictionary) -> void:
	var c: Color = card.color
	# A small distinct silhouette per card; replaceable by registered sprite assets later.
	draw_circle(center+Vector2(0,-12),10,c)
	draw_rect(Rect2(center+Vector2(-10,-3),Vector2(20,25)),c.darkened(0.18))
	match card.silhouette:
		"sailor":
			draw_rect(Rect2(center+Vector2(-15,-23),Vector2(30,5)),Color("#d9e3df"))
			draw_line(center+Vector2(10,1),center+Vector2(22,10),Color("#d9e3df"),3,false)
		"reader":
			draw_rect(Rect2(center+Vector2(-15,-7),Vector2(10,14)),Color("#dbe8d8"))
		"hunter":
			draw_line(center+Vector2(8,-8),center+Vector2(26,-20),Color("#e4c48d"),3,false)
		"judge":
			draw_line(center+Vector2(0,-28),center+Vector2(0,6),Color("#f1e2a2"),3,false)
		"diviner":
			draw_circle(center+Vector2(15,-13),5,Color("#d7d4ef"))
	draw_circle(center+Vector2(0,-12),3,Color("#ecf5d8"))

func _draw_hud() -> void:
	# Top bar.
	draw_rect(Rect2(18,16,1244,48),Color("#0b131a"))
	draw_rect(Rect2(20,18,1240,44),parchment)
	draw_line(Vector2(20,62),Vector2(1260,62),brass,2.0,false)
	draw_string(ui_font,Vector2(40,47),"\u5931\u63a7\u5e8f\u5217\uff1a\u8be1\u79d8\u5854\u9632",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#e8d39b"))
	draw_string(ui_font,Vector2(430,44),"\u51c6\u5907\u671f  \u00b7  \u70b9\u51fb\u624b\u724c\uff0c\u518d\u70b9\u51fb\u90e8\u7f72\u683c",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#9eb2b7"))
	draw_string(ui_font,Vector2(1010,46),"\u7075\u6027  %03d" % session.current_spirit,HORIZONTAL_ALIGNMENT_LEFT,-1,22,spirit)
	# Feedback / event ribbon.
	var message := feedback if feedback_age > 0.0 else (session.event_log[0] if not session.event_log.is_empty() else "")
	var message_color := feedback_color if feedback_age > 0.0 else Color("#a9c4c3")
	draw_rect(Rect2(226,552,828,30),Color("#101b22"))
	draw_rect(Rect2(228,554,824,26),Color("#22353b"))
	draw_string(ui_font,Vector2(246,574),message,HORIZONTAL_ALIGNMENT_LEFT,790,15,message_color)
	# Hand panel.
	draw_rect(Rect2(18,594,1244,116),Color("#0b131a"))
	draw_rect(Rect2(20,596,1240,112),parchment)
	draw_line(Vector2(20,596),Vector2(1260,596),brass,2.0,false)
	draw_string(ui_font,Vector2(1060,626),"\u624b\u724c %d / 5" % session.hand.size(),HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#c8b886"))
	for index in session.hand.size():
		_draw_card(index,session.hand[index])

func _draw_card(index: int, card: Dictionary) -> void:
	var rect := _card_rect(index)
	var selected: bool = String(card.id) == session.selected_card_id
	var edge := spirit if selected else brass_dark
	draw_rect(rect.grow(3),Color("#0a1016"))
	draw_rect(rect,edge)
	draw_rect(rect.grow(-4),Color("#1b2a31"))
	draw_rect(Rect2(rect.position+Vector2(10,13),Vector2(50,64)),card.color.darkened(0.20))
	draw_circle(rect.position+Vector2(35,36),14,card.color)
	draw_rect(Rect2(rect.position+Vector2(23,48),Vector2(24,20)),card.color.darkened(0.25))
	draw_string(ui_font,rect.position+Vector2(73,34),card.name,HORIZONTAL_ALIGNMENT_LEFT,100,20,Color("#e6dcc0"))
	draw_string(ui_font,rect.position+Vector2(73,56),"\u4e5d\u5e8f \u00b7 %s" % card.pathway,HORIZONTAL_ALIGNMENT_LEFT,100,14,Color("#9db3b2"))
	draw_string(ui_font,rect.position+Vector2(73,78),"\u90e8\u7f72 30 \u7075\u6027",HORIZONTAL_ALIGNMENT_LEFT,105,14,spirit)
	if selected:
		draw_string(ui_font,rect.position+Vector2(10,91),"\u5df2\u9009\u62e9",HORIZONTAL_ALIGNMENT_LEFT,120,12,Color("#e4f4d0"))
