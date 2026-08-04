extends RefCounted
class_name BattlefieldLayout

const VIEW_SIZE := Vector2(1280, 720)
const GRID_ORIGIN := Vector2(144, 132)
const TILE_SIZE := Vector2(96, 96)
const GRID_COLUMNS := 8
const GRID_ROWS := 5
const SLOT_SIZE := Vector2(78, 78)
const CARD_SIZE := Vector2(190, 96)
const ANCHOR_POSITION := Vector2(1032, 372)
const SPAWN_INTERVAL := 0.8
const WAVE_START_DELAY := 0.9

const SLOT_CENTERS := [
	Vector2(192, 276),
	Vector2(288, 276),
	Vector2(384, 276),
	Vector2(480, 276),
	Vector2(192, 468),
	Vector2(288, 468),
	Vector2(384, 468),
	Vector2(480, 468),
	Vector2(672, 180),
	Vector2(768, 180),
	Vector2(672, 564),
	Vector2(768, 564),
	Vector2(672, 372),
	Vector2(864, 276),
	Vector2(864, 468)
]

const SLOT_LAYOUT := [
	{"id": "SLOT-01", "center": SLOT_CENTERS[0], "zone": "INTERCEPT", "surface": "ground", "facing": "right", "tile": Vector2i(0, 1)},
	{"id": "SLOT-02", "center": SLOT_CENTERS[1], "zone": "INTERCEPT", "surface": "ground", "facing": "right", "tile": Vector2i(1, 1)},
	{"id": "SLOT-03", "center": SLOT_CENTERS[2], "zone": "INTERCEPT", "surface": "ground", "facing": "right", "tile": Vector2i(2, 1)},
	{"id": "SLOT-04", "center": SLOT_CENTERS[3], "zone": "FLANK", "surface": "ground", "facing": "right", "tile": Vector2i(3, 1)},
	{"id": "SLOT-05", "center": SLOT_CENTERS[4], "zone": "INTERCEPT", "surface": "ground", "facing": "right", "tile": Vector2i(0, 3)},
	{"id": "SLOT-06", "center": SLOT_CENTERS[5], "zone": "INTERCEPT", "surface": "ground", "facing": "right", "tile": Vector2i(1, 3)},
	{"id": "SLOT-07", "center": SLOT_CENTERS[6], "zone": "INTERCEPT", "surface": "ground", "facing": "right", "tile": Vector2i(2, 3)},
	{"id": "SLOT-08", "center": SLOT_CENTERS[7], "zone": "FLANK", "surface": "ground", "facing": "right", "tile": Vector2i(3, 3)},
	{"id": "SLOT-10", "center": SLOT_CENTERS[8], "zone": "REAR", "surface": "highground", "facing": "right", "tile": Vector2i(5, 0)},
	{"id": "SLOT-11", "center": SLOT_CENTERS[9], "zone": "WEAVE", "surface": "highground", "facing": "left", "tile": Vector2i(6, 0)},
	{"id": "SLOT-13", "center": SLOT_CENTERS[10], "zone": "REAR", "surface": "highground", "facing": "right", "tile": Vector2i(5, 4)},
	{"id": "SLOT-14", "center": SLOT_CENTERS[11], "zone": "WEAVE", "surface": "highground", "facing": "left", "tile": Vector2i(6, 4)},
	{"id": "SLOT-15", "center": SLOT_CENTERS[12], "zone": "WEAVE", "surface": "highground", "facing": "left", "tile": Vector2i(5, 2)},
	{"id": "SLOT-17", "center": SLOT_CENTERS[13], "zone": "ANCHOR", "surface": "ground", "facing": "left", "tile": Vector2i(7, 1)},
	{"id": "SLOT-18", "center": SLOT_CENTERS[14], "zone": "ANCHOR", "surface": "ground", "facing": "left", "tile": Vector2i(7, 3)}
]

const BLOCKED_TILES := [
	Vector2i(0, 2),
	Vector2i(1, 2),
	Vector2i(2, 2),
	Vector2i(3, 2),
	Vector2i(4, 2),
	Vector2i(7, 0),
	Vector2i(7, 4)
]

const SLOT_LINKS := {
	"SLOT-01": ["SLOT-02"],
	"SLOT-02": ["SLOT-01", "SLOT-03"],
	"SLOT-03": ["SLOT-02", "SLOT-04"],
	"SLOT-04": ["SLOT-03", "SLOT-10"],
	"SLOT-05": ["SLOT-06"],
	"SLOT-06": ["SLOT-05", "SLOT-07"],
	"SLOT-07": ["SLOT-06", "SLOT-08"],
	"SLOT-08": ["SLOT-07", "SLOT-13"],
	"SLOT-10": ["SLOT-04", "SLOT-11", "SLOT-15"],
	"SLOT-11": ["SLOT-10", "SLOT-17"],
	"SLOT-13": ["SLOT-08", "SLOT-14", "SLOT-15"],
	"SLOT-14": ["SLOT-13", "SLOT-18"],
	"SLOT-15": ["SLOT-10", "SLOT-13"],
	"SLOT-17": ["SLOT-11"],
	"SLOT-18": ["SLOT-14"]
}

const SLOT_ZONE_LABELS := {
	"INTERCEPT": "FRONT",
	"FLANK": "FLANK",
	"WEAVE": "WEAVE",
	"REAR": "REAR",
	"ANCHOR": "ANCHOR"
}

const SLOT_SURFACE_LABELS := {
	"ground": "GROUND",
	"highground": "HIGH"
}

const ROUTE_PRESSURE := {
	0: {"label": "North pressure", "kind": "north_pressure", "hint": "Upper breach turns inward before the anchor lane.", "tint": Color(0.53, 0.78, 0.84, 0.34)},
	1: {"label": "South pressure", "kind": "south_pressure", "hint": "Lower breach mirrors the upper lane and merges late.", "tint": Color(0.72, 0.52, 0.84, 0.34)}
}

const ENEMY_ROUTE_BIAS := {
	"fog_zombie": [0, 1, 0, 1],
	"mirror_wraith": [0, 1],
	"iron_abomination": [0, 1],
	"corruption_preacher": [1, 0],
	"ritual_berserker": [0, 1]
}

const ROUTE_TILES := [
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1), Vector2i(6, 2), Vector2i(7, 2)],
	[Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(6, 2), Vector2i(7, 2)]
]

const INGRESS_POINTS := {
	"NORTH_BREACH": Vector2(96, 180),
	"SOUTH_BREACH": Vector2(96, 564)
}

const APPROACH_NODES := {
	"NORTH_OUTER": Vector2(192, 180),
	"NORTH_INNER": Vector2(528, 276),
	"SOUTH_INNER": Vector2(528, 468),
	"SOUTH_OUTER": Vector2(192, 564),
	"CENTER_WEAVE": Vector2(816, 372),
	"ANCHOR_GATE_NORTH": Vector2(912, 300),
	"ANCHOR_GATE_SOUTH": Vector2(912, 444)
}

const RITUAL_NODES := [
	{
		"id": "RITUAL-NORTH-SEAL",
		"position": Vector2(528, 276),
		"radius": 38.0,
		"label": "North Seal"
	},
	{
		"id": "RITUAL-SOUTH-SEAL",
		"position": Vector2(528, 468),
		"radius": 38.0,
		"label": "South Seal"
	},
	{
		"id": "RITUAL-ANCHOR-WEAVE",
		"position": Vector2(816, 372),
		"radius": 48.0,
		"label": "Anchor Weave"
	}
]

const APPROACH_PATHS := [
	{
		"id": "PATH-NORTH-BREACH",
		"ingress_id": "NORTH_BREACH",
		"ritual_node_ids": ["RITUAL-NORTH-SEAL", "RITUAL-ANCHOR-WEAVE"],
		"points": [
			Vector2(96, 180),
			Vector2(192, 180),
			Vector2(288, 180),
			Vector2(384, 180),
			Vector2(480, 180),
			Vector2(576, 180),
			Vector2(576, 276),
			Vector2(672, 276),
			Vector2(768, 276),
			Vector2(768, 372),
			Vector2(864, 372),
			ANCHOR_POSITION
		]
	},
	{
		"id": "PATH-SOUTH-BREACH",
		"ingress_id": "SOUTH_BREACH",
		"ritual_node_ids": ["RITUAL-SOUTH-SEAL", "RITUAL-ANCHOR-WEAVE"],
		"points": [
			Vector2(96, 564),
			Vector2(192, 564),
			Vector2(288, 564),
			Vector2(384, 564),
			Vector2(480, 564),
			Vector2(576, 564),
			Vector2(576, 468),
			Vector2(672, 468),
			Vector2(768, 468),
			Vector2(768, 372),
			Vector2(864, 372),
			ANCHOR_POSITION
		]
	}
]

const ENEMY_ROUTES := [
	[
		Vector2(96, 180),
		Vector2(192, 180),
		Vector2(288, 180),
		Vector2(384, 180),
		Vector2(480, 180),
		Vector2(576, 180),
		Vector2(576, 276),
		Vector2(672, 276),
		Vector2(768, 276),
		Vector2(768, 372),
		Vector2(864, 372),
		ANCHOR_POSITION
	],
	[
		Vector2(96, 564),
		Vector2(192, 564),
		Vector2(288, 564),
		Vector2(384, 564),
		Vector2(480, 564),
		Vector2(576, 564),
		Vector2(576, 468),
		Vector2(672, 468),
		Vector2(768, 468),
		Vector2(768, 372),
		Vector2(864, 372),
		ANCHOR_POSITION
	]
]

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
	var slot := slot_data(slot_id)
	return String(slot.get("zone", ""))

static func slot_zone_label(slot_id: String) -> String:
	var zone := slot_zone(slot_id)
	return String(SLOT_ZONE_LABELS.get(zone, zone))

static func slot_surface(slot_id: String) -> String:
	var slot := slot_data(slot_id)
	return String(slot.get("surface", ""))

static func slot_surface_label(slot_id: String) -> String:
	var surface := slot_surface(slot_id)
	return String(SLOT_SURFACE_LABELS.get(surface, surface))

static func slot_facing(slot_id: String) -> String:
	var slot := slot_data(slot_id)
	return String(slot.get("facing", "right"))

static func are_linked_slots(a: String, b: String) -> bool:
	return Array(SLOT_LINKS.get(a, [])).has(b)

static func route_pressure_label(route_index: int) -> String:
	return String(Dictionary(ROUTE_PRESSURE.get(route_index, {})).get("label", "Unknown pressure"))

static func route_pressure_kind(route_index: int) -> String:
	return String(Dictionary(ROUTE_PRESSURE.get(route_index, {})).get("kind", ""))

static func route_pressure_hint(route_index: int) -> String:
	return String(Dictionary(ROUTE_PRESSURE.get(route_index, {})).get("hint", "Pressure route active."))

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
