# CodeBuddy Dev Kit 完成报告

- 完成日期：2026-07-29
- 交付根目录：`td-godot-ai-dev-kit/`
- 角色边界：本次仅完善 Codex 交接包；未实现任何具体塔防游戏。

## 1. 新增与修改文件

### A. Codex 角色、读取门与路由

- 重写：`system-prompt.codex.md`
- 新增：`CODEBUDDY_SCOPE.md`
- 新增：`godep-core/read-gates.md`
- 新增：`godep-core/task-routing.json`
- 更新：`AGENTS.md`、`GAME_GEN_HANDOFF.md`、`README.md`
- 更新：`prompts/00-orchestrator.md`、`01-planner.md`、`02-godot-builder.md`、`03-gameplay-qa.md`
- 更新：`workflows/00-control-loop.md`、`godep-core/workflow.md`、`godep-core/validators.md`、`checklists/first-vertical-slice.md`

这些文件统一规定：用户策划由宿主会话直接注入且只读；Codex 在用户确认前只做读取、映射、追问与 IR 草案；缺失、冲突和 API 证据缺口分别使用 `UNRESOLVED`、`DESIGN_CONFLICT`、`NEEDS_API_CHECK`。

### B. Canonical JSON IR

新增 Schema：

- `contracts/plan-index.schema.json`
- `contracts/gameplay-ir.schema.json`
- `contracts/asset-ir.schema.json`
- `contracts/test-ir.schema.json`
- `contracts/traceability.schema.json`
- `contracts/style-rules.schema.json`

升级：`contracts/scene-ir.schema.json`。

新增/升级最小可验证模板：

- `templates/plan-index.json`
- `templates/gameplay-ir.json`
- `templates/scene-ir.json`
- `templates/asset-ir.json`
- `templates/test-ir.json`
- `templates/traceability.json`
- `templates/style-rules.json`
- `templates/README.md`

移除旧 YAML 机器事实模板和 Schema：`game-design`、`task-plan`、`test-report`。保留的 YAML 仅为 Kit 配置和 Godot 来源清单，不承担 IR 真相。

### C. Godot 便携证据包

新增 `knowledge/godot-wiki/`：

- `01-scenes-signals-input.md`
- `02-tilemap-and-build-grid.md`
- `03-pathfinding-and-navigation.md`
- `04-collision-and-combat.md`
- `05-ui-timer-tween-resources.md`
- `06-cli-debug-validation.md`

新增 `knowledge/godot-api/`：

- `node-packedscene-resource.md`
- `tilemaplayer-astargrid.md`
- `navigationagent2d-navigationregion2d.md`
- `area2d-collisionshape2d.md`
- `control-input-timer-tween.md`

更新：`knowledge/godot-source-manifest.yaml`，记录本地 `godot-docs` 路径、仓库 URL、revision `b4bb59f`、`latest` 风险和精确 RST 来源。每份新摘录均包含用途、可确认事实、塔防实施规则、不可假定、来源五节，并保留 `latest` 与 Experimental 风险。

新增 `guides/tower-defense-methodology.md`：从逐字稿（`全集_逐字稿.txt`，6594 行）抽象的 15 章塔防开发方法论，涵盖工程基线、地图三层模型、实体场景化、建造状态机、波次结算不变量、战斗数据贯穿、UI/暂停/场景流程、数据 Resource 化、7 个垂直切片路线、反模式清单、任务读取路由和验收复盘模板。已标注 Godot 3→4 迁移红线，明确逐字稿是经验来源而非 API 权威。`task-routing.json` 每条规则新增 `methodology_refs` 指向方法论章节，`source-register.md` 已将逐字稿标记为已接入。

### D. 美术交接与验证器

- 重写：`guides/art-assets.md`
- 新增：`prompts/image-generation-brief.md`
- 新增：`tools/validate-ir.mjs`
- 更新：`config/kit-manifest.yaml`、`godot-target/build-run.md`

验证器零依赖，校验 JSON 可解析、六类 IR 必需文件和字段、`PLAN-*` 追溯、Scene 运行时容器/实例、资产绑定与占位、Test IR 路径和 Traceability 跨引用。

## 2. 关键设计选择

1. **会话策划不落盘为正文**：`plan-index.json` 只存 `PLAN-*`、短述与可辨识会话引用，避免复制、改写或制造第二事实源。
2. **JSON 是唯一机器 IR**：Gameplay、Scene、Asset、Test、Traceability 分层，Scene IR 不再是唯一 IR；Markdown 仅供人类审阅。
3. **确认门前禁止实现**：Codex 未获用户确认不得改 `.tscn`、`.gd`、`.tres`、资源绑定或正式资产。
4. **证据最小化路由**：按任务读取必要 wiki 与 API 原子；教程不充当 API 签名。资料是 `latest` 快照，目标工程仍必须锁定实际 Godot 4.x 小版本。
5. **玩法几何与美术解耦**：图片只承担 `scene_visual`；路线、格位、碰撞、导航和终点只由 Gameplay/Scene IR 定义。
6. **状态证据优先**：静态/构建成功不等于玩法通过；无运行证据只能是 `implemented_unverified` 或 `blocked`。

## 3. 静态验证命令与结果

以下命令均在本次交付根目录上成功执行：

```powershell
node tools/validate-ir.mjs --kit-root . --ir-dir templates --strict
# IR validation passed: templates (0 warning(s)).

node --check tools/validate-ir.mjs
# exit 0

# 递归 JSON.parse contracts/templates/rules/routing
# Parsed JSON files: 16

# 检查 11 份新 Godot 摘录的五个固定小节、b4bb59f 与 latest 风险
# Portable evidence checks passed: 11

git diff --check
# exit 0
```

IDE 诊断：`0` 项。

## 4. ZIP 交付

- 归档：`../td-godot-ai-dev-kit.zip`
- 归档内容：本 Dev Kit 根目录的全部当前文件（不含外部 `godot-docs` 资料库）。
- ZIP 验证：使用 .NET `System.IO.Compression.ZipFile` 成功打开，并确认 `README.md`、`system-prompt.codex.md`、`CODEBUDDY_SCOPE.md`、完成报告、IR 验证器、Plan Schema 和 Traceability 模板存在。

## 5. 未完成项与运行验证边界

- 未实现任何用户具体游戏、玩法、数值、塔、敌人、关卡或生图资产；这属于确认后的 Codex 工作。
- 未调用生图服务；本 Kit 只提供 brief、资产契约、来源和验收链，实际生成由宿主环境处理。
- 当前环境未发现可执行的 `godot` / `godot4` 二进制，因此没有执行 Godot 导入、headless 或体验测试。结论为：**静态验证通过，运行验证未执行**。
- `starter-godot/` 未被本次修改；原有骨架保持兼容，具体游戏实施时应以 Git 变更或复制目录作为回滚点。
- `godot-docs@b4bb59f` 是 `latest` 快照；每个下游项目必须先锁定自己的 Godot 4.x 小版本，特别是 `NavigationAgent2D` / `NavigationRegion2D` 的 Experimental 风险。

## 6. 代码-美术交织工作流补充

原 Kit 将美术绑定放在实现最后一步（串行）。本次补充了代码与美术在开发期按需交织的完整闭环：

### 改动文件

| 文件 | 改动 |
|---|---|
| `workflows/00-control-loop.md` | 阶段 2 从线性改为"代码→资产请求→placeholder 跑通→资产回填→重验"交织子循环 |
| `guides/art-assets.md` | 新增"按需资产请求→回填闭环"章节，7 步子循环 + 约束 |
| `godep-core/task-routing.json` | 新增 `asset_request` 和 `asset_fillback` 两个任务类型 |
| `contracts/asset-ir.schema.json` | asset 增加 `requested_by_task`、`replaces_placeholder`、`fillback_binding` 三个交织字段 |
| `tools/validate-ir.mjs` | 新增交织检查：`replaces_placeholder` 指向的资产存在；声明 replace 但未 accepted 时告警；scene-ir 绑定 `planned`/`blocked` 资产时告警 |
| `prompts/02-godot-builder.md` | 规则 6 从"仅按已批准绑定"改为"缺图时登记请求+用 placeholder 跑通，回填后替换并重验" |
| `system-prompt.codex.md` | 新增"代码与美术在开发期交织"约束段 |
| `godep-core/read-gates.md` | 确认门表格新增"交织期"和"交织回填"两行 |
| `godep-core/workflow.md` | 实现步骤标注交织行为 |
| `godep-core/validators.md` | 新增交织完整性检查项 |
| `templates/asset-ir.json` | 新增 `ASSET-ENEMY-SPRITE-001` 演示交织中途态（planned + replaces_placeholder） |
| `templates/scene-ir.json` | 占位绑定注释标注待回填目标 |

### 交织闭环

```
代码实现 → 缺图 → asset-ir 登记 planned + placeholder 跑通
→ 继续 code → brief 交宿主生成
→ 资产回填 accepted → 替换工程占位 → 重跑 Test IR
→ 下一个功能点
```

### 验证结果

```powershell
node tools/validate-ir.mjs --kit-root . --ir-dir templates
# WARNING: Asset 'ASSET-ENEMY-SPRITE-001' declares replaces_placeholder but
#          generation_status is 'planned', not accepted/needs_review.
# IR validation passed: templates (1 warning(s)).
```

该 warning 是预期的——模板演示了交织中途态（资产已登记请求、声明要替换占位，但尚未回填为 accepted），验证器正确捕获了这一状态。真实项目中，资产回填为 `accepted` 后此 warning 消失。
