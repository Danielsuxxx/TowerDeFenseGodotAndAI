@tool
class_name TileBoardPainter
extends TileMapLayer

## Paints the battlefield terrain from BattlefieldLayout authority.
## Runs in the editor (tool) and at runtime so the board is visible in both.
## Tile semantics & variants follow resources/assets/atlas-map.v1.json (8x5 cells, 96px).
## 变体选取：按格位 key 哈希确定性选择，同格永远同皮，改布局不串味。

const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

const TILESET_TEXTURE := "res://assets/generated/runtime/atlas/terrain_tiles.png"
const ATLAS_COLUMNS := 8
const ATLAS_ROWS := 5

const ATLAS_GROUND: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
	Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4)
]
const ATLAS_ROUTE_H: Array[Vector2i] = [Vector2i(4, 0), Vector2i(4, 3), Vector2i(0, 4)]
const ATLAS_ROUTE_V: Array[Vector2i] = [Vector2i(5, 0), Vector2i(5, 3), Vector2i(1, 4)]
const ATLAS_BLOCKED_ROCK: Array[Vector2i] = [Vector2i(6, 0), Vector2i(6, 3), Vector2i(2, 4), Vector2i(3, 4)]
const ATLAS_BLOCKED_MIST: Array[Vector2i] = [Vector2i(7, 0), Vector2i(7, 3), Vector2i(4, 4)]
const ATLAS_SLOT_GROUND := Vector2i(0, 1)
const ATLAS_SLOT_HIGHGROUND := Vector2i(1, 1)

func _ready() -> void:
	rebuild()

func rebuild() -> void:
	_ensure_tileset()
	clear()
	_paint_board()

func _ensure_tileset() -> void:
	if tile_set != null:
		return
	if not ResourceLoader.exists(TILESET_TEXTURE):
		push_warning("TileBoardPainter: terrain tiles texture missing at %s" % TILESET_TEXTURE)
		return
	var set := TileSet.new()
	set.tile_size = Vector2i(int(BattlefieldLayout.TILE_SIZE.x), int(BattlefieldLayout.TILE_SIZE.y))
	var source := TileSetAtlasSource.new()
	source.texture = load(TILESET_TEXTURE)
	source.texture_region_size = set.tile_size
	for row in range(ATLAS_ROWS):
		for column in range(ATLAS_COLUMNS):
			source.create_tile(Vector2i(column, row))
	set.add_source(source, 0)
	tile_set = set
	position = BattlefieldLayout.GRID_ORIGIN

func _paint_board() -> void:
	if tile_set == null:
		return
	var direction_map: Dictionary = BattlefieldLayout.route_direction_map()
	var blocked: Dictionary = BattlefieldLayout.blocked_tile_key_set()
	var slot_by_tile := {}
	for slot: Dictionary in BattlefieldLayout.build_slots():
		slot_by_tile[BattlefieldLayout.tile_key(slot["tile"])] = slot

	for row in range(BattlefieldLayout.GRID_ROWS):
		for column in range(BattlefieldLayout.GRID_COLUMNS):
			var tile := Vector2i(column, row)
			var key := BattlefieldLayout.tile_key(tile)
			var atlas := _atlas_for_tile(tile, key, direction_map, blocked, slot_by_tile)
			set_cell(tile, 0, atlas)

func _variant(variants: Array[Vector2i], key: String) -> Vector2i:
	return variants[abs(hash(key)) % variants.size()]

func _atlas_for_tile(tile: Vector2i, key: String, direction_map: Dictionary, blocked: Dictionary, slot_by_tile: Dictionary) -> Vector2i:
	if direction_map.has(key):
		var direction: Vector2i = direction_map[key]
		return _variant(ATLAS_ROUTE_H if direction.y == 0 else ATLAS_ROUTE_V, key)
	if blocked.has(key):
		return _variant(ATLAS_BLOCKED_ROCK if tile.x < 7 else ATLAS_BLOCKED_MIST, key)
	if slot_by_tile.has(key):
		var slot: Dictionary = slot_by_tile[key]
		return ATLAS_SLOT_HIGHGROUND if String(slot["surface"]) == "highground" else ATLAS_SLOT_GROUND
	return _variant(ATLAS_GROUND, key)
