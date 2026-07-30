# Godot 4.x 2D 适配契约

## 推荐场景边界

```text
Main (Node2D)
├── Map (Node2D)
│   ├── Path2D
│   └── BuildSlots (Node2D)
├── Runtime (Node2D)
│   ├── Enemies (Node2D)
│   ├── Towers (Node2D)
│   └── Projectiles (Node2D)
└── HUD (CanvasLayer)
```

- 关卡摆放与可编辑内容放在 `.tscn`；运行期生成实体只进入 `Runtime` 子节点。
- 敌人可采用 `PathFollow2D` 跟随 `Path2D`，或由统一移动系统使用路径数据；在同一项目内保持一种方法。
- 塔和敌人的静态参数使用自定义 `Resource`（如 `TowerDefinition`）；场景节点只保存运行时状态。
- `GameSession` 可作为 Autoload，负责跨节点会话状态；不要把单局对象实例塞入 Autoload。

## 脚本职责

| 脚本 | 允许做 | 禁止做 |
|---|---|---|
| `game_session.gd` | 金币、生命、波次状态；局面信号 | 直接控制塔动画或节点树细节 |
| `wave_director.gd` | 波次队列与生成节奏 | 修改 HUD 文本、扣塔的冷却 |
| `tower.gd` | 目标选择、攻击冷却、发射攻击 | 直接改全局金币 |
| `enemy.gd` | 移动、承伤、死亡/抵达通知 | 自行推进波次 |
| `hud.gd` | 订阅信号并显示状态 | 作为唯一业务状态来源 |

## 节点与信号规则

- 首选场景组合、明确导出的 `NodePath`/节点引用和信号；避免依赖脆弱的绝对节点路径。
- 跨对象通信尽量走领域信号，如 `enemy_killed(reward)`、`core_reached(damage)`。
- 动态实例化前加载明确的 `PackedScene`；创建后加入指定运行时容器，再初始化数据。
- 节点释放采用 Godot 生命周期的安全方式，并确保任何重复事件不会再次结算。

## 坐标与层级

- `world` 坐标负责塔、敌人和投射物；`screen` 坐标只给 UI。
- BuildSlot 负责把鼠标输入转换为合法格位，塔不能自行猜格子。
- 2D 渲染层、碰撞层和输入优先级应写入 Scene IR；缺省值也要明确说明。

## 每次实现前的 API 检查项

- Godot 版本与项目版本是否一致；
- 节点类、信号名称、属性、`@export` 使用方式是否已确认；
- 实例化/释放/组/碰撞 API 是否来源于官方文档或现有运行示例；
- 若未确认，保留 `NEEDS_API_CHECK`，不要编造函数签名。
