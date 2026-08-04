class_name BattlefieldOverlayNode
extends Node2D

## Draws board overlays (route flow arrows, slot badges, selection, anchor)
## above the TileBoard TileMapLayer. Presentation only; no gameplay state.

var host_main: Node2D = null

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if host_main != null and host_main.has_method("_draw_board_overlay"):
		host_main._draw_board_overlay(self)
