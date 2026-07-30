# Codex 读取门

## 0. 不可跳过的策划来源门

- 本轮唯一的策划正文来自宿主会话直接注入的用户消息。
- 不要求用户创建 `inputs/game-plan.md`，也不得将正文复制为项目事实源。
- `plan-index.json` 只保存 `PLAN-*`、原意短述、可辨识的会话章节/标题引用和状态；它不是策划正文副本。
- 无法定位会话章节、标题或段落时，新增 `UNRESOLVED`，不要伪造文件路径或引用。

## 1. 项目状态门

实现或规划前读取：

1. `AGENTS.md`、`GAME_GEN_HANDOFF.md`、`CODEBUDDY_SCOPE.md`；
2. `plan-index.json` 的相关 `PLAN-*`；
3. `gameplay-ir.json`、`scene-ir.json`、`asset-ir.json`、`test-ir.json` 的相关对象；
4. `traceability.json` 中已有文件、资产、测试证据链；
5. 本轮影响的 Godot 项目文件与已有验证记录。

文件不存在时，只能从 `templates/` 创建 IR 草案；不得据此杜撰策划。

## 2. 按需 Godot 证据门

- 先查 `godep-core/task-routing.json` 的任务类型。
- 读取该规则的 `methodology_refs` 指向的 `guides/tower-defense-methodology.md` 章节，理解架构与开发顺序（经验层，不是 API 权威）。
- 读取列出的 `knowledge/godot-wiki/` 以理解用途与风险。
- 对节点、属性、方法、信号或 CLI 参数的精确使用，读取列出的 `knowledge/godot-api/`。
- 资料未覆盖的原子 API 标记 `NEEDS_API_CHECK`，追加官方查证任务；不得用模型记忆代替。
- 资料来自 `godot-docs@b4bb59f` 的 `latest` 快照，先记录项目锁定的 Godot 小版本，再将其视为可用证据。
- 方法论来自逐字稿（Godot 3.x 时代），涉及节点名、API、属性、信号、Tween、TileMap 或暂停行为时必须再查 Godot 4.x 官方证据，不得照抄逐字稿代码。

## 3. IR 草案与确认门

| 阶段 | 可做 | 禁止 |
|---|---|---|
| 读取与映射 | 更新 `plan-index.json`、IR 草案、问题清单、技术计划 | 修改正式 Godot 文件或正式资源 |
| 用户确认前 | 标记 `UNRESOLVED`、`DESIGN_CONFLICT`、`NEEDS_API_CHECK` | 用默认规则、数值或美术补洞 |
| 用户确认后 | 修改已批准范围的 `.tscn`、`.gd`、`.tres`、绑定和资产 | 扩大未确认范围 |
| 验证后 | 记录证据、状态与经验 | 把静态通过表述为玩法通过 |
| 交织期 | 缺图时登记 `planned` 请求 + 用 placeholder 跑通 | 跳过 IR 直接在工程引用未登记图片 |
| 交织回填 | 资产 `accepted` 后替换占位、重跑 Test IR | 假设"图换了就行"不重验 |

每轮必须更新相关 IR，或记录“不更新”的原因、依据和受影响 `PLAN-*`。

## 4. 验证门

- 先执行 `node tools/validate-ir.mjs --kit-root . --ir-dir <IR目录>`。
- 静态校验通过后才可做 Godot 导入或 headless 检查。
- 运行/体验验证必须覆盖 `test-ir.json` 的正常、边界、重开路径。
- 没有运行证据时，仅可标记 `implemented_unverified` 或 `blocked`。