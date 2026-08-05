class_name GuideLayer
extends Node2D

## 首局引导：叙事开场 → 选卡 → 部署 → 开波 → 集火提示。
## 纯轮询驱动，不侵入玩法逻辑；高亮区域全部取自 HudLayout/格位元数据。

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const HudLayout = preload("res://scripts/ui/hud_layout.gd")
const SaveService = preload("res://scripts/services/save_service.gd")

var session: GameSession = null
var ui_font: Font = null
var slots: Array[Dictionary] = []
var step := -1  # -1 = 未启动, 0..N = 步骤, 99 = 完成
var step_age := 0.0
var finished := false

signal guide_finished

const NARRATIVE := [
	"雾港外环 · 灰雾之上",
	"非凡特性正在雾中躁动。锚点是这片区域最后的秩序。",
	"你是这里的守夜人。部署非凡者，守住锚点。"
]

func configure(game_session: GameSession, font: Font, board_slots: Array[Dictionary]) -> void:
	session = game_session
	ui_font = font
	slots = board_slots

func begin() -> void:
	if finished:
		return
	step = 0
	step_age = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if step < 0 or finished:
		return
	step_age += delta
	# 轮询触发推进
	match step:
		1:
			if session != null and not session.selected_card_id.is_empty():
				_advance()
		2:
			if session != null and session.slot_occupants.size() >= 1:
				_advance()
		3:
			if session != null and session.phase == GameSession.COMBAT:
				_advance()
		4:
			if step_age > 5.0:
				_advance()
	queue_redraw()

func _advance() -> void:
	step += 1
	step_age = 0.0
	if step > 4:
		_finish()

func _finish() -> void:
	finished = true
	SaveService.mark_guide_seen()
	guide_finished.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if step < 0 or finished:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_finish()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if step == 0:
			_advance()
			get_viewport().set_input_as_handled()

func _highlight_rect() -> Rect2:
	match step:
		1:
			return HudLayout.card_rect(0).grow(6)
		2:
			for slot in slots:
				if String(slot.get("zone", "")) == "INTERCEPT":
					return Rect2(Vector2(slot["center"]) - Vector2(48, 48), Vector2(96, 96))
			return Rect2()
		3:
			return HudLayout.action_rect("primary").grow(6)
	return Rect2()

func _step_text() -> String:
	match step:
		1:
			return "第一步：点击下方手牌选一张卡牌。卡牌标注了宜放位置——近战宜低地拦截，远程宜高地狙击。"
		2:
			return "第二步：棋盘上泛青色光的格位适合所选角色（低地挡怪，高地射远）。点击发光格完成部署。"
		3:
			return "第三步：点击左上【行动】按钮，迎击第 1 波。"
		4:
			return "交战中：点敌人集火；点自己的单位可升序列（更强但有失控风险）或卖出回收灵性。"
	return ""

func _draw() -> void:
	if step < 0 or finished or ui_font == null:
		return
	var view := BattlefieldLayout.VIEW_SIZE
	if step == 0:
		_draw_narrative(view)
		return
	# 步骤引导：暗化全屏，挖出高亮区
	var hi := _highlight_rect()
	var dark := Color(0.02, 0.04, 0.06, 0.62)
	if hi == Rect2():
		draw_rect(Rect2(Vector2.ZERO, view), dark)
	else:
		draw_rect(Rect2(Vector2.ZERO, Vector2(view.x, hi.position.y)), dark)
		draw_rect(Rect2(Vector2(0, hi.end.y), Vector2(view.x, view.y - hi.end.y)), dark)
		draw_rect(Rect2(Vector2(0, hi.position.y), Vector2(hi.position.x, hi.size.y)), dark)
		draw_rect(Rect2(Vector2(hi.end.x, hi.position.y), Vector2(view.x - hi.end.x, hi.size.y)), dark)
		var pulse := 0.6 + 0.4 * sin(step_age * 5.0)
		draw_rect(hi, Color("#69d9dc").lerp(Color.TRANSPARENT, 1.0 - pulse * 0.5), false, 3.0)
	# 文本框
	var text := _step_text()
	var box := Rect2(view.x * 0.5 - 300, view.y - 150, 600, 84)
	draw_rect(box.grow(3), Color("#0a1016"))
	draw_rect(box, Color("#20313a"))
	draw_rect(box.grow(-3), Color("#263c46"))
	draw_string(ui_font, box.position + Vector2(20, 32), text, HORIZONTAL_ALIGNMENT_LEFT, 560, 17, Color("#e8dfc0"))
	draw_string(ui_font, box.position + Vector2(20, 62), "按 Esc 跳过引导", HORIZONTAL_ALIGNMENT_LEFT, 300, 12, Color("#7d9499"))

func _draw_narrative(view: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, view), Color(0.03, 0.05, 0.08, 0.92))
	var cx := view.x * 0.5
	var y := view.y * 0.32
	draw_string(ui_font, Vector2(cx - 300, y), NARRATIVE[0], HORIZONTAL_ALIGNMENT_CENTER, 600, 34, Color("#e8d39b"))
	y += 64
	for i in range(1, NARRATIVE.size()):
		draw_string(ui_font, Vector2(cx - 300, y), NARRATIVE[i], HORIZONTAL_ALIGNMENT_CENTER, 600, 18, Color("#c8d5d0"))
		y += 34
	var pulse := 0.6 + 0.4 * sin(step_age * 4.0)
	draw_string(ui_font, Vector2(cx - 300, view.y * 0.68), "点击任意处开始引导", HORIZONTAL_ALIGNMENT_CENTER, 600, 16, Color("#69d9dc").lerp(Color("#2a4a4e"), 1.0 - pulse))
