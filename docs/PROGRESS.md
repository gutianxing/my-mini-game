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

## 2026-12-15 — 步骤 2 敌人与波次

- **敌人泛化**：将 `scripts/skeleton.gd` / `scenes/skeleton.tscn` 替换为配置表驱动的 `scripts/enemy.gd` / `scenes/enemy.tscn`（支持 `skeleton`、`imp`、`orc_shaman`、`ogre`）；新增敌方弹幕 `scripts/enemy_projectile.gd` / `scenes/enemy_projectile.tscn`（使用生成的 `assets/generated/enemy_projectile.png`）。
- **新敌人**：
  - 小恶魔（`imp`）：生命 15、速度 105、接触伤害 6；0:20 后加入刷怪池。
  - 兽人萨满（`orc_shaman`）：生命 25、速度 45、保持约 170 px 距离、每 2.2 秒发射 8 伤害 / 150 px/s 弹幕；1:00 后加入刷怪池。
  - 精英食人魔（`ogre`）：生命 250、速度 45、接触伤害 18；2:30 出现一次；HUD 顶部金色提示“精英食人魔出现！”。
- **波次导演**：`scripts/main.gd` 增加按时间解锁与权重（0:00 骷髅；0:20 小恶魔；1:00 兽人萨满；2:00 后调整权重）、入战提示与精英首次出现标记；场上普通怪上限仍为 40 只（精英额外计入）；击杀统计与结算流程保持。
- **界面**：`scripts/hud.gd` 增加顶部提示条 `show_notice`（2.2 秒后淡出），用于“小恶魔加入战斗！”“兽人萨满加入战斗！”“精英食人魔出现！”。
- **测试与工具**：
  - `tests/stage1_smoke.gd` 同步适配新接口（`spawn_enemy`、`alive_enemies`），23 项仍全部通过。
  - 新增 `tests/stage2_smoke.gd`：26 项全部通过（4 种敌人配置、血量/速度/接触伤害、兽人萨满弹幕命中、精英 2:30 出现且只出现一次、波次权重抽查）。
  - 新增 `tests/capture_stage2.gd` / `.tscn`，生成 `docs/screenshots/stage2_gameplay.png`；阶段 1 截图工具同步适配新接口。
  - `godot --headless --import` 退出码 0；`godot --headless --fixed-fps 60 --quit-after 6000` 运行主场景 100 秒模拟无脚本/资源错误。
- **验证结果**：stage1 `STAGE1_SMOKE_OK`（23/23 PASS）；stage2 `STAGE2_SMOKE_OK`（26/26 PASS）；窗口模式截图成功并检查画面（4 种敌人、紫色敌方弹幕与金色精英提示均可见）。
- **已知限制/遗留**：5:00 到点仍是占位结算（Boss 未实现）；经验球/升级、暂停、菜单、音频、存档、正式导出仍待后续阶段；界面仍使用系统 CJK 字体。
- **提交**：本次提交（哈希见 git 历史）。

## 2026-12-15 — 步骤 3 成长系统

- **经验球**：新增 `scripts/xp_orb.gd` / `scenes/xp_orb.tscn`（使用 `assets/generated/xp_orb.png`）；敌人死亡按配置掉落经验（骷髅 1、小恶魔 1、兽人萨满 2、精英食人魔 10）；约 72px 内磁吸，接触后收集。
- **敌人经验**：`scripts/enemy.gd` 增加 `xp_value` 配置，`died` 信号改为携带 `kind / 位置 / 经验值`；`scripts/main.gd` 的击杀回调据此生成经验球并计数。
- **成长逻辑**：`scripts/player.gd` 改为可成长属性（射速/伤害/飞弹数/生命上限）并新增 `apply_upgrade`；升级阈值 `5 + (等级-1)×5`；升级时暂停、三选一卡片（点击或数字键 1/2/3），可排队连续升级，选完恢复；4 种强化各有限级 + 应急治疗兜底；弹数增加后按 10° 扇形散布发射。
- **HUD**：新增青色经验条与“等级 N”标签；新增升级三选一遮罩、3 张卡片（名称/说明/当前等级/选择按钮）；保留原有生命/倒计时/击杀/提示。
- **测试与工具**：
  - `tests/stage3_smoke.gd`：24 项全部通过（经验球掉落与拾取、升级暂停、三选一、玩家 4 种强化效果 + 应急治疗、多发飞弹实际数量、排队升级与 HUD 等级）。
  - 新增 `tests/capture_stage3.gd` / `.tscn`，生成 `docs/screenshots/stage3_gameplay.png`、`stage3_upgrade.png`。
  - 阶段 1/2 冒烟测试同步适配（设置 `xp_to_next` 避免测试中意外升级），保持 23/23 与 26/26 通过；`godot --headless --import` 退出码 0。
  - `godot --headless --fixed-fps 60 --quit-after 6000` 运行主场景 100 秒模拟无脚本/资源错误。
- **验证结果**：stage1 `STAGE1_SMOKE_OK`（23/23 PASS）；stage2 `STAGE2_SMOKE_OK`（26/26 PASS）；stage3 `STAGE3_SMOKE_OK`（24/24 PASS）；窗口截图检查了经验条与升级卡片画面。
- **已知限制/遗留**：5:00 到点仍是占位结算（Boss 未实现）；暂停/菜单、音频、存档、正式导出仍待后续阶段；界面仍使用系统 CJK 字体。
- **提交**：本次提交（哈希见 git 历史）。

## 2026-12-15 — 步骤 4 Boss、分数与存档

- **Boss**：`scripts/enemy.gd` 新增 `big_demon` 配置与 Boss 行为：5:00 生成，生命 1200、速度 55、接触伤害 20；每 3.5 秒冲刺一次（190 px/s、0.45 秒）；每 4.5 秒发射 12 发环形弹幕（115 px/s、每发 8 伤害）；Boss 战期间小怪约每 2.6 秒补充一只（场上上限 14）。
- **流程**：移除 5:00 占位胜利；改为 5:00 生成 Boss、击败 Boss 才胜利；HUD 增加 Boss 名称/血条与 `BOSS` 倒计时显示；新增 `elapsed_time`（Boss 战持续时间计入存活与分数）；Boss 出现提示“地牢领主降临！”。
- **分数与结算**：分数 = 击杀×10 + 存活秒数（胜利额外 +500）；结算显示存活/击杀/得分、新纪录行，胜利标题“胜利！”，失败标题不变。
- **存档**：新增 `scripts/save_data.gd`（autoload `SaveData`，`project.godot`）读写 `user://save.json`：最高击杀、最高分、最快通关；失败不覆盖最快通关；预留并保存/应用音量与全屏设置（设置 UI 待步骤 5）。测试与截图工具使用独立存档路径，避免污染真实存档。
- **测试与工具**：新增 `tests/stage4_smoke.gd`（29 项：Boss 生成/配置/血条/环形弹幕/冲刺/Boss 阶段小怪/胜利/分数/新纪录/存档落盘与重载/失败不覆盖最快通关等）；阶段 1 冒烟测试更新为 Boss-胜利流程并增至 25 项；阶段 2/3 保持 26/24 项通过；新增 `tests/capture_stage4.gd/.tscn` 输出 `docs/screenshots/stage4_boss.png`、`stage4_victory.png`。
- **验证**：`godot --headless --import` 退出码 0；stage1 `STAGE1_SMOKE_OK`（25/25）、stage2 `STAGE2_SMOKE_OK`（26/26）、stage3 `STAGE3_SMOKE_OK`（24/24）、stage4 `STAGE4_SMOKE_OK`（29/29）；`godot --headless --fixed-fps 60 --quit-after 6000` 运行主场景无错误；窗口截图检查了 Boss 战与胜利结算画面。
- **已知限制/遗留**：主菜单、暂停、设置界面、打包中文字体、音频/BGM、正式导出仍待步骤 5–7；界面仍使用系统 CJK 字体。
- **提交**：本次提交（哈希见 git 历史）。

## 2026-12-15 — 步骤 5 菜单、设置、字体与音频

- **字体**：下载并打包 Noto Sans SC 变量字体（正文）与 ZCOOL KuaiLe（标题），均为 Google Fonts 的 SIL OFL 1.1 字体，许可证放在 `assets/fonts/`；因 Fusion Pixel 字体发布包从本机下载多次超时，改用这两套 OFL 字体（记录在 `assets/fonts/README.md` 与 `THIRD_PARTY_LICENSES.md`）。HUD 与菜单改用随工程字体，移除 SystemFont。
- **主菜单**：新增 `scenes/menu.tscn` + `scripts/menu.gd`；项目主场景改为 `scenes/menu.tscn`；显示标题/副标题、本地记录（最高击杀/最高分/最快通关）、开始游戏/设置/退出按钮；Enter 可开始；新增 `scripts/ui_style.gd` 统一主题/按钮样式/标题字体。生成 `assets/ui/icon.png` 并设置 `config/icon`。
- **设置**：主音量/音乐音量/音效音量滑块 + 全屏开关按钮；修改即时写 `SaveData` 并生效；设置面板可返回；保存字段重启后读取。
- **暂停与返回菜单**：游戏中 Esc 暂停/恢复；暂停遮罩含继续/重新开始/返回主菜单；HUD 结果结算增加“返回主菜单”按钮；主场景可切换回菜单。
- **音频**：新增 `AudioManager` autoload；Music/SFX 总线；10 个音效来自 Kenney CC0 包（Interface Sounds / Impact Sounds / Digital Audio / Music Jingles；映射见 `assets/audio/README.md`，许可证副本在 `assets/audio/licenses/`）；BGM 为本地生成的原创 chiptune WAV（108 BPM、16 小节、35.56 秒，`assets/audio/bgm/bgm_dungeon.wav`，因 OGA CC0 候选下载过慢）；音效钩子接入玩家开火/受伤、敌人命中/死亡、升级/选择、Boss 登场、胜利/失败与 UI 点击；音量设置绑定 SaveData；headless 模式跳过实际音频加载/播放，避免测试退出时的资源泄漏。
- **测试与工具**：新增 `tests/stage5_smoke.gd`（21 项检查：主场景、打包字体/音频文件、音量总线、设置保存/读取、菜单记录与设置面板、暂停/恢复等）；阶段 1–4 冒烟测试在音频清理后保持 25/26/24/29 项全部通过；新增 `tests/capture_stage5.gd/.tscn` 输出 `docs/screenshots/stage5_menu.png`、`stage5_settings.png`、`stage5_pause.png`；全屏开关改为可见按钮样式。
- **验证**：stage1 `STAGE1_SMOKE_OK`（25/25）、stage2 `STAGE2_SMOKE_OK`（26/26）、stage3 `STAGE3_SMOKE_OK`（24/24）、stage4 `STAGE4_SMOKE_OK`（29/29）、stage5 `STAGE5_SMOKE_OK`（21/21）；`godot --headless --import` 退出码 0；菜单 headless 运行无错误/资源泄漏；窗口模式截图检查了菜单/设置/暂停画面。
- **已知限制/遗留**：步骤 6 的试玩调参/自动化整局模拟、步骤 7 的导出与最终交付仍待完成；BGM 为原创合成而非第三方 CC0 曲目（原因见上）。
- **提交**：本次提交（哈希见 git 历史）。

## 2026-12-15 — 步骤 6 自动试玩与场景流转

- **自动整局模拟**：新增 `tests/playtest_bot.gd/.tscn`，用简单策略（远离最近敌人 + 切向走位、瞄准最近敌人、按伤害/射速/分裂/生命优先级选强化）在 headless 下跑完整局（固定 60fps）。共运行 6 次：4 次胜利（304.5–307.2 秒，等级 11，剩 4–68 生命），2 次在 Boss 前失败（242.8 秒等级 9、298.3 秒等级 11）；机器人日志输出 `PLAYTEST_BOT_RESULT`，期间无脚本/运行时报错。
- **可测试性改动**：`scripts/player.gd` 新增默认关闭的 `aim_override_active` / `aim_override_target`，供机器人指定瞄准点；正常鼠标瞄准逻辑不变。
- **场景流转测试**：新增 `tests/scene_flow.gd/.tscn`（13 项检查）：菜单设置打开/关闭、开始游戏（菜单→游戏）、暂停→主菜单、从暂停重新开始、从游戏中打开结算、结算→主菜单、返回菜单/重开时取消暂停。全部通过。
- **调参结论**：机器人胜率约 4/6，失败都发生在后期，说明难度需要一定策略但不至于不可通关；本次未改动敌人/玩家/Boss 数值，保留后续人工试玩调参空间。
- **验证**：stage1–5 冒烟测试全部通过（25/26/24/29/21）；scene_flow `SCENE_FLOW_OK`（13/13）；playtest_bot 6 局无报错；`godot --headless --import` 退出码 0。
- **已知限制/遗留**：步骤 7 的导出、导出产物冒烟验证与最终交付仍待完成；机器人策略简单，不能完全代替真人试玩体验。
- **提交**：本次提交（哈希见 git 历史）。

## 2026-12-15 — 步骤 7 导出与交付

- **导出预设**：新增 `export_presets.cfg`（Windows Desktop、x86_64、`embed_pck=false`、`export_filter="all_resources"`、`exclude_filter="tests/*,docs/*"`、输出 `build/DungeonSurvivor.exe`、关闭 console wrapper、产品名“地牢幸存者”/版本 0.1.0）。生成 16–256px 的 `assets/ui/icon.ico` 作为 Windows 可执行文件图标；导出警告中要求的 256px 图标已补齐。
- **导出结果**：`godot --headless --path ... --export-release "Windows Desktop" "build/DungeonSurvivor.exe"` 退出码 0 且无警告；产物为 `build/DungeonSurvivor.exe`（104,415,744 字节）与 `build/DungeonSurvivor.pck`（15,620,084 字节）；导出日志确认 `tests/` 与 `docs/` 未被写入工程包；`git check-ignore` 确认 `build/` 被 `.gitignore` 忽略。
- **导出产物验证**：把 exe+pck 复制到 `%TEMP%\DungeonSurvivorFinalTest` 后测试（备注：本机会话的 Windows 文件访问策略会阻止直接位于 workspace 下的生成可执行文件写入 `%APPDATA%`，表现为默认日志/SaveData 写入报错；复制到 `%TEMP%` 后同一产物完全正常，属于开发环境限制，不是工程输出问题）。
  - headless `--fixed-fps 60 --quit-after 180` 退出码 0，日志无报错。
  - windowed `--fixed-fps 60 --quit-after 240` 退出码 0；运行中窗口标题为“地牢幸存者”、`MainWindowHandle` 非 0、`Responding=true`；强制 quit 时引擎会打印 1 个音频资源未释放警告（非崩溃）。
  - 另用临时 probe 构建（多一个 autoload，从临时副本运行）验证 `SaveData.update_setting` 真实写入 `user://export_probe_save.json` 成功、`user://` 直接写入成功、`user://` 读取正常；探针脚本与构建均已删除，最终版重新导出。
- **交付收尾**：在 `build/licenses/` 放置 `THIRD_PARTY_LICENSES.md`、字体 OFL 文本与 Kenney 许可证副本，并写入 `build/README.txt` 运行说明；`build/` 不入库。更新 README/FEATURE/PLAN/PROGRESS，提交并推送，验证远端 `main` 指向最终提交。
- **已知限制/遗留**：v1 全部步骤完成；后续可选真人试玩调参/扩展内容；成品需将 `DungeonSurvivor.exe` 与 `DungeonSurvivor.pck` 同目录保留。
- **提交**：本次提交（哈希见 git 历史）。

## 全部步骤完成

- 2026-12-15：步骤 0–7 全部完成；v1 可玩、可存档/设置、带字体与音频，并已导出 Windows `.exe` + `.pck`。
- 产物位置：`build/DungeonSurvivor.exe`、`build/DungeonSurvivor.pck`、`build/licenses/`（均在本地，不入库）。
- 仓库：<https://github.com/gutianxing/my-mini-game>，分支 `main`。

## 2026-12-16 — 文档校对与环境清理

- **文档校对**：README / FEATURE / PLAN / PROGRESS 的当前状态已对照最终仓库检查，均为 v1 完成状态；README 补充“干净环境/删除 `.godot/` 后先执行导入”的提示；`.gitignore` 增加 `*.log` 忽略规则。
- **清理**：删除 `.godot/` 导入缓存、开发期游戏用户数据（测试存档、日志、着色器缓存，位于 Godot 的 app_userdata 目录下）、工作区 `debug.log`，以及 `%TEMP%` 中本次开发产生的临时日志与脚本；保留 `build/` 成品、许可证副本与本地说明。
- **验证**：仅文档与 `.gitignore` 有改动，代码无变化；此前测试与导出验证结果保持有效。环境清理后首次运行测试前按 README 执行一次 `--import`。
- **提交**：本次提交（哈希见 git 历史）。
