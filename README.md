# 凡人修仙传：掌天瓶

> 融合《凡人修仙传》×《不死传说》×《灵笼》的 2D 修仙 RPG
> Godot 4.7.2 · GDScript 4 · 面向 Android / 桌面

一款以「修仙」为骨、以「不死」为血、以「末日废土」为影的叙事向角色扮演游戏。
你在灵气与血能之间做取舍，在道德与生存之间做选择，而世界会记住你的每一次选择。

![主世界](assets/docs/screenshot_world.png)

![战斗](assets/docs/screenshot_battle.png)

![主菜单](assets/docs/screenshot_menu.png)

## 世界观：三层宇宙

| 层 | 取材 | 关键词 |
|---|---|---|
| 修仙界 | 《凡人修仙传》 | 灵根、境界、宗门、丹道 |
| 不死界 | 《不死传说》 | 血能、尸王、永夜 |
| 末日层 | 《灵笼》 | 灯塔、噬极兽、废土秩序 |

三层并非并列地图，而是**同一世界的三个时期**：修仙界崩塌 → 不死界崛起 → 末日层残响。

## 主角：李仲玄

- **双修互斥**：灵力与血能此消彼长，无法同时登顶
- **道德系统**：100 点道德值，影响 NPC 态度、奇遇分支与结局
- **身份演化**：凡人 → 血觉者 → 半吸血鬼 → 半尸王 → 不死真仙 → 末日武者

## 已实现系统

- **奇遇系统**：10 个事件，多分支选项 + 概率结算（参考《梦幻西游》）
- **战斗系统**：回合制，物理 / 灵力 / 血能三系攻击，逃跑与胜负结算
- **炼丹系统**：4 种丹方、材料消耗、品质随机（1–100）
- **NPC 对话**：5 个 NPC，对话树 + 好感度（陌生→挚友/死敌）+ 交易与切磋
- **经济系统**：3 个商店、价格波动、买卖差价
- **背包系统**：15 种物品、堆叠、装备槽、丹药使用
- **存档系统**：JSON 存档 + 版本迁移（v1→v2）

## 快速开始

```bash
# 1. 导入资源（首次必须）
godot --headless --path . --import

# 2. 跑冒烟测试（37 项：单例/数据/场景/战斗/存档）
godot --headless --path . tests/SmokeTest.tscn   # 期望输出 SMOKE_PASS

# 3. 静态检查（拦截 Godot 3 遗留写法、非法 JSON、autoload 缺失）
python3 tools/godot4_lint.py .

# 4. 本地验证 + 部署到 NAS
NAS_PASS=*** ./tools/deploy_nas.sh

# 5. 导出 Android 调试包
godot --headless --path . --export-debug "Android" build/xiuxian-debug.apk
```

## 安装包

- **最新 Release**：<https://github.com/lxc763092/immortal-cultivation/releases/tag/v0.2.0>
- CI 每次 push 也会产出 `xiuxian-debug-apk` artifact
- 安装：下载 APK → 允许「安装未知来源应用」→ 安装

## 目录结构

```
scenes/    menus/ overworld/ ui/        场景（format 3）
scripts/   autoload/ core/ ui/          脚本（GDScript 4）
data/      encounters/npcs/economy      JSON 内容，改数据即改玩法
assets/    sprites/ ui/ audio/          美术与音频
tests/     SmokeTest.gd                 冒烟测试
tools/     godot4_lint / deploy_nas / simulator
design/    开发方案与部署方案_v2.md
```

## 里程碑

| 里程碑 | 定义 | 状态 |
|---|---|---|
| M0 能跑 | 零脚本错误，主菜单可加载 | ✅ |
| M1 能进 | 新游戏 → 主世界 → 移动 | ✅ |
| M2 能玩 | 奇遇 → 战斗 → 背包 → 存档 闭环 | ✅ 自动化覆盖 |
| M3 能看 | 正式美术 + UI 主题 + 音频 | 🟡 主题/图标/音效已完成，正式像素美术待补 |
| M4 能装 | Android APK 可安装试玩 | ✅ v0.2.0 |

## 技术约束（重要）

- **引擎锁死 Godot 4.7.2**，`gl_compatibility` 渲染器（低配与软渲染可跑）
- 禁止 Godot 3 写法：`File.new` / `yield` / `Pool*Array` / `rect_min_size` / `KinematicBody2D`，CI 会拦截
- 内容一律走 `data/*.json`，不在脚本里硬编码
- CI 为**真验证**：导入 + 冒烟 + 日志断言，不是只列文件

## 开发文档

- [开发方案与部署方案 v2](design/开发方案与部署方案_v2.md)：现状审计、架构、思维导图、任务摊派、部署与回滚
- [NPC 对话扩展](design/NPC对话扩展.md)：新增 NPC 与好感度设计
