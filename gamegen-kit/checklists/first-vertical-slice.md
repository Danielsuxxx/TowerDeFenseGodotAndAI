# 塔防切片质量门

> 本清单仅在用户已确认相关 Canonical JSON IR 后用于具体游戏验证；它不定义或补写用户策划内容。

## 策划、IR 与证据一致性

- [ ] 每个已实现对象、数值、规则都能反向追溯 `PLAN-*` 与会话 `source_ref`。
- [ ] `plan-index.json`、Gameplay / Scene / Asset / Test IR、Traceability 一致；不存在未标记的 `DESIGN_CONFLICT`。
- [ ] 未定义内容标 `UNRESOLVED`，缺 Godot 原子 API 证据标 `NEEDS_API_CHECK`。
- [ ] `GameSession` 唯一写金币、生命、波次；BuildSlot 同时最多一塔。
- [ ] 敌人死亡和抵达核心互斥且幂等；波次结束满足停止生成且场上敌人清空。
- [ ] 每项运行时实例具有 PackedScene、运行时容器、初始化来源；每个领域事件有 emitter、consumer、effect。
- [ ] 路径策略已固定为 Scene IR 允许项；`navigation_agent` 明示 Experimental 风险。

## 运行主线

- [ ] 干净启动路径、HUD 可观察项和本轮确认范围存在。
- [ ] Test IR 的建塔、开波、敌人移动、攻击或漏怪、波次结算均有运行证据。
- [ ] 每个射程/命中/终点区域声明 layer、mask、monitoring 并有观察结果。
- [ ] 图像资源只按 Asset IR/Scene IR 绑定，未从图片推断 gameplay geometry。

## 边界与重开

- [ ] Test IR 覆盖金币不足、非法/占用格、失效目标、基地受击。
- [ ] 重开清理运行时敌人/投射物、重置会话、保持 HUD 一致。
- [ ] 无运行期节点泄漏到静态地图层；无残留事件、Tween 或碰撞。

## 交付证据

- [ ] `node tools/validate-ir.mjs --kit-root . --ir-dir <IR目录>` 已通过。
- [ ] 记录 Godot 二进制版本、命令、退出码、日志/截图路径与实际观察。
- [ ] 没有运行证据时标记 `implemented_unverified` 或 `blocked`，不以构建通过替代玩法通过。
- [ ] 外部资源记录 provenance、许可证、style revision、尺寸和占位回退。