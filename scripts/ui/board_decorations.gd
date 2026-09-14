@tool
class_name BoardDecorations
extends Node2D

## Draws decorative atlas sprites at metadata-defined placements
## (resources/assets/atlas-map.v1.json "placements" + "scatter"). Presentation only.
## Placements reference layout anchor points or tile coordinates, never raw pixels.
## Scatter 装饰按格位哈希确定性撒布，只落在 open 格，绝不动路径/部署/禁行。

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

const TILESET_TEXTURE := "res://assets/generated/runtime/atlas/terrain_tiles.png"
const ATLAS_MAP := "res://resources/assets/atlas-map.v1.json"
const CELL := Vector2(96, 96)

var _texture: Texture2D = null
var _placements: Array = []
var _scatter: Array[Dictionary] = []
var _cutout_cell_ids: Dictionary = {}
var _cutout_textures: Dictionary = {}

func _ready() -> void:
	_reload()
	if not Engine.is_editor_hint():
		set_process(false)

func _reload() -> void:
	if ResourceLoader.exists(TILESET_TEXTURE):
		_texture = load(TILESET_TEXTURE)
	var doc := _load_doc()
	_placements = Array(doc.get("placements", []))
	_scatter = _build_scatter(Dictionary(doc.get("scatter", {})))
	_build_cutout_cache(Dictionary(doc.get("cells", {})))
	queue_redraw()

func _build_cutout_cache(cells: Dictionary) -> void:
	_cutout_cell_ids.clear()
	_cutout_textures.clear()
	if _texture == null:
		return
	for cell_variant in cells.keys():
		var cell_id := String(cell_variant)
		var semantic := String(Dictionary(cells[cell_variant]).get("semantic", ""))
		if semantic.begins_with("deco_") or semantic in ["ingress_portal", "anchor_ring", "mist_wisp"]:
			_cutout_cell_ids[cell_id] = true

func _cutout_texture(cell_id: String, parts: PackedStringArray) -> Texture2D:
	if _cutout_textures.has(cell_id):
		return _cutout_textures[cell_id]
	if _texture == null or parts.size() != 2:
		return null
	var source := _texture.get_image()
	if source == null or source.is_empty():
		return null
	var region := Rect2i(Vector2i(int(parts[0]), int(parts[1])) * Vector2i(CELL), Vector2i(CELL))
	var image := source.get_region(region)
	image.convert(Image.FORMAT_RGBA8)
	# Generated decoration cells use exact black as a chroma-key backdrop.  It
	# must never appear as a square in the composed scene.
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var pixel := image.get_pixel(x, y)
			# Import compression can lift source #000000 a few quantization steps.
			if pixel.r <= 0.12 and pixel.g <= 0.12 and pixel.b <= 0.12:
				pixel.a = 0.0
				image.set_pixel(x, y, pixel)
	var texture := ImageTexture.create_from_image(image)
	_cutout_textures[cell_id] = texture
	return texture

func _draw_cell(cell_id: String, center: Vector2, size: Vector2, modulate: Color = Color.WHITE) -> void:
	var parts := cell_id.split(":")
	if parts.size() != 2:
		return
	var target := Rect2(center - size * 0.5, size)
	if _cutout_cell_ids.has(cell_id):
		var cutout := _cutout_texture(cell_id, parts)
		if cutout != null:
			draw_texture_rect(cutout, target, false, modulate)
			return
	var region := Rect2(Vector2(int(parts[0]), int(parts[1])) * CELL, CELL)
	draw_texture_rect_region(_texture, target, region, modulate)

func _load_doc() -> Dictionary:
	if not FileAccess.file_exists(ATLAS_MAP):
		return {}
	var file := FileAccess.open(ATLAS_MAP, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		return parsed
	return {}

func _build_scatter(config: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if config.is_empty():
		return result
	var density := float(config.get("density_percent", 0)) / 100.0
	var pool: Array = config.get("pool", [])
	var scale := float(config.get("scale", 1.0))
	if pool.is_empty() or density <= 0.0:
		return result
	var direction_map: Dictionary = BattlefieldLayout.route_direction_map()
	var blocked: Dictionary = BattlefieldLayout.blocked_tile_key_set()
	var slot_tiles := {}
	for slot: Dictionary in BattlefieldLayout.build_slots():
		slot_tiles[BattlefieldLayout.tile_key(slot["tile"])] = true
	for row in range(BattlefieldLayout.GRID_ROWS):
		for column in range(BattlefieldLayout.GRID_COLUMNS):
			var tile := Vector2i(column, row)
			var key := BattlefieldLayout.tile_key(tile)
			if direction_map.has(key) or blocked.has(key) or slot_tiles.has(key):
				continue
			var roll := float(abs(hash("scatter:%s" % key)) % 1000) / 1000.0
			if roll >= density:
				continue
			var cell := String(pool[abs(hash("scatter-cell:%s" % key)) % pool.size()])
			result.append({"cell": cell, "center": BattlefieldLayout.tile_center(tile), "scale": scale})
	return result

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
	for item in _scatter:
		var cell_id := String(item["cell"])
		var size: Vector2 = CELL * float(item["scale"])
		var center: Vector2 = item["center"]
		_draw_cell(cell_id, center, size, Color(1, 1, 1, 0.85))
	for placement_variant in _placements:
		var placement: Dictionary = placement_variant
		var cell_id: String = String(placement.get("cell", ""))
		var center := _resolve_position(placement)
		var semantic := String(placement.get("semantic", ""))
		if semantic != "ingress_portal" and not BattlefieldLayout.board_rect().has_point(center):
			continue
		_draw_cell(cell_id, center, CELL)
