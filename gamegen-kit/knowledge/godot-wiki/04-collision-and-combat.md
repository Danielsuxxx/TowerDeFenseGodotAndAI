# 碰撞与战斗检测

## 用途

用于塔射程、投射物命中、敌人终点、基地受击等检测区域的实现规划，并使 layer/mask 与领域结算显式可审计。

## 可确认事实

- `Area2D` 由一个或多个 `CollisionShape2D` / `CollisionPolygon2D` 子节点定义，可检测进入/离开的 `CollisionObject2D`，还可局部覆盖物理或音频属性。
- `area_entered`、`area_exited`、`body_entered`、`body_exited` 及 shape 级信号要求 `monitoring=true`。
- 是否检测到对象也受 collision layer/mask 影响：对方 layer 必须在 Area mask 中。
- 重叠列表在每个物理步更新；物体移动后立即轮询 `get_overlapping_*()` 不保证得到新结果，立即响应用信号。
- `CollisionShape2D` 向父 `CollisionObject2D` 提供 `Shape2D`；作为 Area 子节点是检测形状，作为 PhysicsBody2D 子节点是实体碰撞形状。
- 修改 `CollisionShape2D.disabled` 必须通过 `set_deferred()` 延后。Area 子节点上的 `one_way_collision` 无效。

## 塔防实施规则

- 每个射程、命中、终点范围都在 `scene-ir.json.collision_matrix` 写 layer、mask 与 monitoring 预期，并由 Test IR 覆盖。
- 区域信号只发出领域意图；`GameSession` 结算金币、生命、波次。敌人死亡与抵达核心采用一次性终态，避免双重发奖/扣血。
- 失效目标要解除追踪或忽略，不能继续发射、计数或结算。停用碰撞形状时用延迟设置并验证不会产生额外事件。

## 不可假定

- 不可假定 layer/mask 默认配置可相互检测。
- 不可在同一物理步移动后把重叠轮询结果当即时事实。
- 不可将形状、终点和射程从生图场景推断；它们只来自 Gameplay/Scene IR。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照，实施前与锁定引擎小版本复核。
- 本地来源：`classes/class_area2d.rst`、`classes/class_collisionshape2d.rst`。
- 精确 API 使用再查：`knowledge/godot-api/area2d-collisionshape2d.md`。