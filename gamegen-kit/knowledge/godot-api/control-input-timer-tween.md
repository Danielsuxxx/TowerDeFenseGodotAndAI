# Control、Input、Timer 与 Tween API 证据

## 用途

确认 HUD/建造菜单输入、波次/冷却计时和命中/飘字视觉反馈的 API 原子。

## 可确认事实

- `Control._gui_input(event: InputEvent)` 仅接收该控件的 GUI 事件；`accept_event()` 将 Viewport 输入标记为已处理，阻止 `_unhandled_input()` 接收。
- `Control.mouse_filter` 影响鼠标事件接收；`MOUSE_FILTER_IGNORE` 让控件及其子级不接收鼠标/触摸事件。
- 输入分发一般由 `_input(event)` 先于 GUI、`_unhandled_input(event)` 在 GUI 未处理后接收；精确分发规则见 `tutorials/inputs/inputevent.rst`。
- `Timer.wait_time` 到时发 `timeout`；`one_shot` 决定到时后是否自动停止。`start(time_sec := -1.0)` 仅在 Timer 位于 SceneTree 时有效，`stop()` 不发 timeout。
- `Node.create_tween()` 或 `SceneTree.create_tween()` 返回可用 Tween；`Tween.new()` 产生无效 Tween。Tween 不应复用，同属性多 Tween 时最后创建的优先。
- Tween 默认在节点处理后运行；`bind_node(node)` 使其随节点离树暂停、随节点释放自动停止。

## 塔防实施规则

- GUI 可消费菜单点击，世界建造输入留给 `_unhandled_input()`；所有输入结果经 Gameplay IR 的合法性和 GameSession 结算。
- 对每个 Timer 写入 wait_time 来源、one_shot、time scale 要求、timeout consumer、暂停/重开行为，避免无意重复波次或冷却。
- 每次可见反馈新建 Tween，绑定视觉节点；重开时不能遗留 Tween、飘字或特效。

## 不可假定

- 不可把 Control GUI 行为当作世界输入，或忽略 `accept_event()` 后续影响。
- 不可在 SceneTree 外 start Timer、把默认 Timer 当 one-shot，或用 `Tween.new()`。
- 不可认为 Tween 自动替代游戏规则或状态结算。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照，使用前与锁定运行时版本复核。
- 本地来源：`classes/class_control.rst`、`class_timer.rst`、`class_tween.rst`、`tutorials/inputs/inputevent.rst`。