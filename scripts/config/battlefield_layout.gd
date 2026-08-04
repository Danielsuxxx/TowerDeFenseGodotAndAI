extends RefCounted
class_name BattlefieldLayout

## 共享几何常量对所有地图全局有效；地图专有数据（格位/路径/锚点等）
## 由 MapCatalog 的地图包提供，经 static var 读取器暴露，外部访问形态不变。
## 选图：环境变量 CODEX_MAP_ID，默认 MapCatalog.DEFAULT_MAP。

const VIEW_SIZE := Vector2(1280, 720)
const GRID_ORIGIN := Vector2(144, 132)
const TILE_SIZE := Vector2(96, 96)
const GRID_COLUMNS := 8
const GRID_ROWS := 5
const SLOT_SIZE := Vector2(78, 78)
const CARD_SIZE := Vector2(190, 96)
const SPAWN_INTERVAL := 0.8
const WAVE_START_DELAY := 0.9

const SLOT_ZONE_LABELS := {
	"INTERCEPT": "前场",
	"FLANK": "侧翼",
	"WEAVE": "编织",
	"REAR": "后场",
	"ANCHOR": "锚点"
}

const SLOT_SURFACE_LABELS := {
	"ground": "地面",
	"highground": "高地"
}

const MapCatalog = preload("res://scripts/config/map_catalog.gd")

static var _pack: Dictionary = {}

static func _ensure_pack() -> void:
	if not _pack.is_empty():
		return
	var map_id := OS.get_environment("CODEX_MAP_ID").strip_edges()
	if map_id.is_empty():
		map_id = MapCatalog.DEFAULT_MAP
	set_active_map(map_id)

static func set_active_map(map_id: String) -> void:
	_pack = MapCatalog.pack_data(map_id)

static func active_map_id() -> String:
	_ensure_pack()
	return String(_pack.get("map_id", ""))

static var ANCHOR_POSITION: Vector2:
	get:
		_ensure_pack()
		return _pack["anchor_position"]

static var SLOT_LAYOUT: Array:
	get:
		_ensure_pack()
		return _pack["slot_layout"]

static var BLOCKED_TILES: Array:
	get:
		_ensure_pack()
		return _pack["blocked_tiles"]

static var SLOT_LINKS: Dictionary:
	get:
		_ensure_pack()
		return _pack["slot_links"]

static var ROUTE_PRESSURE: Dictionary:
	get:
		_ensure_pack()
		return _pack["route_pressure"]

static var ENEMY_ROUTE_BIAS: Dictionary:
	get:
		_ensure_pack()
		return _pack["enemy_route_bias"]

static var ROUTE_TILES: Array:
	get:
		_ensure_pack()
		return _pack["route_tiles"]

static var INGRESS_POINTS: Dictionary:
	get:
		_ensure_pack()
		return _pack["ingress_points"]

static var APPROACH_NODES: Dictionary:
	get:
		_ensure_pack()
		return _pack["approach_nodes"]

static var RITUAL_NODES: Array:
	get:
		_ensure_pack()
		return _pack["ritual_nodes"]

static var APPROACH_PATHS: Array:
	get:
		_ensure_pack()
		return _pack["approach_paths"]

static var ENEMY_ROUTES: Array:
	get:
		_ensure_pack()
		return _pack["enemy_routes"]

static func ritual_node_by_id(node_id: String) -> Dictionary:
	for node_variant in RITUAL_NODES:
		var node: Dictionary = node_variant
		if String(node["id"]) == node_id:
			return node
	return {}

static func build_slots() -> Array[Dictionary]:
	var built: Array[Dictionary] = []
	for slot_variant in SLOT_LAYOUT:
		var slot: Dictionary = slot_variant
		built.append({
			"id": String(slot["id"]),
			"center": Vector2(slot["center"]),
			"zone": String(slot["zone"]),
			"surface": String(slot["surface"]),
			"facing": String(slot["facing"]),
			"tile": slot["tile"]
		})
	return built

static func tile_center(tile: Vector2i) -> Vector2:
	return GRID_ORIGIN + Vector2(tile) * TILE_SIZE + TILE_SIZE * 0.5

static func tile_rect(tile: Vector2i) -> Rect2:
	return Rect2(GRID_ORIGIN + Vector2(tile) * TILE_SIZE, TILE_SIZE)

static func board_rect() -> Rect2:
	return Rect2(GRID_ORIGIN, Vector2(GRID_COLUMNS, GRID_ROWS) * TILE_SIZE)

static func tile_key(tile: Vector2i) -> String:
	return "%d:%d" % [tile.x, tile.y]

static func route_tile_key_set() -> Dictionary:
	var result := {}
	for route_tiles in ROUTE_TILES:
		for tile_variant in route_tiles:
			result[tile_key(tile_variant)] = true
	return result

static func blocked_tile_key_set() -> Dictionary:
	var result := {}
	for tile_variant in BLOCKED_TILES:
		result[tile_key(tile_variant)] = true
	return result

static func route_direction_map() -> Dictionary:
	var result := {}
	for route_tiles in ROUTE_TILES:
		for index in range(route_tiles.size()):
			var tile: Vector2i = route_tiles[index]
			var key := tile_key(tile)
			if result.has(key):
				continue
			result[key] = route_tiles[index + 1] - tile if index < route_tiles.size() - 1 else Vector2i.RIGHT
	return result

static func slot_data(slot_id: String) -> Dictionary:
	for slot_variant in SLOT_LAYOUT:
		var slot: Dictionary = slot_variant
		if String(slot["id"]) == slot_id:
			return slot
	return {}

static func slot_zone(slot_id: String) -> String:
	return String(slot_data(slot_id).get("zone", ""))

static func slot_zone_label(slot_id: String) -> String:
	var zone := slot_zone(slot_id)
	return String(SLOT_ZONE_LABELS.get(zone, zone))

static func slot_surface(slot_id: String) -> String:
	return String(slot_data(slot_id).get("surface", ""))

static func slot_surface_label(slot_id: String) -> String:
	var surface := slot_surface(slot_id)
	return String(SLOT_SURFACE_LABELS.get(surface, surface))

static func slot_facing(slot_id: String) -> String:
	return String(slot_data(slot_id).get("facing", "right"))

static func are_linked_slots(a: String, b: String) -> bool:
	return Array(SLOT_LINKS.get(a, [])).has(b)

static func route_pressure_label(route_index: int) -> String:
	return String(Dictionary(ROUTE_PRESSURE.get(route_index, {})).get("label", "未知压力"))

static func route_pressure_kind(route_index: int) -> String:
	return String(Dictionary(ROUTE_PRESSURE.get(route_index, {})).get("kind", ""))

static func route_pressure_hint(route_index: int) -> String:
	return String(Dictionary(ROUTE_PRESSURE.get(route_index, {})).get("hint", "压力路线激活。"))

static func route_pressure_tint(route_index: int) -> Color:
	return Color(Dictionary(ROUTE_PRESSURE.get(route_index, {})).get("tint", Color.TRANSPARENT))

static func route_bias_for_enemy(enemy_id: String) -> Array:
	return Array(ENEMY_ROUTE_BIAS.get(enemy_id, []))

static func action_rect(action_id: String) -> Rect2:
	match action_id:
		"primary":
			return Rect2(28, 76, 174, 32)
		"promote":
			return Rect2(214, 76, 174, 32)
		"sell":
			return Rect2(400, 76, 132, 32)
		"suppress":
			return Rect2(544, 76, 144, 32)
		"restart":
			return Rect2(1128, 76, 112, 32)
	return Rect2()
