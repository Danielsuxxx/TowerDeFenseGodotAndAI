# 场景、信号与输入

## 用途

用于组织可实例化场景、连接领域事件，以及把建造、选中、暂停等输入交给正确的世界或 UI 消费者。

## 可确认事实

- 信号是节点在事件发生时发出的消息，其他节点连接后接收回调；Godot 4 的 `Signal` 是一等类型，可用 `emitter.some_signal.connect(callback)` 连接。
- 自定义信号用 `signal name` 声明、用 `.emit()` 发出；参数正确性仍由实现负责。
- 事件从根 `Window` / `Viewport` 分发，顺序包含 `_input()`、`Control._gui_input()`、`_shortcut_input()`、`_unhandled_key_input()`、`_unhandled_input()`，之后才可能发生物理对象拾取。
- `Viewport.set_input_as_handled()` 会阻断后续分发。一般游戏玩法建议使用 `_unhandled_input()`，使 GUI 有优先处理机会。
- `_input()` 与 `_unhandled_input()` 使用反向深度优先顺序；`Control._gui_input()` 则按鼠标位置、焦点、`mouse_filter` 路由。

## 塔防实施规则

- 域事件由明确 emitter 发出、明确 consumer 消费；在 `scene-ir.json.events` 写明 effect，不能让 HUD、敌人、经济系统互相隐式写状态。
- 建造格世界交互优先在 `_unhandled_input()` 处理；建造菜单与 HUD 在 `Control._gui_input()` 处理并消费事件。
- 动态实例的信号应在代码中连接；连接本身要被列入 Scene IR 的事件流与测试可观察项。
- UI 覆盖层使用合适 `mouse_filter`，防止误吞世界点击或让装饰误拦截按钮。

## 不可假定

- 不可假定信号连接、输入先后或 GUI 冒泡细节与模型记忆相同。
- 不可将“收到一次输入”视为“建造成功”；是否合法、金币与 BuildSlot 状态必须由 Gameplay IR 定义并经 `GameSession` 结算。
- 不可将教程中的范例当作任何类的完整 API 签名。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；来源是 `latest` 快照，可能与目标运行时 4.x 小版本不同，实施前锁定引擎版本。
- 本地来源：`getting_started/step_by_step/signals.rst`、`tutorials/inputs/inputevent.rst`、`tutorials/scripting/overridable_functions.rst`、`classes/class_node.rst`。
- 精确 API 使用再查：`knowledge/godot-api/node-packedscene-resource.md`、`knowledge/godot-api/control-input-timer-tween.md`。