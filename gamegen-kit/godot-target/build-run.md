# Godot 构建、运行与证据采集

## 0. 先锁定运行时

每个具体项目在其 Traceability 证据中记录：Godot 二进制绝对路径、`--version` 输出、目标 Godot 4.x 小版本、操作系统、editor/debug 可用性。Docs `b4bb59f` 来自 `latest`，未锁版本前不可把摘录当作最终运行时事实。

## 1. 静态检查

先运行：

```bash
"<GODOT_BIN>" --help
"<GODOT_BIN>" --version
node "<KIT_ROOT>/tools/validate-ir.mjs" --kit-root "<KIT_ROOT>" --ir-dir "<PROJECT_IR_DIR>"
"<GODOT_BIN>" --headless --path "<PROJECT_DIR>" --editor --quit --log-file "<PROJECT_DIR>/logs/import-check.log"
```

- `--path` 必须指向含 `project.godot` 的目录。
- 未知 CLI 参数可能静默无效，因此以目标二进制 `--help` 为证据。
- 此步骤只证明 JSON 契约和项目加载/导入无阻塞错误，不证明玩法正确。

## 2. 冒烟运行

仅在项目拥有已确认的 test scene 或启动参数时：

```bash
"<GODOT_BIN>" --headless --path "<PROJECT_DIR>" --scene "res://tests/smoke.tscn" --quit-after 300 --log-file "<PROJECT_DIR>/logs/smoke.log"
```

命令、退出码、日志路径和观察结果写入 `traceability.json.links[].evidence`。若项目或本机 Godot 不支持路径，状态为 `blocked`，不伪造通过。

## 3. 可视化/人工验证

- 以 `test-ir.json` 的 `normal_loop`、`edge_cases`、`restart_cleanup` 执行实际测试。
- 定位碰撞/导航前，先以 `--help` 核实本机是否支持对应 debug 参数。
- 把日志、截图、复现步骤、预期和实际结果写入 Traceability evidence 或项目验证记录，并关联 `PLAN-*` 和测试 ID。

## 4. 通过标准

| 阶段 | 所需证据 |
|---|---|
| `static-passed` | IR 验证器通过 + 导入/解析无阻塞错误 |
| `implemented_unverified` | 已实现但缺少运行观察 |
| `runtime-verified` | 主场景运行无 missing resource/script 错误且有日志/观察 |
| `playtest-passed` | Test IR 正常、边界、重开路径均有运行观察 |

没有可用 Godot 二进制时，只能报告“静态验证通过，运行验证未执行”。

来源：`knowledge/godot-wiki/06-cli-debug-validation.md`，其官方本地来源为 `tutorials/editor/command_line_tutorial.rst` 与 `tutorials/scripting/logging.rst`（`b4bb59f`，`latest` 快照）。