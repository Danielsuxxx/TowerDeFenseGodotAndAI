class_name MapPackFogHarbor
extends RefCounted

## 雾港外环（fog_harbor）：15 格部署位、南北双路在 (6,2)(7,2) 汇合、锚点右中。
## 这是地图专有几何的权威数据源；BattlefieldLayout 只读取，不再定义。

const MAP_ID := "fog_harbor"
const MAP_NAME := "雾港外环"
const MAP_DESC := "双路汇流的守夜第一课。拦截前场，投资汇流咽喉。"

const VIEW_SIZE := Vector2(1280, 720)
const ANCHOR_POSITION := Vector2(1032, 372)

const SLOT_CENTERS := [
	Vector2(192, 276), Vector2(288, 276), Vector2(384, 276), Vector2(480, 276),
	Vector2(192, 468), Vector2(288, 468), Vector2(384, 468), Vector2(480, 468),
	Vector2(672, 180), Vector2(768, 180),
	Vector2(672, 564), Vector2(768, 564),
	Vector2(672, 372),
	Vector2(864, 276), Vector2(864, 468)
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
	Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2),
	Vector2i(7, 0), Vector2i(7, 4)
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

const ROUTE_PRESSURE := {
	0: {"label": "北路压力", "kind": "north_pressure", "hint": "上路破口在锚点巷道前向内折入。", "tint": Color(0.53, 0.78, 0.84, 0.34)},
	1: {"label": "南路压力", "kind": "south_pressure", "hint": "下路破口与上路镜像，较晚才合流。", "tint": Color(0.72, 0.52, 0.84, 0.34)}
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
	{"id": "RITUAL-NORTH-SEAL", "position": Vector2(528, 276), "radius": 38.0, "label": "North Seal"},
	{"id": "RITUAL-SOUTH-SEAL", "position": Vector2(528, 468), "radius": 38.0, "label": "South Seal"},
	{"id": "RITUAL-ANCHOR-WEAVE", "position": Vector2(816, 372), "radius": 48.0, "label": "Anchor Weave"}
]

const APPROACH_PATHS := [
	{
		"id": "PATH-NORTH-BREACH",
		"ingress_id": "NORTH_BREACH",
		"ritual_node_ids": ["RITUAL-NORTH-SEAL", "RITUAL-ANCHOR-WEAVE"],
		"points": [
			Vector2(96, 180), Vector2(192, 180), Vector2(288, 180), Vector2(384, 180),
			Vector2(480, 180), Vector2(576, 180), Vector2(576, 276), Vector2(672, 276),
			Vector2(768, 276), Vector2(768, 372), Vector2(864, 372), ANCHOR_POSITION
		]
	},
	{
		"id": "PATH-SOUTH-BREACH",
		"ingress_id": "SOUTH_BREACH",
		"ritual_node_ids": ["RITUAL-SOUTH-SEAL", "RITUAL-ANCHOR-WEAVE"],
		"points": [
			Vector2(96, 564), Vector2(192, 564), Vector2(288, 564), Vector2(384, 564),
			Vector2(480, 564), Vector2(576, 564), Vector2(576, 468), Vector2(672, 468),
			Vector2(768, 468), Vector2(768, 372), Vector2(864, 372), ANCHOR_POSITION
		]
	}
]

const ENEMY_ROUTES := [
	[
		Vector2(96, 180), Vector2(192, 180), Vector2(288, 180), Vector2(384, 180),
		Vector2(480, 180), Vector2(576, 180), Vector2(576, 276), Vector2(672, 276),
		Vector2(768, 276), Vector2(768, 372), Vector2(864, 372), ANCHOR_POSITION
	],
	[
		Vector2(96, 564), Vector2(192, 564), Vector2(288, 564), Vector2(384, 564),
		Vector2(480, 564), Vector2(576, 564), Vector2(576, 468), Vector2(672, 468),
		Vector2(768, 468), Vector2(768, 372), Vector2(864, 372), ANCHOR_POSITION
	]
]

static func data() -> Dictionary:
	return {
		"map_id": MAP_ID,
		"map_name": MAP_NAME,
		"map_desc": MAP_DESC,
		"anchor_position": ANCHOR_POSITION,
		"slot_layout": SLOT_LAYOUT,
		"blocked_tiles": BLOCKED_TILES,
		"slot_links": SLOT_LINKS,
		"route_pressure": ROUTE_PRESSURE,
		"enemy_route_bias": ENEMY_ROUTE_BIAS,
		"route_tiles": ROUTE_TILES,
		"ingress_points": INGRESS_POINTS,
		"approach_nodes": APPROACH_NODES,
		"ritual_nodes": RITUAL_NODES,
		"approach_paths": APPROACH_PATHS,
		"enemy_routes": ENEMY_ROUTES
	}
