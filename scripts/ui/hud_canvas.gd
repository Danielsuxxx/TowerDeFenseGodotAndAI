class_name HudCanvas
extends Node2D

## HUD 绘制层：挂在 CanvasLayer（layer=10）上，保证永远渲染在棋盘/单位等
## 世界节点之上，从结构上根除"瓦片盖住 UI"这类遮挡问题。

const MainHudRenderer = preload("res://scripts/ui/main_hud_renderer.gd")

var main_ref: Node2D = null
var renderer := MainHudRenderer.new()

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if main_ref == null or not is_instance_valid(main_ref):
		return
	if not main_ref.has_method("build_hud_state"):
		return
	var state: Dictionary = main_ref.build_hud_state()
	if state.is_empty():
		return
	renderer.draw(self, state)
