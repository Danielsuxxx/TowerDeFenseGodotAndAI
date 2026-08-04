@tool
class_name BoardDecorations
extends Node2D

## Draws decorative atlas sprites at metadata-defined placements
## (resources/assets/atlas-map.v1.json "placements"). Presentation only.
## Placements reference layout anchor points or tile coordinates, never raw pixels.

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

const TILESET_TEXTURE := "res://assets/generated/runtime/atlas/terrain_tiles.png"
const ATLAS_MAP := "res://resources/assets/atlas-map.v1.json"
const CELL := Vector2(96, 96)

var _texture: Texture2D = null
var _placements: Array = []

func _ready() -> void:
	_reload()
	if not Engine.is_editor_hint():
		set_process(false)

func _reload() -> void:
	if ResourceLoader.exists(TILESET_TEXTURE):
		_texture = load(TILESET_TEXTURE)
	_placements = _load_placements()
	queue_redraw()

func _load_placements() -> Array:
	if not FileAccess.file_exists(ATLAS_MAP):
		return []
	var file := FileAccess.open(ATLAS_MAP, FileAccess.READ)
	if file == null:
		return []
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		return []
	return Array(Dictionary(parsed).get("placements", []))

func _resolve_position(placement: Dictionary) -> Vector2:
	var offset := Vector2(float(placement.get("dx", 0.0)), float(placement.get("dy", 0.0)))
	if placement.has("tile"):
		var parts := String(placement["tile"]).split(":")
		if parts.size() == 2:
			return BattlefieldLayout.tile_center(Vector2i(int(parts[0]), int(parts[1]))) + offset
	match String(placement.get("at", "")):
		"ingress_north":
			return Vector2(BattlefieldLayout.INGRESS_POINTS["NORTH_BREACH"]) + offset
		"ingress_south":
			return Vector2(BattlefieldLayout.INGRESS_POINTS["SOUTH_BREACH"]) + offset
		"anchor":
			return BattlefieldLayout.ANCHOR_POSITION + offset
	return offset

func _draw() -> void:
	if _texture == null:
		return
	for placement_variant in _placements:
		var placement: Dictionary = placement_variant
		var cell: String = String(placement.get("cell", ""))
		var parts := cell.split(":")
		if parts.size() != 2:
			continue
		var region := Rect2(Vector2(int(parts[0]), int(parts[1])) * CELL, CELL)
		var center := _resolve_position(placement)
		draw_texture_rect_region(_texture, Rect2(center - CELL * 0.5, CELL), region)
