# 路径、寻路与导航

## 用途

用于把确认后的敌人移动需求选择性投影为 `fixed_waypoints`、`path2d`、`astar_grid` 或 `navigation_agent`；选择必须写在 Scene IR。

## 可确认事实

- `Path2D` 持有给 `PathFollow2D` 使用的 `Curve2D`；`PathFollow2D` 必须是其子节点。改 `progress` 会移动后代，单位是像素距离；`progress_ratio` 为 0 到 1 的比例。
- `progress_ratio` 仅在父级已在场景树中且曲线长度非零时可正确读写；`loop=true` 时超长偏移会环绕。
- `AStarGrid2D` 配置 `region`、可选 `cell_size` 后须 `update()` 再寻路；网格参数改动会使它 dirty。`update()` 会清除所有 solidity 与 weight 数据。
- `set_point_solid()`、权重设置与区域填充之后不需再 `update()`；顺序应为先配置并 update，再写障碍和权重。
- `jumping_enabled` 会忽略 weight scaling；`get_point_path()` 非线程安全。
- `NavigationAgent2D` 与 `NavigationRegion2D` 在此资料快照标为 Experimental，未来可能改变或移除。
- Agent 设置目标后，必须每个物理帧调用 `get_next_path_position()` 更新内部路径；导航不自动移动父节点。信号回调内不要直接触发重新寻路，路径结束后停止调用以避免抖动。
- 导航图可能在 `_ready()` 尚未同步；使用 deferred、地图回调或 `map_get_iteration_id()` 防止过早查询。仅重叠的导航区域不一定连通，边缘必须足够接近以形成连接。

## 塔防实施规则

- 固定路线默认优先 `fixed_waypoints` 或 `path2d`；除非用户确认动态导航需求，否则不要引入 Experimental `NavigationAgent2D`。
- 可堵路格子才考虑 `astar_grid`，并把格子 region、cell size、障碍更新时机和不可堵路策略写入 IR 与边界测试。
- `navigation_agent` 仅用于已确认的动态避障/导航网格；Scene IR 必须写 experimental_risk、同步策略、移动所有者和停止条件。
- 敌人抵达核心与死亡必须互斥且幂等；路径抵达只是事件触发条件，结算仍由 `GameSession` 处理。

## 不可假定

- 不可假定 Agent 会自动移动节点，或在 `_ready()` 就有可用路径。
- 不可在 `update()` 后保留 AStar solidity/weight 数据。
- 不可把视觉路线或场景图当成导航数据。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照存在版本风险，特别是 Experimental API。
- 本地来源：`classes/class_path2d.rst`、`class_pathfollow2d.rst`、`class_astargrid2d.rst`、`class_navigationagent2d.rst`、`class_navigationregion2d.rst`、`tutorials/navigation/navigation_using_navigationagents.rst`。
- 精确 API 使用再查：`knowledge/godot-api/tilemaplayer-astargrid.md`、`knowledge/godot-api/navigationagent2d-navigationregion2d.md`。