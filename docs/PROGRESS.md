# 进度记录

> 约定：**每完成一个步骤，就在本文件追加一条记录**（日期、步骤、做了什么、涉及文件、验证结果、遗留事项），并把记录与该步骤的改动一起提交、推送到 GitHub。

## 2026-12-15 — 步骤 0.1 设计与准备

- **设计与计划**：通过 `/grill-me` 访谈确定第一版方案（平台、引擎、玩法、美术、音频、范围、协作方式），写入 `docs/PLAN.md`。核心：Godot 4.8 / GDScript、Windows 桌面、固定单屏俯视角 2D 清怪生存、5 分钟 + Boss、3 种普通怪 + 精英 + Boss、升级三选一、中文界面。
- **环境**：安装 Godot 4.8 stable 到 `E:\Software\Godot_4.8`（自包含模式，导出模板在 `editor_data/export_templates/4.8.stable`）；校验 SHA512；用临时工程实测 Windows 导出通过（`embed_pck=false`，产出 `.exe + .pck`）。
- **工程**：创建 `G:\workspace\game\dungeon-survivor`（`assets/`、`scenes/`、`scripts/`、`docs/`、最小 `project.godot`、`README.md`、`.gitignore`）；用 Godot headless 打开验证通过。
- **仓库**：用本项目内容替换 `gutianxing/my-mini-game` 的 `main`（保留历史，普通提交）。提交 `2e49ac8`（准备阶段：README、PLAN、最小工程）。
- **素材调研**：确认 0x72 DungeonTileset II v1.7（CC0）并下载；调研 CC0 音频候选（Kenney 音频包、OpenGameArt「15 Melodic RPG Chiptunes」）和中文字体候选（Fusion Pixel Font，待核对许可证）；确认 Zpix 商用需付费，不采用。

## 2026-12-15 — 步骤 0.2 素材入工程

- **0x72 素材**：把 376 个文件移入 `assets/0x72/`（25 个角色/怪物共 370 帧、3 个图集、图集大图、README、`tile_list_v1.7`）；新增 `assets/0x72/LICENSE.md` 记录 CC0 与来源。
- **生成资源**：`assets/generated/` — `bg_arena.png`（640×360）、`player_projectile.png`（12×12）、`enemy_projectile.png`（8×8）、`xp_orb.png`（8×8）及说明 `README.md`。
- **许可证**：新增根目录 `THIRD_PARTY_LICENSES.md`，登记 0x72 的 CC0 授权、原始来源与镜像下载说明；注明字体/音频尚未接入。
- **文档**：更新 `README.md`、`docs/PLAN.md` 的素材位置与状态；删除 `assets/.gitkeep`；清理 `_assets_research`。
- **验证**：背景与三个像素资源均生成并检查尺寸（640×360 / 12×12 / 8×8 / 8×8）；0x72 包共 377 个文件（含 LICENSE.md）；工程未启动 Godot 导入（避免生成 `.import` 缓存）。
- **提交**：本次提交（哈希见 git 历史）。

## 2026-12-15 — 步骤 0.3 项目文档

- **README**：重写 `README.md`——补齐游戏简介、当前进度、开发环境、打开方式、目录结构、文档索引与素材许可说明；修正“暂不动远端”的过时说明。
- **功能文档**：新增 `FEATURE.md`——汇总 v1 目标功能（核心玩法、敌人、成长、界面流程、存档设置、美术音频、技术规格、v1 不做），并标明当前实现状态（玩法均为计划中）。
- **记录**：更新 `docs/PROGRESS.md`，追加本条。
- **验证**：检查文档内相对链接指向的文件均存在；README/FEATURE 状态与 `docs/PLAN.md` 一致（尚未开始游戏脚本）。
- **提交**：本次提交（哈希见 git 历史）。

## 2026-12-15 — 步骤 1 最小可玩循环

- **主场景与工程**：新增 `scenes/main.tscn`、`player.tscn`、`skeleton.tscn`、`projectile.tscn`、`hud.tscn`；`project.godot` 设置主场景 `res://scenes/main.tscn`。
- **资源导入**：首次运行 `godot --headless --import`，为素材生成 378 个 `.import` 文件与脚本的 `.uid` 文件，一并提交；新增 `docs/.gdignore` 避免 Godot 导入文档截图。删除已不需要的 `scenes/.gitkeep`、`scripts/.gitkeep`。
- **玩家**：`scripts/player.gd`——WASD/方向键移动（运行时注册输入动作）、鼠标瞄准、自动开火；0x72 `wizzard_m` 待机/奔跑 4 帧动画；100 生命、0.7 秒无敌帧、受击红闪。
- **战斗**：`scripts/skeleton.gd`、`scripts/projectile.gd`——骷髅从四边刷新追击、接触伤害、飞弹碰撞扣血、击杀统计；刷新间隔 1.6→0.8 秒、上限 40 只。
- **HUD 与流程**：`scripts/hud.gd`、`scripts/main.gd`——生命/倒计时/击杀 HUD；生命归零失败结算；5:00 到 0 显示阶段 1 占位结算（Boss 战后续阶段加入）；Enter / R / 按钮重新开始。中文界面暂用系统 CJK 字体（SystemFont），因 Fusion Pixel 字体下载超时；打包字体留到步骤 5。
- **测试与工具**：`tests/stage1_smoke.gd/.tscn`（headless 冒烟测试，23 项全部通过）；`tests/capture_stage1.gd/.tscn`（截图工具，输出 `docs/screenshots/stage1_gameplay.png`、`stage1_gameover.png`）。截图工具为演示摆放了骷髅/冻结飞弹并调整了时间/击杀数。
- **验证**：
  - `godot --headless --path . --import`：exit 0（378 个资源导入）
  - `godot --headless --path . --fixed-fps 60 --quit-after 900`：exit 0，无脚本/资源错误
  - `godot --headless --path . --fixed-fps 60 res://tests/stage1_smoke.tscn`：23/23 PASS，`STAGE1_SMOKE_OK`
  - 窗口模式运行截图工具：exit 0，生成两张 1280×720 截图并检查了画面
- **已知限制/遗留**：5:00 到点的结算是占位（Boss 尚未实现）；无暂停/菜单/升级/音频/存档；尚未导出正式 exe；阶段 2 敌人与波次待做。
- **提交**：本次提交（哈希见 git 历史）。

## 下一步（未开始）

- **步骤 2**：小恶魔（`imp`）、兽人萨满（`orc_shaman`）、2:30 精英食人魔，扩展刷怪波次与提示。
- 之后依次：经验升级三选一 → Boss 与胜负结算 → 菜单 / 存档 / 字体 / 音频 → 测试与导出 → 推送。
