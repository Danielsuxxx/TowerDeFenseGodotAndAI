# 外部资料接入流程

用于把用户提供的 Agent、Godot、MOD、访谈或脚手架资料，安全地转为 Kit 的可检索知识，而不是堆进一个大 Prompt。

## 每份资料的处理卡

```yaml
source: 文件名
kind: official_api | tutorial | example | community | interview | plan
license_or_provenance: unknown
engine_or_game_version: unknown
claims:
  - statement: "..."
    evidence_location: "章节/段落"
    confidence: high | medium | low
    destination: knowledge | workflow | contract | adapter
    verification: "运行示例 / 官方 API / 人工确认"
```

## 分流规则

- 适用于任意 2D 塔防的对象、任务、质量门 → `production core`。
- Godot 节点、场景文件、脚本写法、编辑器调试 → `Godot adapter`。
- 某具体游戏的 API、MOD 格式、资源限制、启动命令 → `game adapter`，不能混入核心。
- 访谈、逐字稿与社区经验 → `experience record`，必须标注验证状态。

## 接入完成标准

1. 不少于 3 条带来源定位的可引用规则；
2. 至少 1 条规则进入 Scene IR 或任务契约；
3. 至少 1 条规则通过 Godot 运行验证；
4. 许可证、资源出处和再分发限制被记录。
