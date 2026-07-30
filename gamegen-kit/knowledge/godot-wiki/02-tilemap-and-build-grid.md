# TileMapLayer 与建造格

## 用途

用于把已确认的地图、可建格、禁建区与点击坐标转换规则投影到 Godot 2D，而不从背景图推断玩法几何。

## 可确认事实

- `TileMapLayer` 是单层 2D tilemap；旧 `TileMap` 已废弃，多层应使用多个 `TileMapLayer`。
- 每层使用 `TileSet`，其中可含纹理、碰撞和其他 tile 行为；多个层可复用外部 `TileSet`。
- cell/属性更改会批量延迟至帧末；`update_internals()` 能强制更新但计算昂贵，应极少使用。
- `local_to_map()` 将**本地**位置转为 `Vector2i` 格坐标；全局输入要先 `to_local()`。`map_to_local()` 返回 tile 中心的本地坐标，视觉 texture origin 不在其计算内。
- 序列化格坐标是 16 位有符号范围；超界保存会回绕。
- `set_cell()` 的无效 source/atlas/alternative 标识会擦除 cell。半偏移格布局不能用简单 offset 推导 pattern，应使用 `map_pattern()`。
- 内建导航有局限；官方建议完成地图后烘焙为 `NavigationRegion2D` / NavigationServer 导航网格，且不要在同一导航地图叠放 2D navigation mesh。

## 塔防实施规则

- BuildSlot、路径、禁建区、碰撞和终点范围先来自 Gameplay/Scene IR，TileMapLayer 仅承载该技术投影和视觉/碰撞资源。
- 输入转换链固定写为 `global click → board.to_local() → tilemap.local_to_map()`，并将 board/tilemap 的节点路径写入 Scene IR。
- `BuildSlot` 同时最多一座塔；点击只提出请求，`GameSession` 负责金币、生命、波次权威写入与建造结果。
- 动态改 tile 后，仅在可证明需要立即读取物理/导航结果时使用 `update_internals()`；将性能风险记录在验证项。

## 不可假定

- 不可从背景、地表或生成图片识别出可建格、路线或碰撞。
- 不可假定 `map_to_local()` 等于贴图视觉锚点。
- 不可假定旧 `TileMap` 写法、单层多层行为或立即更新语义仍适用。

## 来源

- Godot Docs repository: `https://github.com/godotengine/godot-docs`
- Revision: `b4bb59f`；`latest` 快照并非锁定运行时版本。
- 本地来源：`classes/class_tilemaplayer.rst`、`tutorials/2d/using_tilemaps.rst`。
- 精确 API 使用再查：`knowledge/godot-api/tilemaplayer-astargrid.md`。