# 《地牢幸存者》 / Dungeon Survivor

> 固定单屏的俯视角 2D 像素清怪生存游戏 · Windows 桌面 · Godot 4.8 + GDScript

**当前状态：全部步骤（0–7）完成。** v1 已完成并导出 Windows 版本：`build/DungeonSurvivor.exe`（与 `build/DungeonSurvivor.pck` 一起运行）。主菜单、设置、暂停、3 种普通怪 + 精英食人魔、经验球与三选一强化、5:00 Boss 战、胜负结算、本地记录、打包中文字体，以及 CC0 音效与循环 BGM 均已实现并通过测试；`build/` 不入库。

设计计划：[docs/PLAN.md](docs/PLAN.md) · 进度记录：[docs/PROGRESS.md](docs/PROGRESS.md) · 功能清单：[FEATURE.md](FEATURE.md)

![主菜单](docs/screenshots/stage5_menu.png)

![设置界面](docs/screenshots/stage5_settings.png)

## 游戏简介

操控一名法师，在暗色地牢的单屏竞技场中移动、用鼠标瞄准并自动发射魔法飞弹。撑过 5 分钟后地牢领主登场，击败它即胜利；生命归零则失败。期间会出现 3 种普通怪、1 只精英怪，并通过击杀掉落经验、升级时三选一强化逐步变强。

## 运行与操作

- **直接运行（成品）**：双击 `build/DungeonSurvivor.exe`；需要与 `build/DungeonSurvivor.pck` 放在同一目录。
- 用 Godot 4.8 打开本目录的 `project.godot`，按 F5 运行；主场景是 `scenes/menu.tscn`，启动后进入主菜单。点击“开始游戏”或按 Enter 开始（也可以直接运行 `res://scenes/main.tscn` 进入游戏）。
- **操作**：WASD 或方向键移动；鼠标瞄准；自动开火，无需点击鼠标。
- **暂停与设置**：游戏中按 Esc 暂停（继续 / 重新开始 / 返回主菜单）；主菜单的“设置”可调主音量、音乐音量、音效音量和全屏。
- **当前敌人**：骷髅（慢速近战）、小恶魔（快速低血量）、兽人萨满（远程弹幕），以及 2:30 出现的精英食人魔。
- **成长**：击杀掉落经验球（骷髅/小恶魔 1、兽人萨满 2、食人魔 10）；升级时暂停并从 3 个强化中选 1 个（点击卡片或按数字键 1 / 2 / 3），包括射速、伤害、分裂飞弹、生命上限/回血与应急治疗。
- **一局流程**：生命归零 → 失败结算；5:00 地牢领主（Boss）登场，击败 Boss → 胜利结算；Boss 战期间小怪刷新降低。
- **重新开始**：结算后按 Enter 或 R，或点击“重新开始”按钮。
- **界面与字体**：使用随工程打包的中文字体（正文 Noto Sans SC，标题 ZCOOL KuaiLe，均为 SIL OFL）；许可证见 `assets/fonts/`。

## 当前进度

- ✅ Godot 4.8 stable 与 Windows 导出模板已安装（`E:\Software\Godot_4.8`，自包含模式），正式游戏已完成导出
- ✅ 第一版设计定稿（规则、数值起点、里程碑、验收标准）
- ✅ 0x72 像素素材与生成的背景/飞弹/经验球已入工程，许可证已记录
- ✅ **步骤 1：最小可玩循环** — 玩家移动/瞄准/自动开火、骷髅敌人与接触伤害、无敌帧、5:00 倒计时、基础 HUD、失败/占位结算、重新开始、冒烟测试与截图
- ✅ **步骤 2：敌人与波次** — 小恶魔、兽人萨满（远程弹幕）、2:30 精英食人魔、波次导演与入战提示、泛化敌人配置、敌方弹幕、阶段 2 冒烟测试与截图
- ✅ **步骤 3：成长系统** — 经验球掉落/磁吸拾取、经验条与等级 HUD、升级暂停与三选一强化（4 种强化 + 应急治疗兜底）、排队升级、阶段 3 冒烟测试与截图
- ✅ **步骤 4：Boss 与结算** — 5:00 Boss 大恶魔（冲刺 + 环形弹幕、Boss 血条、减量小怪）、击败 Boss 胜利、分数计算、胜利/失败结算与新纪录、SaveData 本地存档（最高击杀/最高分/最快通关）、阶段 4 冒烟测试与截图
- ✅ **步骤 5：菜单、设置、字体与音频** — 主菜单（开始/设置/退出/本地记录）、暂停菜单（Esc）、设置面板（三种音量 + 全屏）、打包 OFL 中文字体、Kenney CC0 音效 + 原创循环 BGM、图标、阶段 5 冒烟测试与截图
- ✅ **步骤 6：试玩与调参** — 自动整局模拟机器人（6 局：4 胜 2 负，完整流程无报错）、场景流转测试（菜单 → 游戏 → 暂停/菜单 → 重开 → 结算/菜单，13 项通过）；未改动数值，难度在可接受范围
- ✅ **步骤 7：导出与交付** — Windows Desktop 导出预设（`export_presets.cfg`，`embed_pck=false`，排除 `tests/*`、`docs/*`）、生成 `build/DungeonSurvivor.exe` + `.pck`、通过 headless 与窗口模式冒烟验证；最终文档与推送
- 🎉 **v1 全部步骤完成**
- 详细进度与测试记录：[docs/PROGRESS.md](docs/PROGRESS.md)

## 冒烟测试

> 干净环境（或删除 `.godot/` 导入缓存后）首次运行测试前，先执行一次导入：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --import
```

阶段 1（headless，25 项检查）：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --fixed-fps 60 res://tests/stage1_smoke.tscn
```

阶段 2（headless，26 项检查）：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --fixed-fps 60 res://tests/stage2_smoke.tscn
```

预期最后一行分别输出 `STAGE1_SMOKE_OK`、`STAGE2_SMOKE_OK`。

阶段 3（headless，24 项检查）：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --fixed-fps 60 res://tests/stage3_smoke.tscn
```

预期最后一行输出 `STAGE3_SMOKE_OK`。

阶段 4（headless，29 项检查）：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --fixed-fps 60 res://tests/stage4_smoke.tscn
```

预期最后一行输出 `STAGE4_SMOKE_OK`。

阶段 5（headless，21 项检查）：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --fixed-fps 60 res://tests/stage5_smoke.tscn
```

预期最后一行输出 `STAGE5_SMOKE_OK`。

场景流转测试（headless，13 项检查）：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --fixed-fps 60 res://tests/scene_flow.tscn
```

预期最后一行输出 `SCENE_FLOW_OK`。

自动试玩机器人（headless，整局模拟）：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --fixed-fps 60 res://tests/playtest_bot.tscn
```

输出一行 `PLAYTEST_BOT_RESULT ...`。它用简单走位/瞄准/强化选择策略跑完整一局，用于观察难度；步骤 6 共运行 6 次：4 次胜利（304.5–307.2 秒，等级 11），2 次在 Boss 前失败（242.8 秒、298.3 秒）。

截图工具（需要桌面显示环境）：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --path G:\workspace\game\dungeon-survivor --fixed-fps 60 res://tests/capture_stage5.tscn
```

输出到 `docs/screenshots/`。

## 导出

- 预设：`export_presets.cfg`（`Windows Desktop`、x86_64、`embed_pck=false`，排除 `tests/*`、`docs/*`；应用图标为 `assets/ui/icon.ico`）
- 命令：

```powershell
E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe --headless --path G:\workspace\game\dungeon-survivor --export-release "Windows Desktop" "build/DungeonSurvivor.exe"
```

- 产物：`build/DungeonSurvivor.exe`（约 99.6 MiB）与 `build/DungeonSurvivor.pck`（约 14.9 MiB），需要放在同一目录；`build/` 被 `.gitignore` 忽略，不入库
- 验证：导出的副本在 headless 下启动无报错；窗口模式可创建标题为“地牢幸存者”的窗口并正常响应；通过临时探针构建验证了 `user://` 的 SaveData 写入（探针不在成品中）

## 开发环境

- 引擎：`E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe`
- 导出模板：`E:\Software\Godot_4.8\editor_data\export_templates\4.8.stable\`
- 工程目录：`G:\workspace\game\dungeon-survivor`
- 仓库：<https://github.com/gutianxing/my-mini-game>（`main` 为本项目；旧模板内容保留在历史中）

## 目录结构

| 目录/文件 | 用途 |
| --- | --- |
| `assets/` | 美术、字体、音频素材与许可证 |
| `scenes/` | 主菜单与游戏场景：菜单、主循环、玩家、敌人、弹幕、HUD 等 |
| `scripts/` | GDScript 脚本（主循环、玩家、敌人、弹幕、HUD、菜单、存档、音频、样式、动画帧构建） |
| `tests/` | 阶段 1/2/3/4/5 冒烟测试、整局自动试玩、场景流转测试与截图工具 |
| `export_presets.cfg` | Windows Desktop 导出预设 |
| `docs/` | 设计计划、进度记录、截图 |
| `build/` | 导出的 `.exe` / `.pck` 与本地许可证副本（不提交） |
| `FEATURE.md` | v1 功能清单与实现状态 |

## 特性概览

核心玩法、敌人、升级、界面、存档、技术规格及当前状态见 [FEATURE.md](FEATURE.md)。

## 文档索引

- [docs/PLAN.md](docs/PLAN.md) — 设计定稿、决策记录、素材、里程碑、验收标准
- [docs/PROGRESS.md](docs/PROGRESS.md) — 每步完成记录
- [FEATURE.md](FEATURE.md) — 功能说明与状态
- [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) — 第三方素材与授权
- [assets/generated/README.md](assets/generated/README.md) — 生成的像素资源说明
- [assets/0x72/LICENSE.md](assets/0x72/LICENSE.md) — 0x72 素材授权说明

## 素材与许可证

- 美术：0x72 DungeonTileset II v1.7（CC0）— `assets/0x72/`
- 生成资源：`assets/generated/`
- 字体：Noto Sans SC（正文）与 ZCOOL KuaiLe（标题）— `assets/fonts/`，SIL OFL 1.1
- 音频：Kenney CC0 音效 — `assets/audio/sfx/`；原创合成 BGM — `assets/audio/bgm/bgm_dungeon.wav`
- 完整授权记录：`THIRD_PARTY_LICENSES.md`
