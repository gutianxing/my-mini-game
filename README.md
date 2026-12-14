# 《地牢幸存者》 / Dungeon Survivor

固定单屏的俯视角 2D 像素清怪生存游戏（Windows 桌面，Godot 4.8 / GDScript）。

> **当前状态：准备阶段。** 第一版设计已定稿；Godot 引擎与导出模板已装好；0x72 美术素材与少量生成的像素资源已放入工程；游戏场景与脚本尚未开始。
> 完整设计、决策记录、素材来源与一周计划见 [docs/PLAN.md](docs/PLAN.md)。
> 每一步的完成记录见 [docs/PROGRESS.md](docs/PROGRESS.md)。

## 环境

- 引擎：`E:\Software\Godot_4.8\Godot_v4.8-stable_win64.exe`（Godot 4.8 stable，自包含模式，编辑器数据与导出模板都在同一目录）
- 导出模板：`E:\Software\Godot_4.8\editor_data\export_templates\4.8.stable\`（Windows x64 debug/release；已用最小工程实测导出成功）
- 工程目录：`G:\workspace\game\dungeon-survivor`
- 目标仓库：`https://github.com/gutianxing/my-mini-game`（等第一版做出来后再用本项目内容替换，目前不要改动远端）
- 美术素材：`assets/0x72/`（0x72 DungeonTileset II v1.7，CC0）；生成资源：`assets/generated/`（地牢背景、玩家/敌方飞弹、经验球）
- 许可证记录：`THIRD_PARTY_LICENSES.md`、`assets/0x72/LICENSE.md`

## 打开工程

用上面的 Godot 打开本目录的 `project.godot`。目前还没有主场景，按 F5 会提示缺少主场景，这是正常的——骨架还没开始搭。

## 目录约定

| 目录 | 用途 |
| --- | --- |
| `assets/` | 美术、音频、字体及其许可证 |
| `scenes/` | 场景文件 |
| `scripts/` | GDScript 脚本 |
| `docs/` | 设计与计划文档 |
| `build/` | 导出的 `.exe` / `.pck`（不提交到 Git） |

## 后续

按 [docs/PLAN.md](docs/PLAN.md) 的里程碑推进：先做核心循环，再加敌人/升级/Boss，最后接音频、导出并替换 GitHub 仓库内容。
