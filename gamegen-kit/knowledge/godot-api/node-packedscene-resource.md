# Node、PackedScene 与 ResourceLoader API 证据

## 用途

确认运行时场景实例化、容器挂载、生命周期、资源加载和清理的 API 原子。

## 可确认事实

- `Node._enter_tree()` 在节点进入树时调用，顺序父→子；`Node._ready()` 在子节点就绪后调用，顺序子→父，默认仅一次；`_exit_tree()` 为子→父。
- `Node.add_child(node, force_readable_name := false, internal := INTERNAL_MODE_DISABLED)` 将子节点添加到当前节点；动态子节点通常需要 owner 才能保存进 PackedScene。
- `Node.queue_free()` 把删除排到当前帧后；释放父节点递归释放所有子节点。`Node.create_tween()` 创建绑定该节点的 Tween。
- `PackedScene.instantiate(edit_state := GEN_EDIT_STATE_DISABLED) -> Node` 实例化场景树并向根节点发送 `NOTIFICATION_SCENE_INSTANTIATED`；实例仍需 `add_child()` 进入 SceneTree。
- `ResourceLoader.load(path, type_hint := "", cache_mode := CACHE_MODE_REUSE) -> Resource` 只加载已导入资源，默认复用缓存。相对 path 自动视为 `res://`，但显式 `res://` 更安全。
- `ResourceLoader.load_threaded_request()` 启动线程加载；`load_threaded_get_status()` 查询状态；`load_threaded_get()` 在未完成时会阻塞。

## 塔防实施规则

- 每个动态对象在 Scene IR 指定 PackedScene、目标 runtime container 和 Gameplay IR 初始化来源；`instantiate()` 后显式 `add_child()`。
- 运行时敌人、投射物与特效容器在重开时统一清理，优先 `queue_free()`，并由 Test IR 验证清空与 HUD 一致。
- `.tscn`、纹理等导入资源可用 ResourceLoader；JSON/日志等非导入文本不使用 ResourceLoader。
- 资源路径、缓存和线程加载策略均须有真实项目需求与官方证据，不能按记忆发明参数。

## 不可假定

- 不可假定 `instantiate()` 会自动加入场景树。
- 不可在 `_ready()` 前依赖所有子节点已准备好。
- 不可用 ResourceLoader 读取未导入的任意文件，或将 `load_threaded_get()` 当作无阻塞调用。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；来源 `latest`，实际目标 Godot 4.x 小版本需复核。
- 本地来源：`classes/class_node.rst`、`classes/class_packedscene.rst`、`classes/class_resourceloader.rst`、`tutorials/scripting/scene_tree.rst`。
- 这是类参考原子摘录，不替代目标版本的完整 API 文档。