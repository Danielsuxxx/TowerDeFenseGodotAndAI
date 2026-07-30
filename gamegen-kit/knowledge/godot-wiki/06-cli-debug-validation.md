# CLI、调试与验证

## 用途

用于 Godot 项目的静态/导入/headless 运行验证、日志保留和证据记录；它不把一次构建通过误报为玩法通过。

## 可确认事实

- Godot 不会警告未知 CLI 参数；自动化前用目标二进制 `--help` 确认参数。
- `--path <directory>` 需要指向包含 `project.godot` 的项目目录。`--` 或 `++` 后参数不由引擎解析，可由 `OS.get_cmdline_user_args()` 读取。
- `--headless` 等价于 headless display 与 Dummy audio，适用于服务器与脚本；无 GPU 环境导出时必需。
- `--log-file <file>` 将输出/错误写入指定文件；相对路径以项目目录为基准。`--quiet` 静默 stdout，错误仍显示；`--verbose` 增加输出。
- 默认文件日志在 `user://logs/godot.log`，按会话轮换；release stdout 可能延迟 flush，而 stderr 错误/警告会及时 flush。
- 对 export，preset 名称必须精确匹配 `export_presets.cfg`；相对输出路径基准是 `project.godot` 所在目录。

## 塔防实施规则

- 先运行 `node tools/validate-ir.mjs --kit-root . --ir-dir <ir目录>`，再做 Godot 导入或运行检查。
- 把目标 Godot 二进制绝对路径、版本、命令、退出码、日志文件与可观察结果写入 `traceability.json` 的 evidence。
- 运行测试按 Test IR 覆盖建塔、开波、移动、攻击/漏怪、结算，边界与重开；无运行证据时只能是 `implemented_unverified` 或 `blocked`。
- 没有可用 Godot 二进制时，报告“静态验证通过，运行验证未执行”。

## 不可假定

- 不可拼错或发明 CLI 参数，未知参数可能静默无效。
- 不可将 `--headless` 成功、导入成功或构建成功等同于玩法通过。
- 不可依赖官方预编译二进制取得带符号的 C++ 崩溃回溯。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照，目标二进制的 `--help` 才是实际参数证据。
- 本地来源：`tutorials/editor/command_line_tutorial.rst`、`tutorials/scripting/logging.rst`。
- 精确运行命令随锁定引擎版本复核。