@tool
extends Node2D

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const BattlefieldRenderer = preload("res://scripts/ui/battlefield_renderer.gd")
const GameSessionScript = preload("res://scripts/services/game_session.gd")

const VIEW_SIZE := BattlefieldLayout.VIEW_SIZE
const SLOT_SIZE := BattlefieldLayout.SLOT_SIZE
const ANCHOR_POSITION := BattlefieldLayout.ANCHOR_POSITION
const ENEMY_ROUTES := BattlefieldLayout.ENEMY_ROUTES
const SLOT_LAYOUT := BattlefieldLayout.SLOT_LAYOUT

@export var show_background := true:
	set(value):
		show_background = value
		queue_redraw()

@export var show_routes := true:
	set(value):
		show_routes = value
		queue_redraw()

@export var show_slots := true:
	set(value):
		show_slots = value
		queue_redraw()

@export var show_anchor := true:
	set(value):
		show_anchor = value
		queue_redraw()

@export var dim_runtime_canvas := true:
	set(value):
		dim_runtime_canvas = value
		queue_redraw()

var brass_dark := Color("#71562d")
var brass := Color("#c59a51")
var spirit := Color("#69d9dc")
var route_entry := Color(0.49, 0.26, 0.46, 0.30)
var renderer := BattlefieldRenderer.new()
var preview_session: GameSession = GameSessionScript.new()
var preview_font: FontFile = FontFile.new()

func _ready() -> void:
	z_index = -50
	if not Engine.is_editor_hint():
		visible = false
		return
	preview_font.load_dynamic_font("res://assets/ui/fonts/NotoSansSC-wght.ttf")
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE or what == NOTIFICATION_VISIBILITY_CHANGED:
		queue_redraw()

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	if show_background:
		draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color("#101920"))
		draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.09, 0.14, 0.18, 0.84))
	if dim_runtime_canvas:
		draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.03, 0.08, 0.11, 0.14))
	renderer.draw_grid_board(self, preview_font, BattlefieldLayout.build_slots(), preview_session, "", brass, brass_dark, spirit)
	if show_routes:
		renderer.draw_routes(self, BattlefieldLayout.INGRESS_POINTS, ENEMY_ROUTES, [0.0, 0.0, 0.0], route_entry)
	if show_slots:
		renderer.draw_slots_and_units(self, BattlefieldLayout.build_slots(), SLOT_SIZE, preview_session, "", preview_font, brass, brass_dark, spirit)
	if show_anchor:
		renderer.draw_anchor(self, ANCHOR_POSITION, brass_dark, spirit, 0.0, preview_font, "ANCHOR")
