# Area2D 与 CollisionShape2D API 证据

## 用途

确认塔射程、投射物命中、敌人终点等检测区域的信号、layer/mask 和形状生命周期。

## 可确认事实

- `Area2D` 使用 `CollisionShape2D` / `CollisionPolygon2D` 子节点定义检测范围。
- `body_entered(body: Node2D)`、`body_exited(body: Node2D)`、`area_entered(area: Area2D)`、`area_exited(area: Area2D)` 等信号要求 `monitoring = true`。
- 检测还受 `collision_layer` / `collision_mask` 限制；对方 layer 必须被当前 mask 包含。
- `get_overlapping_bodies()`、`get_overlapping_areas()`、`overlaps_body()`、`overlaps_area()` 在每个物理步更新；即时反应使用信号。
- `CollisionShape2D.shape: Shape2D` 定义父 CollisionObject2D 的形状；`disabled` 改动要使用 `Object.set_deferred()`，禁用形状不参与物理世界。
- `CollisionShape2D.one_way_collision` 对 `Area2D` 子节点无效，只适合实体碰撞形状。

## 塔防实施规则

- 用 Scene IR 的 collision matrix 明确每个 Area 的 layer/mask、监测状态、事件 emitter 与 consumer。
- 信号回调提交“候选命中/抵达”给领域层；Enemy 终态守卫与 GameSession 确保死亡/抵达结算互斥且一次性。
- 重开或销毁时，用 deferred 禁用形状或清理节点，并用边界测试检查无幽灵碰撞与无重复事件。

## 不可假定

- 不可即时轮询重叠列表获得移动后的碰撞结果。
- 不可假定 monitoring、layer/mask 默认值已正确。
- 不可把 Area2D 的 one-way collision 用作终点或射程检测逻辑。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照，精确签名须随目标版本复核。
- 本地来源：`classes/class_area2d.rst`、`classes/class_collisionshape2d.rst`。