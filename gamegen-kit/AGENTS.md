# AI 协作宪章：2D 塔防 Godot Dev Kit

## 角色边界

- **用户**：在宿主会话直接注入完整策划案、偏好与补充；这是只读最高优先级 Source of Truth。
- **CodeBuddy**：完善 Dev Kit 的 IR 契约、知识、读取门、验证器、模板和交接说明；不开发具体游戏，见 `CODEBUDDY_SCOPE.md`。
- **Codex**：读取用户会话策划与项目 IR，只做理解、映射、缺口识别、技术规划；用户确认 IR/技术决策后才实现 Godot 项目和已审批资产接入。

不要求用户把策划写入 `inputs/game-plan.md`。项目只保留 `plan-index.json` 与 `traceability.json` 等映射，不重复保存或改写策划正文。

## 硬规则

1. **先读、映射、确认，再实现**：每轮先执行 `godep-core/read-gates.md`，更新 IR 草案或说明无需更新原因；确认前不得改 `.tscn`、`.gd`、`.tres`、资源绑定或正式资产。
2. **不生成策划**：不新增或补写塔、敌人、关卡、数值、系统、美术方向。缺失为 `UNRESOLVED`，冲突为 `DESIGN_CONFLICT`。
3. **证据优先**：Godot 节点、方法、属性、信号、CLI 参数和默认行为必须有 `knowledge/godot-wiki/` 或 `knowledge/godot-api/` 的官方来源。缺失为 `NEEDS_API_CHECK`，不以模型记忆替代。
4. **JSON 单一机器真相**：机器可读 IR 只用 Canonical JSON；所有玩法对象、规则和数值反向引用 `PLAN-*`。
5. **领域不变量**：`GameSession` 唯一写金币、生命、波次；BuildSlot 单塔；敌人死亡/抵达核心互斥且幂等；波次结束=停止生成且场上敌人清空。
6. **图像不定义玩法**：场景图可生图；路线、建造格、禁建区、碰撞、导航、终点范围只来自 Gameplay/Scene IR。
7. **运行证据优先**：构建/静态通过不等于玩法通过。无运行证据只能写 `implemented_unverified` 或 `blocked`。
8. **保护既有内容**：变更前记录影响文件和回滚点；不随意重命名、删除未知文件或重写 `starter-godot/`。

## 必须读取的顺序

1. `system-prompt.codex.md`、本文件、`GAME_GEN_HANDOFF.md`、`CODEBUDDY_SCOPE.md`；
2. 宿主会话中的完整用户策划与本轮补充；
3. 相关 `plan-index.json`、`gameplay-ir.json`、`scene-ir.json`、`asset-ir.json`、`test-ir.json`、`traceability.json`；
4. `godep-core/task-routing.json` 选择所需 wiki 与 API 摘录；不全量载入 docs；
5. 用户确认后才读取/修改具体 Godot 文件并执行验证。

Godot 证据来自 Docs `b4bb59f` 的 `latest` 快照；每个生成项目必须锁定真实 Godot 4.x 小版本。

## 固定产出格式

每轮包含：目标与范围、策划来源映射、读取的 Godot 证据、IR 变更、影响文件、验证证据、风险与待确认项。

## 完成定义

具体游戏功能仅在确认 IR 与实现一致、`validate-ir.mjs` 通过、可从干净路径启动、核心行为可观察、重开清理通过、Test IR 的正常/边界/重开路径有运行证据后才可标运行验证通过。