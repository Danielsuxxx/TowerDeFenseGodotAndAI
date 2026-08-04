# 2026-08-04 实施记录：从灰盒到"看得见的可玩游戏"

## 当前可玩状态（一句话）

在编辑器里按 F5 即可运行完整对局：15 格曼哈顿网格棋盘、北南双路汇合路径、五张九序手牌、部署/升序/卖出/镇压全操作、四波敌潮、胜负结算与重开。首个真实角色（水手）已用生成精灵表渲染在格子上，其余单位仍为占位色块。

## 今晚关键改动（按时间序）

| 改动 | 影响范围 | 验证 |
|---|---|---|
| 路径状态探针 route_state_report_probe | tests/ 新增 | 双路逐航点一致，到锚点 |
| 交战几何重校准（CHANGE-2026-028） | transcendent_unit.gd：射程/朝向容差从 78px 遗物改为 TILE_SIZE 派生 | tactical_feel 四部署对照实验出梯度 |
| 严格曼哈顿路径（CHANGE-2026-029） | battlefield_layout + calibration + asset metadata + gameplay-ir；SLOT-09/12/16 并入路径，18→15 格 | grid_route 新增曼哈顿断言；全回归绿 |
| 失控 UI 路径修复 | main.gd promote 分支改用事先保存的 slot_id | 新增 madness_action_probe 走真实点击路径 |
| 渲染层射程预览同步 | battlefield_renderer.gd 两处 78px→TILE_SIZE | smoke |
| 水手精灵表生成与接入 | WeGame gemini-3-pro-image-preview 出图 → 抠白底 → 切 8×4@96px → UnitSpriteLibrary → transcendent_unit 精灵渲染分支 | sailor_sprite_probe + 实机截图 |
| Tile 级棋盘元数据导出 | board_metadata_probe → work/board-metadata/board-latest.json | 回读校验 40 格 |
| 实机截图管线 | main.gd 加 CODEX_DEMO_BOARD=1 演示部署钩子 + 既有启动自动截图 | latest.png（本记录附图证据） |

## 遇到的卡点与解法

1. **生图内网地址 302 跳 SSO**：内网 llm-api-na.wegame.woa.com 本机不可用；改用外网 llm-api-na.wegame.com.cn/chat/completions（无 /v1）。
2. **大响应 300s 超时截断**：base64 图 ~5MB，分片慢；超时提到 570s 后完整拿到。
3. **失控 bug 测试假象**：既有探针绕过 UI handler 传字面量，绿灯但玩家路径是坏的；教训——关键操作必须有一条走真实 UI 路径的探针。
4. **surface_bias_probe 陈旧**：把高地单位摆地面格期望加成；重定向到真高地格。
5. **环境 safe-delete 故障**：rm/Remove-Item/os.remove 均被拦，work/ 下留有 _append_evidence*.py 临时文件待手动清理。

## 仍需决策的风险

- **美术许可**：生成图发布许可全部 UNRESOLVED，正式发行前必须审。
- **数值平衡（M1 未收口）**：victory_probe 仍用调低敌血跑；默认数值下四波通关性未验证，计划文件在 ~/.workbuddy/plans/quantum-thunder-tesla.md。
- **棋盘节点化**：用户期望编辑器里可见可点的棋盘（TileMap/节点化），当前是代码绘制；是否做这次中重构待拍板。
- **质量门分层**：binding-sync 等重校验建议降级为警告（待用户确认后改 kit）。

## 当晚追加：棋盘瓦片化 + 首张地形图集（提交 79cd2b9）

- `World/TileBoard`（TileMapLayer）由 `@tool TileBoardPainter` 按 BattlefieldLayout 权威刷写，编辑器与运行时同一代码路径——**编辑器里现在能看到整张棋盘**。
- 地形图集走"大图→切割"管线：WeGame gemini 按 `resources/assets/atlas-map.v1.json` 的 8×4 语义契约生成，切片脚本 `work/wegame-imagegen/slice_atlas.py`（含网格线内缩修正与装饰格抠白）。
- 覆盖层分层修复：路径箭头/格位徽章/锚点/选中态移到 `BattlefieldRenderer` 覆盖节点（瓦片层之上、单位层之下）；修掉覆盖层遮挡瓦片的 grow 填充、第三处 78px 遗物、旧单位占位符与精灵双重绘制。
- 已知瑕疵：slot 底座格内部被 AI 画成了"棋盘格"图案（模型对透明底的误解），下一版图集提示词需写明"底座为全幅填充，禁止棋盘格背景"。
- 复用入口：语义契约 atlas-map.v1.json + 图集请求 _atlas_req.json + slice_atlas.py，下一张图集（敌人/装饰/特效）照此办理。

## 证据与复用入口

- 实机截图：work/runtime-captures/latest.png（CODEX_DEMO_BOARD=1 可复现）
- 精灵表：assets/generated/runtime/units/sailor_battlefield_sheet.png（8×4，96px，透明）
- 生图/切图脚本：work/wegame-imagegen/_sailor_req.json、process_sheet.py
- Git 基线：d58eeaf（main，已推 GitHub Danielsuxxx/GameGenDevKit）
