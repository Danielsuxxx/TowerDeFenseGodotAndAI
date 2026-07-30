# Godot Target Adapter 契约

本文件是从 ModTools 的 `target.js` 抽象而来。生产核心不直接了解 Godot 的节点/API/命令；所有 Godot 专属信息只能经过本适配器与 `knowledge/godot-rules/`。

## contentKinds 与落盘位置

| kind | 输出目录 | 最小交付 |
|---|---|---|
| `project` | 根目录 | `project.godot`、输入动作、Autoload 声明 |
| `scene` | `scenes/` | `.tscn` + Scene IR 节点/事件映射 |
| `map` | `scenes/maps/`、`resources/maps/` | TileMapLayer/Path/BuildSlot 数据 |
| `wave` | `resources/waves/` | 波次表与生成约束 |
| `enemy` | `scenes/enemies/`、`resources/enemies/` | 场景、定义、移动/结算信号 |
| `tower` | `scenes/towers/`、`resources/towers/` | 场景、定义、建造/攻击契约 |
| `projectile` | `scenes/projectiles/` | 命中、回收/释放规则 |
| `economy` | `scripts/services/` | 单一权威写入者、变更信号 |
| `hud` | `scenes/ui/` | 只读订阅、输入遮挡规则 |
| `fx` | `scenes/fx/` | asset spec、Tween/Animation 生命周期 |

## target 对外能力

```text
validate_scene_ir(scene_ir) -> issues[]
resolve_output_paths(kind, id) -> paths
load_rules() -> godot-2d-tower-defense.json
build_asset_prompt(asset_spec, style_rules) -> prompt
static_check(project_dir) -> report
run_smoke(project_dir, scenario) -> report
```

## 适配边界

- 生产核心可规定“需要一条敌人路径”，但不得指定 Godot 节点。
- Godot adapter 将路径需求映射为 `Path2D`、`AStarGrid2D` 或 Navigation；选择必须在 Scene IR 中说明并带官方证据。
- `GameSession` 是会话状态权威；它是工程约定，不等同于 Godot 全局 API。
- `starter-godot/` 是可运行的验证样本，不是唯一推荐实现。任何偏离先更新 Scene IR 与测试契约。
