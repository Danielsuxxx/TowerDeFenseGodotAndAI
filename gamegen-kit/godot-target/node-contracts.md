# Godot 节点职责与连接契约

| 领域角色 | 推荐根节点 | 必需子节点/连接 | 允许职责 | 禁止职责 |
|---|---|---|---|---|
| Main | `Node2D` | Map、Runtime、HUD、系统节点 | 组装与场景入口 | 承担所有玩法逻辑 |
| Map | `Node2D` | TileMapLayer / Path2D / BuildSlots | 世界坐标、格位、路径数据 | 扣金币、结算敌人 |
| BuildSlot | `Area2D` 或显式格数据 | collision 配置或 grid 坐标 | 判定可建与占位 | 自行实例化任意塔 |
| Tower | `Node2D` | visual、Range Area2D（若需） | 选目标、攻击冷却、发射事件 | 直接改 GameSession 金币/生命 |
| Enemy | `Node2D` 或 `CharacterBody2D` | visual、hit area/shape、可选导航 | 移动、承伤、死亡/抵达信号 | 推进波次或重复结算 |
| Projectile | `Node2D` / `Area2D` | collision 配置 | 飞行、命中、释放 | 管理全局对象清理 |
| WaveDirector | `Node` | 引用 Enemy PackedScene、Runtime/Enemies | 波次队列、生成节奏、清场判定 | 渲染 HUD 文本 |
| GameSession | `Node` Autoload | 状态变更 signals | 金币/生命/波次唯一权威 | 存放单局 Enemy/Tower 实例 |
| HUD | `CanvasLayer` / `Control` | Label/Button/Panel | 订阅并显示状态、UI 交互 | 作为业务状态唯一来源 |

## 信号命名

建议领域信号：`build_requested`、`tower_built`、`enemy_spawned`、`enemy_damaged`、`enemy_killed`、`enemy_reached_core`、`wave_cleared`、`session_changed`、`game_over`。

每个信号的 emitter、consumer、effect 都必须写入 Scene IR。若使用 Godot 内置 signal，具体签名以 API 原子索引的官方类参考为准。
