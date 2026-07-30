# 2D 塔防 Godot GameGen 交接包

## 目的

本目录是可移植、可审计、可直接交给 Codex 的 Dev Kit：它提供 IR 契约、读取门、官方 Godot 证据摘录、模板、验证器和系统提示词。它不是完整游戏、游戏生成器产品、网页应用或玩家侧工具。

## 角色链与权威顺序

```text
用户：宿主会话直接注入完整策划案、偏好、后续补充（只读最高优先级）
↓
Codex：理解 → PLAN-* 映射 → 缺口/冲突 → 技术规划 → IR 草案 → 等待确认
↓
Codex：确认后实现 Godot 与已批准资产接入 → 静态/运行/体验验证
```

- 用户策划不写入或复制为 `inputs/game-plan.md`；`plan-index.json` 仅含可追溯的短映射和会话 `source_ref`，`traceability.json` 记录审计链。
- CodeBuddy 只维护本 Kit，不开发具体游戏；职责详见 `CODEBUDDY_SCOPE.md`。
- Codex 不得生成、重写或扩写策划。缺失为 `UNRESOLVED`，冲突为 `DESIGN_CONFLICT`，API 证据缺失为 `NEEDS_API_CHECK`。

## 交接入口和读取顺序

1. 以 `system-prompt.codex.md` 作为 Codex 的完整系统指令。
2. 读取 `AGENTS.md`、本文件、`CODEBUDDY_SCOPE.md` 和 `godep-core/read-gates.md`。
3. 读取宿主会话完整策划与相关 `plan-index.json`、`gameplay-ir.json`、`scene-ir.json`、`asset-ir.json`、`test-ir.json`、`traceability.json`。
4. 用 `godep-core/task-routing.json` 按任务选择最小 wiki/API 摘录；不把 `godot-docs` 全库加入上下文。
5. 先更新 IR 草案或说明无需更新原因，输出问题与计划，等待用户确认。
6. 用户确认后才改 `.tscn`、`.gd`、`.tres`、资源绑定和正式资产。

## Canonical JSON IR

机器可读 IR 仅采用 JSON，Schema 在 `contracts/`，最小可验证样例在 `templates/`：

| IR | 用途 | 关键约束 |
|---|---|---|
| `plan-index` | 会话策划映射 | `direct_session_injection`、immutable、`PLAN-*`、会话 source_ref |
| `gameplay-ir` | 确认玩法规则 | 所有对象/数值/规则反向 `PLAN-*`；GameSession/BuildSlot/敌人/波次不变量 |
| `scene-ir` | Godot 技术投影 | engine、路径策略、运行时 PackedScene/容器/初始化、事件 emitter/consumer/effect |
| `asset-ir` | 风格与资产计划 | style revision、来源、占位策略；视觉不定义玩法几何 |
| `test-ir` | 策划验收路径 | 正常、边界、重开与运行证据 |
| `traceability` | 审计链 | `PLAN-* → IR → 文件 → 证据`，无 PLAN 文件需技术原因 |

人类审阅可由 JSON 渲染 Markdown 摘要，但不得创建 YAML/JSON 双份事实源。

## Godot 证据包

资料来自 `https://github.com/godotengine/godot-docs` revision `b4bb59f`。该来源是 `latest` 快照，非锁定运行时版本；每个目标项目先记录实际 Godot 4.x 小版本。

- `guides/tower-defense-methodology.md`：从逐字稿抽象的塔防开发方法论（15 章），涵盖工程基线、地图三层模型、实体场景化、建造状态机、波次结算不变量、战斗数据贯穿、UI/暂停/场景流程、数据 Resource 化、7 个垂直切片路线、反模式清单和任务读取路由。是架构与开发顺序经验来源，不是 Godot 4.x API 权威；涉及具体 API 须再查官方证据。逐字稿含 Godot 3.x 旧 API，方法论已标注迁移红线。
- `knowledge/godot-wiki/`：场景与输入、TileMap/建造格、寻路/导航、碰撞、UI/Timer/Tween/资源、CLI/日志的方法论和误用风险。
- `knowledge/godot-api/`：Node/PackedScene/ResourceLoader、TileMapLayer/AStarGrid2D、NavigationAgent2D/NavigationRegion2D、Area2D/CollisionShape2D、Control/Input/Timer/Tween 的类参考原子。
- `NavigationAgent2D` 与 `NavigationRegion2D` 在该快照标 Experimental；固定路线无明确需求时使用 `fixed_waypoints` 或 `path2d`，而非导航 Agent。

教程解释用途，类参考摘录确认 API 原子。资料不足时要标 `NEEDS_API_CHECK`，不能凭记忆调用。

## 美术交接边界

`策划情绪 → 文字定调 → 情绪版确认 → style-rules.json → asset-ir.json → brief → 元数据校验 → Scene IR 绑定`。

- `scene_visual`（背景、地表、远景、装饰、氛围）可生图。
- `gameplay_geometry`（路径、建造格、禁建、碰撞、遮挡、导航、终点）只能由 Gameplay/Scene IR 定义。
- 实际生图由宿主环境调用；Codex 输出规划、brief、绑定和验收。缺图必须落统一 placeholder，style revision 改变则旧资产标 `needs_review`。

## 验证与交付状态

1. `node tools/validate-ir.mjs --kit-root . --ir-dir <IR目录>` 校验 JSON、必需文件、PLAN 引用、容器、资产绑定、测试路径和追溯链。
2. 用锁定 Godot 二进制的 `--help` 确认 CLI，再做静态/导入/headless 检查并记录命令、版本、退出码、日志。
3. 用 Test IR 覆盖建塔、开波、移动、攻击或漏怪、结算、边界和重开。
4. 静态或构建通过不等于玩法通过。没有运行证据时只能 `implemented_unverified` 或 `blocked`；没有 Godot 二进制时必须报告“静态验证通过，运行验证未执行”。

## Starter 工程

`starter-godot/` 保留为原有最小骨架。本次 Dev Kit 升级未改写它；具体游戏只在确认 IR 后才应修改，并为每次修改记录影响范围与回滚点。