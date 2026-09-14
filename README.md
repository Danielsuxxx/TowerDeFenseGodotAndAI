# 失控序列：诡秘塔防

一款由 AI 协作制作的 **Godot 4 中文 2D 策略塔防游戏**。

代码以 [MIT License](LICENSE) 开源；字体、音频与生成式视觉素材采用各自独立条款，详见 [LICENSES.md](LICENSES.md)。

在雾港与回廊间部署五条途径的超凡者，守住锚点，并在灵性、站位、升序列和失控风险之间做出选择。这也是一个可审计的 AI 游戏开发实验：从策划映射、游戏代码、生成式美术到自动化通关测试，整条开发链路都保留在仓库中。

![部署阶段实机画面](docs/readme/01-deployment.png)

[🎮 在浏览器中直接游玩](https://danielsuxxx.github.io/TowerDeFenseGodotAndAI/) · [▶ 观看 2 分钟完整实机录屏](docs/media/gameplay-demo-2026-08-24.mp4)

## 游戏演示

网页版由 Godot 导出为 WebAssembly，玩家无需安装 Godot：

[立即开始网页试玩](https://danielsuxxx.github.io/TowerDeFenseGodotAndAI/)

> 演示视频使用 Git LFS 存储。在 GitHub 页面可以直接打开；克隆后如只看到 LFS 指针，请执行 `git lfs pull`。

## 玩法概览

- 在高台和低地部署超凡者，用远程输出、近战阻挡和集火守住路线；
- 经营灵性，决定抽取、部署、升序列、镇压或卖出角色；
- 利用暴君、空想家、红祭司、审判者、愚者五条途径的定位和攻击语言；
- 应对双地图、四波敌潮、南北压力、失控与锚点生命；
- 通过首局引导、选关、星级和胜败结算完成一局闭环。

## 当前版本

- Godot 4.7.1，1280×720，Compatibility 渲染器；
- 五名可部署角色的八方向动作图集；
- 六类敌人、分途径攻击特效和可读的敌我地面标记；
- 32 秒可循环战斗音乐、13 类玩法音效、Music/SFX 独立混音总线；
- 自动化探针覆盖部署、阻挡、攻击、波次、UI、美术资产和完整通关。

### 波次交战

![第二波交战画面](docs/readme/02-wave-combat.png)

### 后期阵容

![第三波阵容与敌人](docs/readme/03-late-wave.png)

## 如何运行

### 普通玩家

[打开网页版](https://danielsuxxx.github.io/TowerDeFenseGodotAndAI/) 即可游玩，无需安装 Godot。建议使用较新的 Chrome、Edge 或 Firefox，并在第一次加载完成后点击游戏画面以启用键盘与音频。

仓库目前尚未提供 Windows 发行包；如果需要离线双击运行，后续可在 GitHub Releases 增加 `.exe` 与 `.pck` 压缩包。

### 从源码运行

需要：

- [Godot Engine 4.7.1](https://godotengine.org/)；
- Git 与 [Git LFS](https://git-lfs.com/)；
- Node.js 22+（只有运行 Dev Kit 校验时才需要）。

```bash
git lfs install
git clone https://github.com/Danielsuxxx/TowerDeFenseGodotAndAI.git
cd TowerDeFenseGodotAndAI
git lfs pull
```

用 Godot 编辑器打开根目录的 `project.godot`，或通过命令行启动：

```bash
godot --path .
```

如果本机命令名是 `godot4`，将上面的 `godot` 替换为 `godot4`。

## AI 如何参与制作

这个项目不只是“让 AI 写代码”，而是尝试解决 AI 长链路开发中最容易失控的几件事：

- 用 Canonical JSON IR 将策划、场景、资产和测试串在同一条追溯链上；
- 由同一份布局权威驱动路线、部署格、点击区域和渲染坐标；
- 生成资产经过登记、后处理、绑定和运行测试后才进入游戏；
- 使用确定性 headless 探针验证完整四波流程，避免“代码能加载”被误当成“游戏可通关”。

```text
用户策划
    ↓
PLAN 映射与 Canonical JSON IR
    ↓
Godot 场景、代码与生成资产
    ↓
运行探针、截图与日志证据
    ↓
traceability.json 回溯
```

## 仓库结构

```text
.
├─ project.godot              # 游戏入口
├─ scenes/                    # 主场景与实体场景
├─ scripts/                   # 玩法、服务、UI、音频与实体逻辑
├─ resources/                 # 地图、标定、资产与音频数据
├─ assets/                    # 运行时美术、音频与生成资产
├─ tests/                     # Godot headless 运行探针
├─ ir/                        # 当前游戏的 Canonical JSON IR
├─ logs/                      # 开发轨迹与验证证据
├─ docs/                      # 截图、演示、架构与开发文档
└─ gamegen-kit/               # 可复用的 AI Godot 游戏开发约束包
```

## 验证

导入资源并运行最小冒烟测试：

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/smoke.gd
```

运行完整四波策略通关探针：

```bash
godot --headless --path . --script res://tests/full_playthrough_probe.gd
```

校验当前游戏 IR：

```bash
node gamegen-kit/tools/validate-ir.mjs --kit-root gamegen-kit --ir-dir ir
```

## 当前局限

- 这仍是可玩原型，内容量、BOSS 机制和后期序列技能深度尚未达到完整游戏标准；
- 网页版需要支持 WebAssembly 与 WebGL 2.0 的现代浏览器，首次访问需要下载游戏资源；
- 当前没有 GitHub Releases 的 Windows 离线发行包；
- 自动测试能验证规则与流程，但不能取代真人对手感、可读性和难度的判断；
- 生成式美术的最终发行授权状态仍需在正式发布前完成审核。

## License

- 项目代码、配置、自动化、测试与文本说明：**MIT License**；
- 项目自制合成音频：**CC BY 4.0**；
- Noto Sans 字体：**SIL Open Font License 1.1**；
- 生成式视觉素材及包含这些素材的截图、录屏暂不包含在上述开放许可中，等待来源与再分发权复核。

完整范围、署名方式和第三方权利声明见 [LICENSES.md](LICENSES.md)。本项目为独立原型，不主张与任何第三方作品、作者或发行方存在关联或背书关系。
