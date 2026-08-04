class_name MapSelectLayer
extends Node2D

## 选关界面：列出地图目录、星级、锁定状态。
## 点击进入对应关卡；位置全部由视图几何推导，无散落像素。

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const MapCatalog = preload("res://scripts/config/map_catalog.gd")
const SaveService = preload("res://scripts/services/save_service.gd")

signal map_chosen(map_id: String)

var ui_font: Font = null
var entries: Array[Dictionary] = []
var active := false

func configure(font: Font) -> void:
	ui_font = font

func open() -> void:
	entries.clear()
	var ids := MapCatalog.map_ids()
	for i in range(ids.size()):
		var data := MapCatalog.pack_data(ids[i])
		entries.append({
			"id": ids[i],
			"name": String(data.get("map_name", ids[i])),
			"desc": String(data.get("map_desc", "")),
			"stars": SaveService.map_stars(ids[i]),
			"unlocked": SaveService.is_map_unlocked(i, entries_from_ids(ids))
		})
	active = true
	queue_redraw()

func entries_from_ids(ids: Array) -> Array:
	var result: Array = []
	for map_id in ids:
		result.append({"id": map_id})
	return result

func _entry_rect(index: int) -> Rect2:
	var view := BattlefieldLayout.VIEW_SIZE
	var w := 380.0
	var h := 128.0
	var gap := 28.0
	var total := entries.size() * w + (entries.size() - 1) * gap
	var x := (view.x - total) * 0.5 + index * (w + gap)
	return Rect2(x, view.y * 0.38, w, h)

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in range(entries.size()):
			if _entry_rect(i).has_point(event.position):
				if bool(entries[i]["unlocked"]):
					active = false
					map_chosen.emit(String(entries[i]["id"]))
				get_viewport().set_input_as_handled()
				return

func _draw() -> void:
	if not active or ui_font == null:
		return
	var view := BattlefieldLayout.VIEW_SIZE
	draw_rect(Rect2(Vector2.ZERO, view), Color(0.03, 0.05, 0.08, 0.94))
	draw_string(ui_font, Vector2(view.x * 0.5 - 300, view.y * 0.22), "失控序列 · 守夜档案", HORIZONTAL_ALIGNMENT_CENTER, 600, 32, Color("#e8d39b"))
	draw_string(ui_font, Vector2(view.x * 0.5 - 300, view.y * 0.28), "选择要守卫的区域", HORIZONTAL_ALIGNMENT_CENTER, 600, 16, Color("#9eb2b7"))
	for i in range(entries.size()):
		_draw_entry(i)

func _draw_entry(index: int) -> void:
	var entry := entries[index]
	var rect := _entry_rect(index)
	var unlocked := bool(entry["unlocked"])
	draw_rect(rect.grow(3), Color("#0a1016"))
	draw_rect(rect, Color("#c59a51") if unlocked else Color("#3a444a"))
	draw_rect(rect.grow(-4), Color("#1b2a31") if unlocked else Color("#151d22"))
	var text_color := Color("#e6dcc0") if unlocked else Color("#5d6d72")
	var dim := Color("#9db3b2") if unlocked else Color("#4a585c")
	draw_string(ui_font, rect.position + Vector2(22, 36), "第 %d 夜 · %s" % [index + 1, String(entry["name"])], HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 44, 22, text_color)
	draw_string(ui_font, rect.position + Vector2(22, 64), String(entry["desc"]), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 44, 13, dim)
	var stars := int(entry["stars"])
	var star_text := ""
	for s in range(3):
		star_text += "★" if s < stars else "☆"
	draw_string(ui_font, rect.position + Vector2(22, 96), star_text, HORIZONTAL_ALIGNMENT_LEFT, 140, 22, Color("#e8d39b") if unlocked else Color("#4a585c"))
	if not unlocked:
		draw_string(ui_font, rect.position + Vector2(rect.size.x - 120, 96), "未解锁", HORIZONTAL_ALIGNMENT_RIGHT, 100, 14, Color("#5d6d72"))
	else:
		draw_string(ui_font, rect.position + Vector2(rect.size.x - 120, 96), "点击进入", HORIZONTAL_ALIGNMENT_RIGHT, 100, 14, Color("#69d9dc"))
