# Godot API 原子索引：2D 塔防

> 每条规则都指向官方类参考本地文件；使用时要再次查看目标版本的签名和默认值。

| API | 证据路径 | 可确认的事实 | 允许用途 | 风险 |
|---|---|---|---|---|
| `TileMapLayer` | `classes/class_tilemaplayer.rst` | `TileMap` 已弃用；单节点为单层；更新帧末批处理；有 `local_to_map` / `map_to_local`。 | 世界点击转格坐标、地图层分离。 | 序列化格坐标为 16-bit；若需立即更新才用 `update_internals()`。 |
| `AStarGrid2D` | `classes/class_astargrid2d.rst` | 设 `region`、可设 `cell_size` 后调用 `update()`；阻塞格用 `set_point_solid()`；可取 ID/世界点路径。 | 网格路径与动态建塔阻塞。 | 修改 region/cell size 后必须重建；把路径策略固定写进 Scene IR。 |
| `NavigationAgent2D` | `classes/class_navigationagent2d.rst` | **Experimental**；设目标后每 physics frame 调一次 `get_next_path_position()`，父节点移动由脚本负责。 | 复杂/动态导航与避障。 | `_ready()` 过早查路径会空；避免在 agent signal 回调里再触发路径计算。 |
| `Area2D` + `CollisionShape2D` | `classes/class_area2d.rst`、`classes/class_collisionshape2d.rst` | 区域检测依赖形状和 collision layer/mask。 | 射程、命中、终点。 | 如果没写 layer/mask，默认行为不可当成设计证据。 |
| `PackedScene` | `classes/class_packedscene.rst` | 场景是可实例化资源。 | Enemy/Tower/Projectile 的显式资源引用与实例化。 | 实例入树后再初始化依赖节点；资源路径写入 Scene IR。 |
| `ResourceLoader` | `classes/class_resourceloader.rst` | 只加载 Godot 已导入资源；普通文本/非资源应用 FileAccess。 | 运行时载入定义资源/场景。 | 禁止用它读任意配置文本。 |
| `Timer` | `classes/class_timer.rst` | `timeout` 信号用于时间事件；受 `time_scale` 与帧/物理频率影响。 | 波次生成、攻击冷却、临时 buff。 | 必须明确 process callback 和 pause/time scale 期望。 |
| `Tween` | `classes/class_tween.rst` | 必须从 `Node.create_tween()` 或 `SceneTree.create_tween()` 创建；`Tween.new()` 无效。 | 金币/生命 UI 补间、命中 flash、飘字。 | 同一属性避免多 Tween 并发；中断时保存引用并 kill。 |
| `Control` | `classes/class_control.rst` | GUI 输入可 `accept_event()`，`mouse_filter` 控制鼠标事件传递。 | HUD、建造菜单、暂停面板。 | UI 覆盖层不能误吞地图点击。 |
| `Node` | `classes/class_node.rst` | 节点生命周期、`_ready`、process、`queue_free` 均以类参考为准。 | 生命周期、运行时容器清理。 | 不假定 `_ready` 顺序细节；关键依赖显式 await/deferred 或注入。 |

## 路径选择决策

- 固定、不可阻塞的敌人路线：`Path2D/PathFollow2D` 或预定义路径点，优先简单方案。
- 格子建塔会改变通路：`AStarGrid2D`，建造/拆除后更新阻塞状态与路径。
- 大量可变障碍、避障、导航网格：`NavigationRegion2D + NavigationAgent2D`，并把 Experimental 风险写进设计确认。
