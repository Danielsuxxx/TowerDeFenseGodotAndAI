# 美术生图交接链

## 目标与职责

本包约束 Codex 输出**资产规划、风格规则、资产规格、资源绑定与验收**；实际调用生图能力由宿主环境完成。用户直接注入的策划案定义世界观和战斗情绪，Codex 不得自行扩写美术方向。

完整链路：

```text
已确认的策划世界观/战斗情绪
→ 文字定调
→ 情绪版确认
→ style-rules.json
→ asset-ir.json
→ 单资产或场景生图 brief
→ 文件命名、尺寸、透明底、元数据校验
→ scene-ir.json.asset_bindings
```

前一步未确认，后一步不得批量生成或绑定为正式资源。

## 两类产物必须分离

| 类型 | 包含 | 权威来源 | 是否可直接生图 |
|---|---|---|---|
| `scene_visual` | 背景、地表、远景、装饰、氛围 | 由策划定义的视觉方向，受 style rules 约束 | 可以 |
| `gameplay_geometry` | 路径点、建造格、禁建区、碰撞、多层遮挡、终点触发区 | Gameplay IR 与 Scene IR | 不可以；不得从图中推断 |

场景图不拥有玩法语义。任何图片都不能决定敌人路线、BuildSlot、碰撞、导航数据或终点范围。

## 交接文件

1. `contracts/style-rules.schema.json` 定义可机读风格契约；`templates/style-rules.json` 是草案起点。
2. `asset-ir.json` 为 Canonical JSON 资产清单。每项必须有 `PLAN-*`、类型、角色、尺寸、透明底、状态、层级、风格修订、生成状态、预期路径、依赖与来源。
3. `prompts/image-generation-brief.md` 为单资产/场景 brief 的输出模板；它不是宿主生图 API 调用。
4. `scene-ir.json.asset_bindings` 记录资产如何绑定到场景消费者。

## 风格与资产规则

- 文字定调只能忠实转述用户已确认的题材、情绪、可读性要求和排除项；未知项标 `UNRESOLVED`。
- 情绪版包含可追溯锚点，用户确认后才更新 `style-rules.json.approval_status` 为 `approved`。
- 同一资产批次只能使用同一 `style_revision`。revision 变化时，旧资产全部标记 `needs_review`，不得静默沿用。
- `scene_visual` 可用非透明背景；塔、敌人、投射物、UI、FX 等按资产规格决定透明底，不能默认猜测。
- 缺图使用 `asset-ir.json.placeholder_policy` 的统一占位资源；正式场景不得依赖“后续再生成”。
- asset provenance 至少注明 origin、license_status 和可选 brief 路径；未验收资源不能标 `accepted`。

## 单项验收

每项资产在绑定前检查：

1. 文件名和 `expected_path` 一致；
2. 像素尺寸匹配 `dimensions`；
3. 透明底要求满足；
4. 所属层级、状态和依赖完整；
5. `style_revision` 与当前规则一致；
6. 有来源与许可证状态；
7. 无缺图时回落到统一 placeholder；
8. Scene IR 绑定消费者存在，且不引入 gameplay geometry。

## 非目标

本链路不生成策划、不调用图像服务、不实现玩家侧工具，也不取代 Godot 资源导入验证。

## 按需资产请求→回填闭环（与代码交织）

前置规划链适用于实现前可批量确认的场景视觉。实现期写代码时按需发现缺图，走以下交织闭环，而非"先写完全部代码再补图"。

补充：若要复用已经在项目中验证过的 2D 资产生产方法，请同时阅读 `guides/2d-asset-production-loop.md`。该文档强调样张验证、运行时衍生、透明底核验、占位替换和重验闭环的分阶段纪律。

### 触发条件

Codex 在实现某个功能点时，`.tscn`/`.gd` 需要引用一个尚未登记的视觉资源（敌人精灵、投射物、特效、UI 图标等）。

### 子循环步骤

| 步骤 | 动作 | 产物 |
|---|---|---|
| 1. 请求登记 | 在 `asset-ir.json.assets` 新增条目，`generation_status: planned`，填 `source_refs`/`type`/`role`/`dimensions`/`layer`/`style_revision`/`expected_path` | asset-ir 新条目 |
| 2. 占位绑定 | 工程 `.tscn`/`.gd` 先引用 `placeholder_policy.fallback_asset_id`；在 `scene-ir.asset_bindings` 登记占位绑定 | 代码可跑通 |
| 3. 继续代码 | 用 placeholder 让逻辑跑通，不阻塞后续功能实现 | 可运行（占位态） |
| 4. 输出 brief | 按 `prompts/image-generation-brief.md` 输出该资产的生图 brief，交给宿主环境 | brief 文档 |
| 5. 资产回填 | 宿主产出文件后：`generation_status: generated` → 校验尺寸/透明底/风格 → `accepted`；填 `replaces_placeholder` 和 `fillback_binding` | asset-ir 更新 |
| 6. 工程替换 | 替换 `scene-ir.asset_bindings` 和 `.tscn`/`.gd` 中的 placeholder 引用为真实 `res://` 路径 | 工程引用真实资产 |
| 7. 重验 | 重跑受影响的 Test IR 正常/边界路径，记录证据 | 追溯链更新 |

### 约束

- 不得跳过 `asset-ir.json` 直接在工程里引用未登记图片。验证器会检查 Scene IR 绑定的资产是否都已登记。
- `generation_status` 为 `planned`/`blocked` 的资产，工程中只能用 placeholder；不得声明为可运行的真实资源。
- 资产回填后必须重验，不能假设"图换了就行"——尺寸、碰撞、层级可能变化。
- `replaces_placeholder` 指向的占位资产仍保留在 `asset-ir.json` 中（不删除），以便回滚。
- 交织不改变确认门：用户确认的是 IR 和技术决策，不是每张图；但 style_revision 变化仍需用户确认。
