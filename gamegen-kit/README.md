# 2D 塔防 Godot GameGen Dev Kit

这是一个可交给 Codex 的**工程交接与约束包**，不是完整游戏、网页产品、游戏内编辑器或另一个游戏生成器。它把用户直接注入的策划案映射为可审计的 Canonical JSON IR，并以最小 Godot 官方证据、读取门、确认门和验证链约束具体游戏实现。

## 边界

- 用户在宿主会话中直接提供完整策划案、偏好与补充；策划正文是只读最高优先级 Source of Truth，不要求写入 `inputs/game-plan.md`。
- CodeBuddy 维护本 Dev Kit 的契约、知识、模板、验证器与交接文档；不开发具体游戏。见 `CODEBUDDY_SCOPE.md`。
- 下游 Codex 先读取→映射→追问→规划，输出 `PLAN-*` 与 IR 草案；只有用户确认后才实现 Godot 场景、脚本、资源与资产绑定。见 `system-prompt.codex.md`。
- 缺失信息必须标 `UNRESOLVED`，冲突标 `DESIGN_CONFLICT`，缺少官方 API 证据标 `NEEDS_API_CHECK`。

## 两阶段使用方式

### 阶段 A：CodeBuddy 完善 Dev Kit

1. 维护 `contracts/` 中的 JSON Schema、`templates/` 中的最小 Canonical JSON IR、读取门和无依赖验证器。
2. 从锁定来源提炼 `knowledge/godot-wiki/` 和 `knowledge/godot-api/` 证据，不复制整个 `godot-docs` 仓库。
3. 执行 `node tools/validate-ir.mjs --kit-root . --ir-dir templates`，打包并记录 `CODEBUDDY_COMPLETION_REPORT.md`。
4. 不根据用户策划实现 `starter-godot/` 或主动补设玩法。

### 阶段 B：Codex 实现具体游戏

1. 宿主会话直接注入完整用户策划；Codex 读取 `system-prompt.codex.md`、`AGENTS.md`、`GAME_GEN_HANDOFF.md`、`godep-core/read-gates.md` 和项目状态。
2. Codex 将策划映射为 `plan-index.json`，再更新相关 Gameplay / Scene / Asset / Test / Traceability IR 草案。
3. 按 `godep-core/task-routing.json` 只读取需要的 Godot wiki/API 证据，输出问题与技术计划，等待用户确认。
4. 确认后，按 IR 实现 `.tscn`、`.gd`、`.tres`、资源绑定和已审批资产接入。
5. 先静态验证，再用锁定 Godot 二进制执行运行与体验测试；没有运行证据只能标 `implemented_unverified` 或 `blocked`。

## Canonical JSON IR

所有机器可读 IR 只使用 JSON，避免 YAML/JSON 双份真相；人类审阅可从 JSON 生成 Markdown 摘要。模板位于 `templates/`：

| 文件 | 作用 |
|---|---|
| `plan-index.json` | 用户会话策划的只读 `PLAN-*` 映射，不保存策划正文 |
| `gameplay-ir.json` | 已确认玩法规则、对象、事件、不变量与未解决项 |
| `scene-ir.json` | Gameplay IR 的 Godot 技术投影、路径策略、运行时实例与事件流 |
| `asset-ir.json` | 风格版本、资产规格、来源、占位策略与视觉绑定 |
| `test-ir.json` | 正常、边界、重开验证路径和所需证据 |
| `traceability.json` | `PLAN-* → IR → Godot 文件 → 测试证据` 审计链 |

每个真实项目将模板复制到独立 IR 目录，替换模板演示条目，不复制用户策划正文。

## 读取与证据

- `godep-core/read-gates.md` 定义会话策划、项目状态、IR、按需 Godot 证据和用户确认门。
- `godep-core/task-routing.json` 按地图/建造格、路径、寻路、战斗、UI、资源实例化、验证、资产请求/回填等任务路由最小资料集，每个规则含 `methodology_refs` 指向方法论章节。
- `guides/tower-defense-methodology.md` 是从逐字稿抽象的塔防开发方法论（15 章），提供工程组织、开发顺序、建造状态机、波次结算、反模式和 7 个垂直切片路线。是经验层，不是 Godot 4.x API 权威。
- `knowledge/godot-wiki/` 解释实施用途和风险；`knowledge/godot-api/` 记录类参考 API 原子。资料来自 Godot Docs `b4bb59f`，但它是 `latest` 快照；实际项目必须锁定 Godot 4.x 小版本。
- 不把完整 `godot-docs` 仓库塞入模型上下文，教程不能替代精确 API 签名。

## 美术交接

生图链为：策划世界观/战斗情绪 → 文字定调 → 情绪版确认 → `style-rules.json` → `asset-ir.json` → 单项 brief → 元数据校验 → Scene IR 绑定。详见 `guides/art-assets.md` 与 `prompts/image-generation-brief.md`。

`scene_visual` 可以生图；`gameplay_geometry`（路径、建造格、禁建区、碰撞、导航、终点）只能由 Gameplay/Scene IR 定义，绝不能从图片推断。

## 静态校验

```powershell
node tools/validate-ir.mjs --kit-root . --ir-dir templates
```

验证器无第三方依赖，检查 JSON/路由/Schema 可解析、IR 必需文件、`PLAN-*` 引用、场景运行时容器与实例、资源绑定、测试路径和追溯链。它不替代 Godot 导入、headless 运行或玩法测试。

## 目录重点

- `contracts/`：Canonical JSON IR 和 style rules Schema。
- `templates/`：能通过静态验证的最小 IR 示例。
- `knowledge/godot-wiki/`、`knowledge/godot-api/`：离线可携的紧凑官方证据摘录。
- `godep-core/`：读取门、任务路由、通用工作流与验证规则。
- `guides/`、`prompts/`：生图和 Codex 交接说明。
- `starter-godot/`：原有最小工程骨架；本次未改写。
