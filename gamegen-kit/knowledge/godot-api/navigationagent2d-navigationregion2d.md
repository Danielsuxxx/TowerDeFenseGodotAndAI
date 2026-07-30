# NavigationAgent2D 与 NavigationRegion2D API 证据

## 用途

确认动态避障或导航网格的 Experimental API；固定塔防路线通常不需要它。

## 可确认事实

- `NavigationAgent2D` 与 `NavigationRegion2D` 在资料快照中均标为 **Experimental**，未来可能改变或移除。
- `NavigationAgent2D.target_position: Vector2` 设置目标。之后每个物理帧调用 `get_next_path_position() -> Vector2` 更新内部路径状态；该方法返回下一导航点，但不会移动父节点。
- `is_navigation_finished() -> bool` 用来判断导航结束；结束后仍调用下一路径点可能造成站立抖动。
- 不要在 agent 信号（例如 waypoint reached）回调中调用会重新寻路的方法；可放到物理帧，或用 `call_deferred()`。
- 导航地图可能在 `_ready()` 未同步；可 deferred、等待地图变更或检查 `NavigationServer2D.map_get_iteration_id()` 再请求路径。
- `NavigationRegion2D.navigation_polygon` 定义区域网格。区域仅重叠不保证连接；其导航多边形边必须足够接近，连接容差由 NavigationServer 设置。
- Agent 的 RVO 避障独立于导航网格和物理碰撞；开启时每个物理帧更新 `velocity`，消费 `velocity_computed(safe_velocity)`；仍要设置 target_position。

## 塔防实施规则

- 仅有已确认动态避障或导航网格需求才选 `navigation_agent`；Scene IR 要写 `experimental_risk`、同步策略、移动所有者、结束条件和回退方案。
- 固定敌人路线选 `fixed_waypoints` 或 `path2d`，不以“更通用”为由擅用 Experimental Agent。
- 目标抵达只发领域事件；死亡/抵达核心结算由 GameSession 做互斥、幂等处理。

## 不可假定

- 不可假定 agent 自动移动节点、立即可获得路径或区域重叠即可连通。
- 不可在信号回调直接触发路径更新。
- 不可把 RVO 避障当成物理碰撞或玩法碰撞系统。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照中的 Experimental 状态须以锁定运行时复核。
- 本地来源：`classes/class_navigationagent2d.rst`、`classes/class_navigationregion2d.rst`、`tutorials/navigation/navigation_using_navigationagents.rst`。