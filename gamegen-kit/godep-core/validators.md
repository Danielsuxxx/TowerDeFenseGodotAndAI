# Canonical IR 与塔防校验规则

## 自动校验

执行：

```powershell
node tools/validate-ir.mjs --kit-root . --ir-dir <IR目录>
```

无第三方依赖验证器检查：

1. contracts、Canonical 模板、rules 与 `task-routing.json` 可解析；
2. 计划、玩法、场景、资产、测试、追溯六类 IR 文件和核心字段存在；
3. `plan-index.source.mode` 为 `direct_session_injection` 且 immutable；
4. 每个 `source_refs` / `plan_refs` 非空并引用已有 `PLAN-*`；
5. 每个塔和敌人 Gameplay 对象有 scene/script/resource/not_applicable 映射；
6. 每个运行时实例有 PackedScene、有效目标容器和初始化来源；
7. Scene IR 资产绑定存在于 Asset IR，placeholder 策略有有效 fallback；
8. Test IR 含正常（建塔、开波、移动、攻击/漏怪、结算）、边界、重开路径；
9. Traceability 中的 PLAN、玩法、场景、资产、测试 ID 可交叉解析；
10. 无 PLAN 的实现/Kit 工件保留明确技术原因。

## 必须人工/运行验证

- 用锁定 Godot 二进制 `--help` 核对 CLI，再做导入/headless/运行命令；
- 验证 GameSession 权威写入、BuildSlot 单塔、死亡/抵达互斥幂等、波次结束条件；
- 验证 Area2D layer/mask/monitoring 和失效目标处理；
- 验证重开时容器、事件、碰撞、Tween 和 HUD 状态没有残留；
- 验证资产尺寸、透明底、来源、style revision 和统一 placeholder；
- **交织完整性**：asset 的 `replaces_placeholder` 指向的占位资产必须存在；scene-ir.asset_bindings 引用 `generation_status` 为 `planned`/`blocked` 的资产时报警（说明该绑定仍在占位态，非最终资源）。

静态通过或构建通过不能替代上述验证。没有可用 Godot 二进制时，报告"静态验证通过，运行验证未执行"。