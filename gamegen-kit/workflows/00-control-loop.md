# Canonical IR 生产控制循环

## 阶段 0：读取与映射

输入来自宿主会话直接注入的完整用户策划、目标 Godot 版本、已有工程与本轮范围。策划保持只读，不建立 `game-design.yaml` 或任何正文副本。

输出：相关 `plan-index.json` 的 `PLAN-*` 映射、非目标、风险与问题。信息不足时标 `UNRESOLVED`，不自行补写玩法。

## 阶段 1：IR 草案与确认

1. 读取相关 Gameplay / Scene / Asset / Test / Traceability IR。
2. 按任务路由读取最小 Godot wiki/API 证据；缺证据标 `NEEDS_API_CHECK`。
3. 更新 Canonical JSON IR 草案：玩法、技术投影、资产、测试、审计链。
4. 标记策划与既有 IR 的 `DESIGN_CONFLICT`。
5. 输出影响文件、验证计划与回滚点，等待用户确认。

确认前禁止创建或修改正式 `.tscn`、`.gd`、`.tres`、资源绑定、正式资产。

## 阶段 2：确认后实现（代码-美术交织子循环）

确认后不再把美术放到最后。代码与美术按需交织，每个功能点走以下子循环直到该功能可运行：

```
┌─ 2a 代码实现 ──────────────────────────────────────────┐
│  按已确认 IR 实现本轮范围的 .gd/.tscn 逻辑              │
│  每个运行时对象满足 Scene IR 的 PackedScene/容器/来源   │
└────────────────────┬───────────────────────────────────┘
                     │ 缺视觉资产？
                     ▼
┌─ 2b 资产请求（asset_request）──────────────────────────┐
│  在 asset-ir.json 新增 generation_status=planned 条目   │
│  填写 source_refs/type/role/dimensions/layer 等规格     │
│  设置 requested_by_task 指向当前任务类型                │
│  工程 .tscn/.gd 先引用 placeholder_policy 的占位资源    │
│  在 scene-ir.asset_bindings 登记占位绑定                 │
│  输出 brief 交给宿主环境生成（不自行调用生图）          │
└────────────────────┬───────────────────────────────────┘
                     │ 继续写代码（用 placeholder 跑通）
                     ▼
┌─ 2c 资产回填（asset_fillback）─────────────────────────┐
│  宿主环境产出资产文件后：                               │
│  更新 asset generation_status: generated→accepted       │
│  填写 replaces_placeholder（替换了哪个占位）             │
│  填写 fillback_binding（绑到哪个 scene-ir 条目）        │
│  替换 scene-ir.asset_bindings 中的占位为真实 expected_path │
│  替换 .tscn/.gd 中的 placeholder 引用为真实 res:// 路径 │
│  重跑受影响的 Test IR 正常/边界路径，记录证据            │
└────────────────────┬───────────────────────────────────┘
                     │ 该功能可运行？
                     ▼
              进入下一个功能点的 2a
```

一次只实现一个确认范围。美术前置规划链（策划情绪→风格→asset-ir 规划）仍适用于可在实现前批量确认的场景视觉；交织子循环适用于实现期按需发现的 sprite/fx/ui 资产。两类共用同一 asset-ir.json 和同一套 generation_status 状态机。

## 阶段 3：验证

1. 执行 `node tools/validate-ir.mjs --kit-root . --ir-dir <IR目录>`。
2. 对锁定版本 Godot 二进制使用已验证 CLI 参数做静态/导入检查。
3. 按 Test IR 运行正常、边界、重开路径，记录日志、截图或人工观察。
4. 无运行证据时状态只能为 `implemented_unverified` 或 `blocked`。

## 阶段 4：复盘与沉淀

记录失败症状、根因、修复、适用版本、相关 `PLAN-*`、IR/工程文件与复现步骤。可复用的官方事实回到证据层；只属于某游戏的结果保留在项目 Traceability/经验记录中。