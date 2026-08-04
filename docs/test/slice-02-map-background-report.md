# 切片 02：雾港运行时背景接入报告

> **历史记录（2026-08-04 标注）**：本文中"10 个部署格"与旧路线坐标为早期布局；当前权威为 PLAN-019/PLAN-020 确认的 15 格严格曼哈顿网格（锚点 1032,372）。背景绑定约束本身仍然有效。

## 批准来源

- 用户在 2026-07-30 的原任务中确认三张样张方向：“认可”。
- 当前任务再次确认修复 IR、资产状态与实际绑定之间的不一致。
- 风格版本：`fog-harbor-sample-r1`。

## 资产处理

- 来源：`assets/generated/style_samples/fog_harbor_map_sample.png`，5504×3072。
- 派生：居中裁切至 16:9，再使用最近邻缩放至 1280×720。
- 运行时文件：`assets/generated/runtime/fog_harbor_outer_1280x720.png`。
- SHA-256：`8D1581595430C57DCC313BB93620B6693AA38CBEC2BD922F0188F970E0C7F5BC`。

## 绑定约束

- `scripts/main.gd` 只把该图片作为背景视觉。
- 两条路线、10 个部署格、现实锚点及交互区域仍由 Gameplay/Scene IR 和代码定义。
- 水手 V2 与雾行尸样张仅作为已批准风格参考，尚不是透明运行时精灵。

## 验证

- Godot 导入日志：`logs/map-background-import-check.log`。
- Headless 启动日志：`logs/map-background-smoke.log`。
- 游戏内预览：`logs/slice-02-map-background-preview.png`。
- 观察结果：背景、路线、部署格、锚点、HUD 与手牌层级清晰，背景没有取代玩法几何。
- 上下文恢复后的 IR 校验：`logs/ir-validation-context-recovery.log`。
- 上下文恢复后的 Godot 导入、部署冒烟与主场景启动：`logs/context-recovery-import-check.log`、`logs/context-recovery-smoke.log`、`logs/context-recovery-main-headless.log`。

## 未决项

- 生成美术来源的发布许可仍需在正式发行前确认。
- 开发期中文字体的再发行许可仍未解决。
- 角色与敌人需要另行生成透明像素精灵表并重新执行受影响测试。
