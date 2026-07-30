# Canonical JSON IR 模板

本目录是一套**仅用于结构校验**的最小 Canonical JSON IR 集合，不是游戏策划、也不授权实现具体游戏。

- 用户策划正文留在宿主会话，`plan-index.json` 仅保留 `PLAN-*` 与可辨识的会话引用。
- `gameplay-ir.json` 记录已确认的玩法对象与不变量。
- `scene-ir.json` 是 Gameplay IR 的 Godot 投影；真实项目必须锁定 Godot 4.x 小版本。
- `asset-ir.json` 与 `style-rules.json` 只规划视觉资产；玩法几何仍来自 Gameplay/Scene IR。
- `test-ir.json` 规定正常、边界、重开验证；`traceability.json` 串接审计链。

从本目录复制到实际项目的 IR 目录后，替换所有模板演示内容，并执行：

```powershell
node tools/validate-ir.mjs --kit-root . --ir-dir <实际 IR 目录>
```

未经用户确认，Codex 只可修改 IR 草案，不能修改 Godot 正式实现或资产。