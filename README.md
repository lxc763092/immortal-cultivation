# 凡人修仙传：掌天瓶

融合《凡人修仙传》×《不死传说》×《灵笼》的 2D 修仙 RPG 原型。
Godot 4.7.2 · GDScript 4 · 面向 Android / 桌面

> **状态：早期原型，暂停开发。**
> 能跑、能移动、能对话、能打一场战斗、能存档、能导出 APK；
> 但美术是程序化生成 + CC0 拼接，内容量约为一款完整游戏的 1%，谈不上"好玩"。
> 开发过程与失败记录见 [CHANGELOG.md](CHANGELOG.md)。

![主世界](assets/docs/screenshot_world.png)

![战斗](assets/docs/screenshot_battle.png)

## 现在能玩到什么

| 能做 | 说明 |
|---|---|
| 主菜单 → 主世界 | 开始新游戏 / 读取存档 / 退出 |
| 移动 | WASD / 方向键，四向行走动画，摄像机跟随 |
| 交互 | 靠近 NPC 出现提示，按 **E** 对话（5 个 NPC，好感度 + 交易 + 切磋） |
| 战斗 | 按 **F** 触发，挥击 / 灵力 / 血能 / 逃跑，气血灵力结算 |
| 奇遇 | 走动随机触发（10 个事件），多分支选项与结算 |
| 背包 / 炼丹 | 15 种物品、4 种丹方、品质随机（暂无界面） |
| 存档 | ESC 保存，版本迁移（v1→v2） |

## 现在不能玩到什么

- 没有背包界面、炼丹界面、任务界面 —— 系统在代码里，玩家点不到
- 只有 1 张地图、2 个 NPC、1 种敌人
- 没有战斗反馈（顿帧 / 闪白 / 飘字 / 震屏），打击感为零
- 美术风格不统一（CC0 主角 + 程序化 NPC），头身比不一致
- 没有正式关卡设计、没有剧情演出、没有音乐设计

## 快速开始

```bash
godot --headless --path . --import                       # 首次导入
godot --headless --path . tests/SmokeTest.tscn            # 冒烟测试（期望 SMOKE_PASS）
godot --headless --path . tests/LayoutCheck.tscn          # 布局体检（期望 LAYOUT_PASS）
python3 tools/godot4_lint.py .                            # 静态检查
NAS_PASS=*** ./tools/deploy_nas.sh                        # 本地验证 + 部署 NAS
godot --headless --path . --export-debug "Android" build/xiuxian-debug.apk
```

截图（需 X11 / xvfb）：

```bash
xvfb-run -a godot --path . --script tools/shot.gd -- scenes/overworld/Overworld.tscn out.png 30
xvfb-run -a godot --path . --script tools/shot.gd -- scenes/overworld/Overworld.tscn out.png 30 battle
```

## 目录

```
scenes/    menus/ overworld/ ui/       场景（format 3）
scripts/   autoload/ core/ ui/         GDScript 4
data/      encounters/npcs/economy     JSON 内容（改数据即改玩法）
assets/    sprites/ ui/ audio/ fonts/  美术、UI、音频、字体
tests/     SmokeTest / LayoutCheck     自动化验收
tools/     gen_art / godot4_lint / deploy_nas / shot / simulator
design/    两份竞品拆解报告 + 开发方案 + 资源清单
CHANGELOG.md                           开发日志（含失败记录）
```

## 技术约束

- **引擎锁死 Godot 4.7.2**，`gl_compatibility`（低配与软渲染可跑）
- 禁止 Godot 3 写法（`File.new` / `yield` / `Pool*Array` / `rect_min_size` / `KinematicBody2D`），CI 拦截
- 内容一律走 `data/*.json`，不在脚本里硬编码
- CI 为**真验证**：导入 → 冒烟 → 布局 → 日志断言 → Android 导出，不是只列文件

## 美术与授权

- 主角：OpenGameArt **CC0**（Screaming Brain Studios），见 `assets/sprites/actor/oga/ATTRIBUTION.md`
- 其余角色 / 地形 / 道具 / 音效 / 图标：本项目脚本生成，**CC0-1.0**，见 `assets/LICENSE-ASSETS.md`
- 字体：Noto Sans SC 子集，**SIL OFL 1.1**，见 `assets/fonts/LICENSE-NotoSansCJK.txt`
- **不包含**任何第三方游戏的美术、音频、文本或代码

## 文档

- [开发日志](CHANGELOG.md) —— 做了什么、错在哪
- [开发方案与部署方案 v2](design/开发方案与部署方案_v2.md)
- [黑神话像素版 拆解](design/黑神话像素版_拆解报告.md)
- [修仙模拟器 拆解](design/修仙模拟器_拆解报告.md)
- [资源规格与可复用清单](design/资源规格与可复用清单.md)

## 里程碑

| 里程碑 | 定义 | 状态 |
|---|---|---|
| M0 能跑 | 零脚本错误，主菜单可加载 | ✅ |
| M1 能进 | 新游戏 → 主世界 → 移动 | ✅ |
| M2 能玩 | 奇遇 → 战斗 → 背包 → 存档 闭环 | 🟡 系统在，缺界面 |
| M3 能看 | 统一美术 + 反馈 + 音频 | 🔴 未达标 |
| M4 能装 | Android APK | ✅ v0.1.0 起可导出 |
