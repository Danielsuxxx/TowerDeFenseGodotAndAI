# GOD 文件夹

这个文件夹用于在项目内保留《失控序列：诡秘塔防》的正文级游戏设计资料，而不只依赖 `ir/` 内的压缩映射。

当前来源：

- 原始 PDF：`E:\AI生成游戏\GenGame\诡秘之主主题游戏-塔防.pdf`
- 项目内既有实现映射：`ir/`
- 项目内既有测试与切片记录：`docs/test/`

本文件夹的职责：

- 保留项目概览、核心循环、体验目标、系统意图等 GOD 级信息
- 作为 `ir/` 的上游可读层，方便回查“为什么这么设计”
- 明确哪些内容来自原始 GOD，哪些是当前项目仍未落地的缺口

当前文件说明：

- [00_SOURCE_GOD_SUMMARY.md](C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense\docs\god\00_SOURCE_GOD_SUMMARY.md)：从原始 PDF 提取并整理出的项目级 GOD 摘要
- [01_SYSTEM_BREAKDOWN.md](C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense\docs\god\01_SYSTEM_BREAKDOWN.md)：按系统拆开的设计意图、MVP 范围、规则与参数
- [02_GOD_GAP_AUDIT.md](C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense\docs\god\02_GOD_GAP_AUDIT.md)：当前项目内 GOD 缺失与分散情况审计

维护原则：

- 不凭空新增玩法设计
- 优先忠实还原原始 GOD
- 若当前实现与原始 GOD 不一致，应在文档中明确标注，而不是静默改写
