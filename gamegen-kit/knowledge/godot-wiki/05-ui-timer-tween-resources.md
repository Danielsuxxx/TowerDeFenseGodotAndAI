# UI、计时、补间与资源实例化

## 用途

用于 HUD、建造菜单、暂停、波次计时、冷却、反馈特效及运行时资源实例化。

## 可确认事实

- 节点进入树时 `_enter_tree()` 为父到子，`_ready()` 为子到父；`_ready()` 默认一生一次且子节点已就绪。`queue_free()` 在当前帧后删除，父节点释放会递归释放子节点。
- `Control._gui_input()` 按 z-order、边界、焦点和 `mouse_filter` 过滤；`accept_event()` 阻止未处理输入。`MOUSE_FILTER_IGNORE` 可让装饰穿透输入。
- `Timer` 到 `wait_time` 发 `timeout`；进入 SceneTree 后可 `start()`，在树外 start 会失败。默认循环，`one_shot=true` 才停止；`stop()` 不发 timeout。极短等待受帧率影响。
- Tween 必须经 `SceneTree.create_tween()` 或 `Node.create_tween()` 创建，`Tween.new()` 无效；Tween 不应复用，同一属性的后创建 Tween 优先。绑定节点可在节点释放时自动 kill。
- `PackedScene.instantiate()` 只生成节点树，随后必须 `add_child()` 才进入场景树。
- `ResourceLoader` 只读已导入资源；纯文本用 `FileAccess`。`load()` 默认缓存，建议显式 `res://` 路径。

## 塔防实施规则

- 波次、冷却、Buff 使用 `Timer` 前，先把时间尺度、是否 one-shot、超时 consumer 和取消条件写进 Gameplay/Scene IR。
- 飘字、枪口/命中特效用 owner 创建的 Tween；节点销毁时应自动结束或显式 kill，避免重开残留。
- 所有动态敌人、投射物、特效声明 PackedScene、容器、初始化来源；重开时清空容器并用 Test IR 验证。
- HUD 是观察者，不是金币、生命、波次的写入者；只读 `GameSession` 的确定状态或事件。

## 不可假定

- 不可在树外启动 Timer，或把默认 Timer 视为 one-shot。
- 不可直接 `Tween.new()` 或复用已完成 Tween。
- 不可把 `instantiate()` 当作已加入 SceneTree，或用 ResourceLoader 加载未导入的任意文本。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照与目标引擎版本可能不同。
- 本地来源：`classes/class_node.rst`、`class_control.rst`、`class_timer.rst`、`class_tween.rst`、`class_packedscene.rst`、`class_resourceloader.rst`、`tutorials/scripting/scene_tree.rst`。
- 精确 API 使用再查：`knowledge/godot-api/node-packedscene-resource.md`、`knowledge/godot-api/control-input-timer-tween.md`。