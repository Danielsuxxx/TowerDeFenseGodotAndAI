# 用户提供资料登记与接入规程

> 状态：**待接入**。本会话对下列 `E:/AI生成游戏/MOD/` 文件不可访问；当前 Kit 不声称已吸收其中事实或规则。

| 来源 | 建议归类 | 接入产物 | 状态 |
|---|---|---|---|
| `Game Generation Agent.txt` | Agent 工作流 | 生成职责、输出契约、失败回退 | 待读取 |
| `Game Planning Agent.txt` | Agent 工作流 | 规划步骤、需求模板、任务分解 | 待读取 |
| `Godot Docs 完整目录树.txt` | 官方文档索引 | API 查询索引 | 待读取 |
| `Godot Docs目录读取结论.txt` | 文档导航结论 | 查询梯补充 | 待读取 |
| `godot-scene-ir-official-evidence.md` | Scene IR 证据 | Scene IR 约束与证据链接 | 待读取 |
| `imagegen-skill-overview.md` | 资源生成 | 美术请求与来源标记规范 | 待读取 |
| `MindustryMOD.txt` | 游戏适配/案例 | 适配边界、社区规则 | 待读取 |
| `Note_AiUgcMod.txt` | UGC/MOD 研究 | 风险、版权、分发约束 | 待读取 |
| `全集_逐字稿.txt` | 访谈/原始材料 | `guides/tower-defense-methodology.md`（15 章方法论 + 迁移红线 + 反模式 + 切片路线） | **已接入** |
| `塔防游戏生成脚手架.txt` | 塔防脚手架 | 领域模型、任务和示例 | 待读取 |
| `游戏Agent三阶段工作展望_结构化汇报.json` | 产品路线图 | 阶段门、指标与待办 | 待读取 |

## 接入动作

1. 先逐份摘要：目标、适用范围、关键规则、版本、证据强度。
2. 映射到 `production core`（可移植）或 `game adapter`（特定游戏/工具）。
3. 把稳定规则写入对应 `knowledge/`、`workflows/` 或 `contracts/`；引用保留来源文件名和段落位置。
4. 从资料中提取的示例必须成为可执行垂直切片或标记为“未验证示例”。
5. 涉及第三方素材、游戏 MOD、社区代码时记录许可证、作者署名、再分发限制。

## 不可省略的验收

资料被接入后，至少应完成：一份带来源定位的规则表、一个由资料驱动的 Scene IR、一个运行验证报告。 
