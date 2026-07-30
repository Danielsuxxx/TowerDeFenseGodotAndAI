# TileMapLayer 与 AStarGrid2D API 证据

## 用途

确认建造格坐标转换、tile 写入和动态堵路网格寻路的 API 原子及调用顺序。

## 可确认事实

- `TileMapLayer.local_to_map(local_position: Vector2) -> Vector2i` 将本地位置转为 cell；全球位置应先经 `Node2D.to_local()`。
- `TileMapLayer.map_to_local(map_position: Vector2i) -> Vector2` 返回该 cell 中心的本地位置，不考虑 `TileData.texture_origin`。
- `TileMapLayer.set_cell(coords, source_id := -1, atlas_coords := Vector2i(-1, -1), alternative_tile := 0)`；任意无效标识会擦除 cell。
- cell/属性修改的内部更新默认批处理；`update_internals()` 可强制更新但成本高。
- `AStarGrid2D.region`、`cell_size`、`offset`、`cell_shape` 等配置改变后，`is_dirty()` 为真；先设置参数再 `update()`。
- `AStarGrid2D.update()` 重新初始化网格并清除 solidity 和 weight scale 数据。`set_point_solid(id, solid := true)`、`set_point_weight_scale()` 之后不需要 update。
- `get_id_path(from_id, to_id, allow_partial_path := false) -> PackedVector2Array` 和 `get_point_path()` 用于寻路；后者不是线程安全 API。`jumping_enabled` 当前忽略权重缩放。

## 塔防实施规则

- 输入到建造格先转本地再 `local_to_map()`；用 Gameplay IR 的 BuildSlot/禁建规则判断，而非 tile 贴图。
- 动态堵路顺序：配置 `region/cell_size` → `update()` → 写入 solidity/weight → 寻路；重新配置后必须重写所有障碍数据。
- 仅在用户确认存在动态堵路需求时选择 `astar_grid`；路径重算、禁堵规则和性能预算需写入 IR 与测试。

## 不可假定

- 不可在 `update()` 后仍依赖旧障碍/权重。
- 不可从 `map_to_local()` 取得贴图视觉锚点，或依赖立即 TileMap 内部刷新。
- 不可在并发线程上无保护地使用 `get_point_path()`。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照，锁定目标版本后复核。
- 本地来源：`classes/class_tilemaplayer.rst`、`classes/class_astargrid2d.rst`。