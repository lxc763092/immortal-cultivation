# 凡人修仙传：掌天瓶

融合《凡人修仙传》×《不死传说》×《灵笼》的 2D 修仙 RPG（Godot 4）。

## 引擎
- **Godot 4.7.2**，渲染器 `gl_compatibility`（低配设备/NAS 软渲染可跑）
- 语言：GDScript 4

## 快速开始
```bash
# 导入资源
godot --headless --path . --import
# 跑冒烟测试（37 项）
godot --headless --path . tests/SmokeTest.tscn
# 静态检查
python3 tools/godot4_lint.py .
# 验证 + 部署到 NAS
NAS_PASS=*** ./tools/deploy_nas.sh
```

## 目录
```
scenes/    menus/ overworld/ ui/       场景
scripts/   autoload/ systems/ ui/      脚本
data/      encounters/npcs/economy     JSON 内容
assets/    sprites/ ui/ audio/         资源
tests/     SmokeTest                  冒烟测试
tools/     lint + deploy + simulator  工具
design/    设计方案与部署方案          文档
```

## 状态
| 里程碑 | 状态 |
|---|---|
| M0 能跑（零脚本错误、主菜单可见） | ✅ |
| M1 能进（新游戏→主世界→移动） | ✅ 待手动确认 |
| M2 能玩（奇遇→战斗→背包→存档） | ✅ 自动化覆盖 |
| M3 能看（正式美术 + UI 主题 + 音频） | ⬜ |
| M4 能装（Android APK） | ✅ v0.1.0 已出包并发布 |

## 安装包
- Release: https://github.com/lxc763092/immortal-cultivation/releases/tag/v0.1.0
- CI 每次 push 也会产出 `xiuxian-debug-apk` artifact
- 导出命令：`godot --headless --path . --export-debug "Android" build/xiuxian-debug.apk`

## 主角
**李仲玄** — 双修互斥体系（灵力 / 血能），道德系统影响结局。
