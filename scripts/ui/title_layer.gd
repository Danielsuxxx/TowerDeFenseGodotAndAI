class_name TitleLayer
extends Node2D

## 标题画面：全屏原画 + 大字 Logo + 脉动"点击屏幕开始"。
## 原画缺失时退化为雾色渐变底，标题层永远是流程第一站。

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

signal title_dismissed

const TITLE_ART := "res://assets/generated/runtime/ui/title_art.png"

var ui_font: Font = null
var active := false
var age := 0.0
var _art: Texture2D = null

func configure(font: Font) -> void:
	ui_font = font
	# 注意：新落盘的图片尚未走导入管线，ResourceLoader.exists 会误报 false；
	# 这里直接用文件存在性 + Image 加载，绕开导入时序问题。
	if FileAccess.file_exists(TITLE_ART):
		var img := Image.load_from_file(TITLE_ART)
		if img != null:
			_art = ImageTexture.create_from_image(img)

func open() -> void:
	active = true
	age = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if not active:
		return
	age += delta
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	var dismiss := false
	if event is InputEventMouseButton and event.pressed:
		dismiss = true
	elif event is InputEventKey and event.pressed and not event.echo:
		dismiss = true
	if dismiss:
		active = false
		title_dismissed.emit()
		get_viewport().set_input_as_handled()
		queue_free()

func _draw() -> void:
	if not active or ui_font == null:
		return
	var view := BattlefieldLayout.VIEW_SIZE
	# 底：原画或雾色渐变
	if _art != null:
		draw_texture_rect(_art, Rect2(Vector2.ZERO, view), false)
		draw_rect(Rect2(Vector2.ZERO, view), Color(0.02, 0.05, 0.07, 0.35))
	else:
		for i in range(24):
			var t := float(i) / 23.0
			var band := Rect2(0, view.y * t, view.x, view.y / 23.0 + 2.0)
			draw_rect(band, Color("#0b141b").lerp(Color("#1d3038"), t))
	# 顶部压暗，Logo 区更聚焦
	var top_shade := Rect2(0, 0, view.x, view.y * 0.45)
	draw_rect(top_shade, Color(0.02, 0.04, 0.06, 0.45))
	# Logo
	var cx := view.x * 0.5
	var ly := view.y * 0.26
	draw_string(ui_font, Vector2(cx - 420, ly + 3), "失控序列", HORIZONTAL_ALIGNMENT_CENTER, 840, 86, Color(0.05, 0.08, 0.10, 0.85))
	draw_string(ui_font, Vector2(cx - 420, ly), "失控序列", HORIZONTAL_ALIGNMENT_CENTER, 840, 86, Color("#e8d39b"))
	draw_string(ui_font, Vector2(cx - 420, ly + 58), "诡 秘 塔 防", HORIZONTAL_ALIGNMENT_CENTER, 840, 30, Color("#9ec9c4"))
	# 分隔饰线
	var line_y := ly + 86.0
	draw_line(Vector2(cx - 150, line_y), Vector2(cx - 40, line_y), Color("#71562d"), 2.0)
	draw_line(Vector2(cx + 40, line_y), Vector2(cx + 150, line_y), Color("#71562d"), 2.0)
	draw_circle(Vector2(cx, line_y), 5.0, Color("#69d9dc"))
	# 脉动开始提示（背后压暗条保证任何原画下都可读）
	var hint_y := view.y * 0.78
	draw_rect(Rect2(cx - 220, hint_y - 30, 440, 78), Color(0.02, 0.05, 0.07, 0.52))
	var pulse := 0.55 + 0.45 * sin(age * 3.2)
	var hint_color := Color("#69d9dc").lerp(Color("#23484c"), 1.0 - pulse)
	draw_string(ui_font, Vector2(cx - 300, hint_y), "点 击 屏 幕 开 始", HORIZONTAL_ALIGNMENT_CENTER, 600, 24, hint_color)
	draw_string(ui_font, Vector2(cx - 300, hint_y + 34), "雾港需要你，守夜人", HORIZONTAL_ALIGNMENT_CENTER, 600, 14, Color("#9eb2b7"))
