# GameGen 生产核心工作流

## 状态机

`initialized → mapped → ir-draft → user-confirmed → implemented_unverified → static-passed → runtime-verified → playtest-passed`

任何代码、场景、资源、数值或规则改动都必须回退到 `implemented_unverified` 或更早适当阶段，并重新验证受影响 Test IR 路径。

## 最小输入

- 宿主会话中直接注入的用户完整策划与后续补充；
- 目标 Godot 精确版本、已有工程状态、本轮范围和非目标；
- 已有 `plan-index.json`、Gameplay / Scene / Asset / Test / Traceability IR；
- 可观察的验收条件与重开规则。

不创建或要求 `game-design.yaml`，也不把用户策划正文复制进项目。

## 操作顺序

1. **读取**：读取会话策划、项目状态、相关 IR 和读取门。
2. **映射**：生成/更新 `PLAN-*`；缺失标 `UNRESOLVED`，冲突标 `DESIGN_CONFLICT`。
3. **证据**：按任务路由查最小 Godot wiki/API；缺口标 `NEEDS_API_CHECK`。
4. **确认**：更新 IR 草案和影响/验证计划，等待用户确认。
5. **实现**：仅确认后按 Gameplay/Scene/Asset IR 小步落地。代码与美术交织：缺图时先在 asset-ir 登记 `planned` 请求并用 placeholder 跑通，资产回填后替换并重验。
6. **静态**：运行无依赖 IR 验证器和已验证的 Godot 静态检查。
7. **体验**：覆盖 Test IR 正常、边界、重开路径并记录证据。
8. **经验**：记录失败/成功、版本、PLAN、IR 和复现链接。

## 完成定义

没有运行证据时不可声称玩法完成。只有 IR 与实现一致、验证器通过、正常/边界/重开存在运行观察且 Traceability 链完整时，具体功能才可标 `playtest-passed`。
## Runtime hardening addendum (2026-08-02)

For coordinator-file, battlefield-layout, scene-authority, or runtime-container changes, expand runtime verification into:

1. static validation
2. calibration sync gate
3. binding sync gate
4. scene parse gate
5. short deterministic runtime probes
6. long-session probes

Do not treat these four checks as interchangeable.

## Graybox calibration addendum (2026-08-03)

Before formal art production, gameplay-facing 2D scenes should stay on a **graybox + calibration + metadata** baseline:

1. gameplay geometry stays authoritative in code / IR
2. calibration labels stay authoritative for placement
3. asset metadata references calibration ids but does not redefine them
4. background art may decorate the scene, but must not silently become route, slot, or HUD authority

If `resources/calibration/scene-calibration.v1.json` exists, quality gates should fail when:

- calibration points drift from `scripts/config/battlefield_layout.gd`
- route-render paths and runtime enemy paths drift apart
- asset metadata references unknown calibration ids

If a project also has scene-ir plus project-local asset metadata, quality gates should fail when:

- scene-ir asset bindings drift away from metadata binding targets
- asset-ir fillback state and metadata binding intent disagree
- runtime path or style revision drift appears for the same semantic asset
