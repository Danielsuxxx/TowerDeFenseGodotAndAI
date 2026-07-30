# 图像生成 Brief 模板

> Codex 仅填写本 brief；宿主环境负责实际生图。未经用户确认的风格规则，不得提交正式生成或资源绑定。

## 0. 资格门

- 策划来源：`PLAN-*` 与会话 `source_ref`
- `style-rules.json` revision：`<style_revision>`
- moodboard 状态：`draft | approved`
- 资产 ID：`ASSET-*`
- 资产类型：`scene_visual | sprite | ui | fx | placeholder`
- 生成资格：`planned | brief_ready`；若不是已确认风格，停止并标 `UNRESOLVED`。

## 1. 忠实的文字定调

仅转述策划已定义的世界观、战斗情绪和画面可读性要求：

```text
<来自 PLAN-* 的简短转述；禁止添加角色、单位、地形、时代或美术流派>
```

## 2. 构图与输出规格

| 字段 | 值 |
|---|---|
| 目标路径 | `<asset-ir.assets[].expected_path>` |
| 尺寸 | `<width> × <height>` |
| 透明背景 | `<true/false>` |
| 状态 | `<default/idle/hit/...>` |
| 渲染层 | `<background/terrain/unit/fx/ui/...>` |
| 依赖 | `<asset IDs>` |
| 风格 revision | `<style_revision>` |

## 3. 生成描述

```text
[主体和用途]；[已确认文字定调]；[style rules 的透视、光照、线条、纹理、色彩规则]；[构图与留白]；[输出规格]。
```

## 4. 负面约束

- 不添加策划未定义的塔、敌人、武器、建筑、标志、文本或数值。
- 不在图中编码敌人路线、建造格、禁建区、碰撞、导航或终点范围。
- 不偏离 `<style_revision>`；不要未经批准改变画幅、视角、主色或渲染媒介。
- 不使用无法确认许可证来源的参考图或第三方 IP 元素。

## 5. 返回与验收元数据

```json
{
  "asset_id": "ASSET-...",
  "expected_path": "res://...",
  "actual_path": "res://...",
  "dimensions": {"width": 0, "height": 0},
  "transparent_background_verified": false,
  "style_revision": "...",
  "generation_status": "generated",
  "provenance": {"origin": "host image generation", "license_status": "UNRESOLVED", "brief_path": "prompts/image-generation-brief.md"},
  "acceptance": "pending"
}
```

通过尺寸、透明底、风格、来源和 Scene IR 绑定检查后，才可更新为 `accepted`。