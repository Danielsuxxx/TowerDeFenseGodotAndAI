# Godot 官方教程索引：2D 塔防最小集

- 源仓库：`https://github.com/godotengine/godot-docs`
- 本地快照：`godot-docs` commit `b4bb59f`，提交时间 `2026-07-27T20:39:01-04:00`
- 版本风险：该分支是 `latest`，并非固定 4.x 小版本。生成项目前必须记录目标 Godot 版本，并对关键 API 再核验。

| 主题 | 官方本地路径 | 给 Codex 的结论 | 塔防用途 |
|---|---|---|---|
| 场景与节点 | `getting_started/step_by_step/nodes_and_scenes.rst` | 可复用游戏对象应建为独立场景并组合；生命周期/API 细节回到 `Node` 类参考。 | Main、Enemy、Tower、HUD、WaveDirector 分场景。 |
| 信号 | `getting_started/step_by_step/signals.rst` | 用信号解耦跨对象事件；具体 signal/连接语法由目标版本类参考确认。 | 死亡、抵达、金币变化、波次结束驱动 HUD。 |
| 输入 | `tutorials/inputs/inputevent.rst` | InputMap 管理动作；全屏玩法输入优先 `_unhandled_input()`，让 GUI 先截获事件。 | 格子建造、选塔、暂停、倍速快捷键。 |
| TileMap | `tutorials/2d/using_tilemaps.rst` | 用多个 `TileMapLayer` 分离地表/路径/障碍/前景；可复用 TileSet 保存外部资源。 | 地图绘制、建造格、碰撞/导航数据。 |
| Area2D | `tutorials/physics/using_area_2d.rst` | Area2D 配合 CollisionShape2D，用层/掩码控制检测。 | 射程、子弹命中、基地终点、可建区域。 |
| NavigationAgent | `tutorials/navigation/navigation_using_navigationagents.rst` | Agent 只给路径，不移动父节点；每个 physics tick 最多推进一次。 | 动态阻塞/可变路径塔防；固定路径优先 Path2D 或路径点。 |
| 命令行 | `tutorials/editor/command_line_tutorial.rst` | 运行前先用 `--help` 验证本机二进制可用参数；未知参数不会警告。 | headless 冒烟、日志、CI。 |

## 教程层使用边界

- 教程用于解释“何时用”，不能单独作为固定 API 签名来源。
- `TileMapLayer` 的导航有质量/性能限制；官方建议复杂导航烘焙为 `NavigationRegion2D`，且 2D navigation mesh 不可叠层。
- 对首个固定路线切片，不为了“高级”强上导航系统：优先 `Path2D/PathFollow2D` 或显式路径点；需求有阻塞、动态改路时再选择 `AStarGrid2D` / `NavigationAgent2D`。
