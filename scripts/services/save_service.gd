class_name SaveService
extends RefCounted

## 轻量存档：引导完成标记 + 各关卡星级。user:// 下 JSON，读写失败静默降级。

const SAVE_PATH := "user://campaign_save.json"

static func load_all() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	return {}

static func save_all(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

static func seen_guide() -> bool:
	return bool(load_all().get("seen_guide", false))

static func mark_guide_seen() -> void:
	var data := load_all()
	data["seen_guide"] = true
	save_all(data)

static func map_stars(map_id: String) -> int:
	var maps: Dictionary = load_all().get("maps", {})
	return int(Dictionary(maps.get(map_id, {})).get("stars", 0))

static func record_map_clear(map_id: String, stars: int) -> void:
	var data := load_all()
	var maps: Dictionary = data.get("maps", {})
	var entry: Dictionary = maps.get(map_id, {})
	entry["stars"] = maxi(int(entry.get("stars", 0)), stars)
	entry["cleared"] = true
	maps[map_id] = entry
	data["maps"] = maps
	save_all(data)

static func is_map_unlocked(map_index: int, catalog: Array) -> bool:
	if map_index <= 0:
		return true
	var previous_id := String(Dictionary(catalog[map_index - 1]).get("id", ""))
	return map_stars(previous_id) > 0
