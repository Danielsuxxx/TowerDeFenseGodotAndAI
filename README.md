# 失控序列：诡秘塔防

一款由 AI 协作制作的 **Godot 4 中文 2D 策略塔防游戏**，也是一个可审计的 AI 游戏开发实验项目。

本仓库同时包含两部分：

1. **GameGen Dev Kit**：把策划案映射成可审计的 JSON IR，以读取门、确认门、验证器和追溯链约束 AI 修改；
2. **《失控序列：诡秘塔防》**：使用这套流程开发出的 2D 策略塔防原型，用于验证从灰盒、玩法闭环到 AI 美术接入和回归测试的完整开发链路。

> 当前是开发原型与方法探索，不是已完成的商业游戏。仓库重点不只是“做出一个塔防”，也包括记录 AI 开发游戏时如何避免结构漂移、资产错绑和测试失真。

![标题画面](docs/dev-log/images/10-title-screen.png)

## 演示视频

[▶ 观看 2 分钟游戏录屏](docs/media/gameplay-demo-2026-08-24.mp4)

> 视频使用 Git LFS 存储。克隆仓库后如只看到指针文件，请先安装 Git LFS，然后执行 `git lfs pull`。

## 当前可玩内容

- 1280×720 的 Godot 4.7.1 项目；
- 标题画面、首局引导、选关、星级、胜利与失败结算；
- 双地图、四波敌潮、低地阻挡与高地远程部署；
- 五条途径角色：暴君、空想家、红祭司、审判者、愚者；
- 部署、集火、升序列、失控、镇压、卖出和灵性经济；
- 路线、部署位、禁行区、锚点与 HUD 分层；
- AI 生成角色、敌人、标题原画和地形图集；
- 五名角色的八方向动作图集，以及分途径的攻击、命中和恢复节奏；
- 途径专属攻击特效，以及升序列/失控/击杀/卖出反馈；
- 32 秒可循环战斗音乐、13 类玩法音效与独立 Music/SFX 混音总线；
- headless 运行探针覆盖部署、阻挡、波次、胜负、UI、路径与完整通关。

![备战画面](docs/dev-log/images/08-v2-prepare.png)

![战斗画面](docs/dev-log/images/12-fx-v3-combat.png)

## 为什么这个仓库不只是一份游戏源码

AI 很擅长快速完成局部任务，但长链路开发容易出现以下问题：

- 渲染坐标与点击区域各维护一份，改一处漏一处；
- 生成资产有图，但不知道对应哪个玩法对象和图集格；
- 场景已经增加节点，IR 与文档仍停留在旧结构；
- 测试全绿，但测试脚本自己可能带着错误策略；
- 一次修改同时污染玩法、表现和场景切换。

GameGen Dev Kit 用一条可追溯链收紧这些问题：

```text
用户策划 / PLAN-*
        ↓
Canonical JSON IR
        ↓
Godot 场景、脚本与资产绑定
        ↓
运行探针、截图和日志证据
        ↓
traceability.json 回溯
```

核心原则：

- **权威逻辑先行**：先用运行时直绘灰盒和轻量占位打通最小可玩闭环，再进入美术与代码交织；
- **唯一真相源**：Gameplay / Scene / Asset / Test IR 只维护机器可读 JSON；
- **确认后实现**：缺失信息标记为 `UNRESOLVED`，不让 AI 擅自补设关键玩法；
- **视觉不决定几何**：路径、部署格、碰撞和终点来自玩法与场景契约，不能从图片反推；
- **没有证据不算完成**：只写完代码但没有运行验证，仍属于未验证状态。

## 仓库结构

```text
.
├─ project.godot              # 《失控序列》Godot 项目入口
├─ scenes/                    # 主场景、单位和敌人场景
├─ scripts/                   # 玩法、服务、UI、实体与编辑器脚本
├─ resources/                 # 地图包、图集映射等数据资源
├─ assets/                    # 运行时美术与生成资产
├─ tests/                     # Godot headless 运行探针
├─ ir/                        # 当前游戏的 Canonical JSON IR
├─ logs/                      # 验证日志与运行证据
├─ docs/                      # 开发日志、状态快照和测试说明
└─ gamegen-kit/               # 可复用的 GameGen Dev Kit
   ├─ contracts/              # JSON Schema
   ├─ templates/              # 最小 IR 模板
   ├─ knowledge/              # 精简的 Godot 证据库
   ├─ godep-core/             # 读取门、任务路由与验证规则
   ├─ guides/                 # 塔防开发与美术交接方法
   ├─ prompts/                # AI 交接提示词
   └─ tools/                  # IR 校验与项目快照工具
```

更完整的 Dev Kit 说明见 [`gamegen-kit/README.md`](gamegen-kit/README.md)。

## 环境要求

- [Godot Engine 4.7.1](https://godotengine.org/)（项目使用 Compatibility 渲染器）；
- Node.js 22+（仅用于 Dev Kit 的校验和状态快照工具）；
- Git。

## 快速开始

```bash
git lfs install
git clone https://github.com/Danielsuxxx/TowerDeFenseGodotAndAI.git
cd TowerDeFenseGodotAndAI
```

使用 Godot 编辑器打开根目录的 `project.godot`，或通过命令行运行：

```bash
godot --path .
```

如果本机命令名是 `godot4`，将上面的 `godot` 替换为 `godot4`。

## 验证

先导入资源：

```bash
godot --headless --path . --import
```

运行最小冒烟测试：

```bash
godot --headless --path . --script res://tests/smoke.gd
```

运行完整策略通关探针：

```bash
godot --headless --path . --script res://tests/full_playthrough_probe.gd
```

运行几个关键专项探针：

```bash
godot --headless --path . --script res://tests/victory_probe.gd
godot --headless --path . --script res://tests/blocking_probe.gd
godot --headless --path . --script res://tests/ui_layout_probe.gd
godot --headless --path . --script res://tests/route_state_report_probe.gd
```

校验 Dev Kit 模板与追溯关系：

```bash
node gamegen-kit/tools/validate-ir.mjs \
  --kit-root gamegen-kit \
  --ir-dir gamegen-kit/templates
```

生成工程全景快照：

```bash
node gamegen-kit/tools/render-flatten-snapshot.mjs
```

快照会汇总场景树、IR 漂移、文件行数预算、当前改动契约和验证入口，输出到 [`docs/state/flatten-snapshot.md`](docs/state/flatten-snapshot.md)。

## AI 协作工作流

修改 `.tscn`、`.gd`、`.tres` 或资产绑定前：

1. 阅读根目录 [`AGENTS.md`](AGENTS.md)；
2. 阅读 `gamegen-kit/system-prompt.codex.md`、`gamegen-kit/AGENTS.md`、`gamegen-kit/GAME_GEN_HANDOFF.md`；
3. 对照 `ir/` 确认权威规则、节点、资产与测试契约；
4. 只修改确认范围内的文件；
5. 运行相关探针，把证据写入 `logs/` 或 `docs/test/`；
6. 更新 `ir/traceability.json`，确保 `PLAN-* → IR → 实现 → 证据` 可回溯；
7. 刷新 flatten snapshot，检查场景与 IR 是否再次漂移。

## 开发过程中的代表性结论

- AI 美术生成本身更像成本与速度问题，真正困难的是**资产与玩法逻辑对齐**；
- 纯色背景生成 + 自适应键色抠图，比要求模型直接输出透明底更稳定；
- 塔防数值不是逐项拧螺丝：敌人死亡位置会改变阻挡和输出窗口，单体削弱可能让结果更差；
- 自动探针能证明规则路径成立，但不能替代人类试玩对“是否好玩、是否清楚”的判断；
- 主场景、玩法状态、HUD、输入和特效必须保持边界，否则 AI 长链路修改很容易局部正确、整体漂移。

完整过程见 [`docs/dev-log/2026-08-05-devlog.md`](docs/dev-log/2026-08-05-devlog.md)。

## 当前局限与下一步

- 仍是可玩原型，音频、BOSS 机制和内容规模尚未达到正式产品标准；
- 当前 Dev Kit 带有明显的 2D 塔防品类经验，迁移到棋牌、经营或横版玩法仍需重新验证；
- 自动测试覆盖规则正确性，但手感、反馈和可理解性仍需真人试玩；
- 后续方向：第三张地图、BOSS 机制化、音频接入、更多途径/序列深度，以及把项目经验进一步抽象为可复用母版与 Mod 契约。

## License

本仓库目前未附带开源许可证。除非仓库所有者另行声明，否则默认保留全部权利；如计划开放社区使用或接受贡献，建议补充明确的 License 与贡献指南。
