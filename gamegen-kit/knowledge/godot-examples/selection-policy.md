# 示例层选择与使用规则

示例层提供范式，不提供未核验的事实。每份示例摘要都必须记录：来源 URL、许可证、Godot 版本、提取日期、展示的技术点、可复用片段范围、不可迁移假设。

## 官方优先候选

| 场景 | 官方证据入口 | 可提取范式 |
|---|---|---|
| 格子寻路 | `classes/class_astargrid2d.rst` 中链接的 `Grid-based Navigation with AStarGrid2D Demo` | region/cell_size/update 与路径查询的最小结构 |
| TileMap | `classes/class_tilemaplayer.rst` 中的 2D TileMap / Dynamic TileMap Layers demos | TileMapLayer 与 TileSet/多层组织 |
| 2D 输入/界面 | Godot 官方 2D demos 与 `tutorials/inputs/inputevent.rst` | GUI 优先、玩法输入兜底 |

## 禁止直接搬运

- 不复制整份第三方项目或未知许可证的资产。
- 不把旧版 Godot 3.x 示例当作 Godot 4 API 事实。
- 不把一个示例的对象命名、路径方案、数值或资源尺寸直接固化到规则层。

## 摘要模板

```yaml
source_url: ""
license: ""
engine_version: ""
fetched_at: ""
technique: ""
reusable_pattern: ""
non_portable_assumptions: []
validation: ""
```
