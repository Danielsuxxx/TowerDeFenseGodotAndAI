# Godot 2D 塔防工程布局

```text
<project>/
├── project.godot
├── scenes/
│   ├── main.tscn
│   ├── maps/
│   ├── enemies/
│   ├── towers/
│   ├── projectiles/
│   ├── ui/
│   └── fx/
├── scripts/
│   ├── services/       # GameSession、Save/Audio 等跨场景服务
│   ├── systems/        # WaveDirector、Map/Build 等流程系统
│   └── entities/       # Enemy、Tower、Projectile 的运行态行为
├── resources/
│   ├── maps/
│   ├── waves/
│   ├── enemies/
│   ├── towers/
│   └── style/
├── assets/
│   ├── sprites/
│   ├── ui/
│   ├── audio/
│   └── generated/
├── docs/
│   ├── design/
│   ├── test/
│   ├── state/
│   └── assets/
├── tests/
└── logs/
```

## 目录规则

- `scenes/` 只存可编辑场景与节点树；资源定义不混进脚本常量。
- `resources/` 承载塔/敌人/波次/地图定义；运行时节点持有定义引用与临时状态。
- `assets/generated/` 只放带 `asset-manifest` 元数据的生成资产；没有来源/状态的文件不进正式场景。
- `docs/state/project-state.json` 记录状态机与 Godot 版本；`docs/test/` 存报告和复现信息。
- 任一功能模块必须可从 Scene IR 回溯到场景、脚本、资源、资产、测试五类产物。
