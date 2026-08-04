class_name MapCatalog
extends RefCounted

## 地图目录：map_id -> 地图包。BattlefieldLayout 从这里取激活地图的数据。

const FogHarbor = preload("res://scripts/config/maps/fog_harbor.gd")
const InnerHarbor = preload("res://scripts/config/maps/inner_harbor.gd")

const DEFAULT_MAP := "fog_harbor"

const PACKS := {
	"fog_harbor": FogHarbor,
	"inner_harbor": InnerHarbor
}

static func map_ids() -> Array:
	return PACKS.keys()

static func pack_data(map_id: String) -> Dictionary:
	if not PACKS.has(map_id):
		push_error("MapCatalog: unknown map id %s, falling back to %s" % [map_id, DEFAULT_MAP])
		map_id = DEFAULT_MAP
	return PACKS[map_id].data()
