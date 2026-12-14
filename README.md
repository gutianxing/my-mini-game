# 《地牢幸存者》 / Dungeon Survivor

> 固定单屏的俯视角 2D 像素清怪生存游戏 · Windows 桌面 · Godot 4.8 + GDScript

**当前状态：准备阶段。** 第一版设计与美术素材已就绪；游戏场景与脚本尚未开始，目前还不能运行。

进度记录见 [docs/PROGRESS.md](docs/PROGRESS.md)，完整设计见 [docs/PLAN.md](docs/PLAN.md)，功能清单见 [FEATURE.md](FEATURE.md)。

## 游戏简介

操控一名法师，在暗色地牢的单屏竞技场中移动、用鼠标瞄准并自动发射魔法飞弹。撑过 5 分钟后地牢领主登场，击败它即胜利；生命归零则失败。期间会出现 3 种普通怪、1 只精英怪，并通过击杀掉落经验、升级时三选一强化逐步变强。

## 当前进度

- ✅ Godot 4.8 stable 与 Windows 导出模板已安装（自包含在 `E:\Software\Godot_4.8`），导出流程已用临时工程验证
- ✅ 第一版设计定稿（完整规则、数值起点、里程碑、验收标准）
- ✅ 0x72 像素素材与少量生成像素资源已入工程，许可证已记录
- ⬜ 游戏场景与脚本（下一步：步骤 1 最小可玩循环）
- 详细进度：[docs/PROGRESS.md](docs/PROGRESS.md)

## 特性概览

核心玩法、敌人、升级、界面、存档、技术规格及当前状态见 [FEATURE.md](FEATURE.md)。

## 开发环境

- 引擎：`E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe`
- 导出模板：`E:\Software\Godot_4.8\editor_data\export_templates\4.8.stable\`
- 工程目录：`G:\workspace\game\dungeon-survivor`
- 仓库：<https://github.com/gutianxing/my-mini-game>（当前 `main` 存放本项目；旧模板内容保留在历史中）

## 打开工程

用上面的 Godot 打开本目录的 `project.godot`。当前还没有主场景，按 F5 会提示缺少主场景——游戏骨架尚未开始，这是预期状态。

## 目录结构

| 目录/文件 | 用途 |
| --- | --- |
| `assets/` | 美术、音频、字体及其许可证（已有 0x72 素材与生成资源） |
| `scenes/` | 场景文件（待搭建） |
| `scripts/` | GDScript 脚本（待搭建） |
| `docs/` | 设计计划与进度记录 |
| `build/` | 导出的 `.exe` / `.pck`（不提交） |
| `FEATURE.md` | v1 功能清单与实现状态 |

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
- 字体与音频：尚未接入；接入时登记到 `THIRD_PARTY_LICENSES.md`
