# Experience Trace 格式

经验层只记录经过实际实现/测试的事实；它不是官方规则，也不能反向污染 `knowledge/`。

```yaml
id: EXP-YYYYMMDD-short-name
kind: failure | success
engine_version: "4.x.y"
feature: tower | enemy | map | input | ui | asset | test
symptom: 用户或测试可观察到的现象
reproduction:
  - 前置
  - 操作
expected: 期望结果
actual: 实际结果
root_cause: 已验证的根因；未知则写 unknown
fix: 具体修复与影响文件
verification: 命令/场景/截图/日志位置
scope: 适用条件与不适用条件
related_rules: ["godot-rules/...#..."]
```

- 失败没有复现步骤、版本和证据，不进入经验库。
- “从未失败过”的成功模板也需最少一条运行验证证据。
- 不得把社区传言或模型猜测包装成经验结论。
