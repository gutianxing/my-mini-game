extends Node2D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const XP_ORB_SCENE := preload("res://scenes/xp_orb.tscn")
const HUD_SCENE := preload("res://scenes/hud.tscn")
const BACKGROUND := preload("res://assets/generated/bg_arena.png")

const MATCH_TIME := 300.0
const MAX_ALIVE_ENEMIES := 40
const SPAWN_START_INTERVAL := 1.6
const SPAWN_END_INTERVAL := 0.8
const FIRST_SPAWN_DELAY := 0.8
const MIN_SPAWN_DISTANCE := 80.0
const EDGE_LEFT := 24.0
const EDGE_RIGHT := 616.0
const EDGE_TOP := 24.0
const EDGE_BOTTOM := 336.0
const IMP_UNLOCK_TIME := 20.0
const SHAMAN_UNLOCK_TIME := 60.0
const ELITE_TIME := 150.0
const MIX_CHANGE_TIME := 120.0
const BOSS_ADD_INTERVAL := 2.6
const BOSS_ADD_MAX_ALIVE := 14
const SCORE_PER_KILL := 10
const VICTORY_SCORE_BONUS := 500

const UPGRADE_ORDER := ["fire_rate", "damage", "multishot", "vitality"]
const UPGRADE_CAPS := {
    "fire_rate": 5,
    "damage": 5,
    "multishot": 3,
    "vitality": 5,
}
const UPGRADE_INFO := {
    "fire_rate": {"title": "迅捷咏唱", "description": "攻击速度 +15%"},
    "damage": {"title": "奥术强化", "description": "魔法飞弹伤害 +25%"},
    "multishot": {"title": "分裂飞弹", "description": "每次多发射 1 枚飞弹"},
    "vitality": {"title": "生命涌动", "description": "生命上限 +20，并回复 20 点生命"},
    "emergency_heal": {"title": "应急治疗", "description": "立即恢复 30% 最大生命"},
}

enum State { PLAYING, UPGRADE, PAUSED, GAME_OVER, VICTORY }

var state: State = State.PLAYING
var elapsed_time := 0.0
var time_left := MATCH_TIME
var kills := 0
var alive_enemies := 0
var spawn_timer := FIRST_SPAWN_DELAY
var elite_spawned := false
var boss_spawned := false
var boss
var boss_add_timer := 0.0

var level := 1
var xp := 0
var xp_to_next := 5
var pending_level_ups := 0
var upgrade_levels := {}
var _current_offer: Array = []

var world: Node2D
var player
var hud
var rng := RandomNumberGenerator.new()
var _imp_intro_shown := false
var _shaman_intro_shown := false


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_input_map()
    rng.randomize()

    world = Node2D.new()
    world.name = "World"
    world.process_mode = Node.PROCESS_MODE_PAUSABLE
    add_child(world)

    var background := Sprite2D.new()
    background.name = "Background"
    background.texture = BACKGROUND
    background.centered = false
    world.add_child(background)

    player = PLAYER_SCENE.instantiate()
    player.position = Vector2(320.0, 180.0)
    world.add_child(player)
    player.z_index = 1

    hud = HUD_SCENE.instantiate()
    add_child(hud)
    hud.restart_requested.connect(_restart)
    hud.upgrade_chosen.connect(_on_upgrade_chosen)
    hud.resume_requested.connect(_resume)
    hud.menu_requested.connect(_return_to_menu)
    _update_hud()
    AudioManager.play_music("bgm")


func _process(delta: float) -> void:
    if state != State.PLAYING:
        return

    elapsed_time += delta
    time_left = maxf(0.0, MATCH_TIME - elapsed_time)

    if player.health <= 0.0:
        _set_result(false)
        return

    if not boss_spawned and time_left <= 0.0:
        _spawn_boss()

    if boss_spawned:
        _update_boss_adds(delta)
    else:
        _update_director(elapsed_time)
        spawn_timer -= delta
        if spawn_timer <= 0.0:
            if alive_enemies < MAX_ALIVE_ENEMIES:
                spawn_enemy(_pick_normal_kind(elapsed_time))
            spawn_timer = _current_spawn_interval(elapsed_time)

    _update_hud()


func _spawn_boss() -> void:
    boss_spawned = true
    boss = spawn_enemy("big_demon")
    boss.position = Vector2(320.0, 96.0)
    boss_add_timer = BOSS_ADD_INTERVAL
    hud.set_boss_phase(true)
    hud.set_boss_health(boss.health, boss.max_health)
    hud.show_notice("地牢领主降临！", 2.6)
    AudioManager.play_sfx("boss")


func _update_boss_adds(delta: float) -> void:
    boss_add_timer -= delta
    if boss_add_timer <= 0.0:
        if alive_enemies < BOSS_ADD_MAX_ALIVE:
            spawn_enemy("skeleton" if rng.randf() < 0.55 else "imp")
        boss_add_timer = BOSS_ADD_INTERVAL


func _update_director(elapsed: float) -> void:
    if not _imp_intro_shown and elapsed >= IMP_UNLOCK_TIME:
        _imp_intro_shown = true
        hud.show_notice("小恶魔加入战斗！")
    if not _shaman_intro_shown and elapsed >= SHAMAN_UNLOCK_TIME:
        _shaman_intro_shown = true
        hud.show_notice("兽人萨满加入战斗！")
    if not elite_spawned and elapsed >= ELITE_TIME:
        elite_spawned = true
        spawn_enemy("ogre")
        hud.show_notice("精英食人魔出现！")


func _pick_normal_kind(elapsed: float) -> String:
    var roll := rng.randf()
    if elapsed < IMP_UNLOCK_TIME:
        return "skeleton"
    if elapsed < SHAMAN_UNLOCK_TIME:
        return "imp" if roll < 0.25 else "skeleton"
    if elapsed < MIX_CHANGE_TIME:
        if roll < 0.55:
            return "skeleton"
        if roll < 0.80:
            return "imp"
        return "orc_shaman"
    if roll < 0.45:
        return "skeleton"
    if roll < 0.75:
        return "imp"
    return "orc_shaman"


func _current_spawn_interval(elapsed: float) -> float:
    return lerpf(
        SPAWN_START_INTERVAL,
        SPAWN_END_INTERVAL,
        clampf(elapsed / MATCH_TIME, 0.0, 1.0)
    )


func spawn_enemy(kind: String = "skeleton"):
    var enemy = ENEMY_SCENE.instantiate()
    enemy.setup(kind)
    enemy.position = _pick_spawn_position()
    enemy.player = player
    world.add_child(enemy)
    enemy.died.connect(_on_enemy_died)
    alive_enemies += 1
    return enemy


func _pick_spawn_position() -> Vector2:
    var pos := Vector2.ZERO
    for _attempt in range(8):
        var side := rng.randi_range(0, 3)
        match side:
            0:
                pos = Vector2(EDGE_LEFT, rng.randf_range(EDGE_TOP, EDGE_BOTTOM))
            1:
                pos = Vector2(EDGE_RIGHT, rng.randf_range(EDGE_TOP, EDGE_BOTTOM))
            2:
                pos = Vector2(rng.randf_range(EDGE_LEFT, EDGE_RIGHT), EDGE_TOP)
            _:
                pos = Vector2(rng.randf_range(EDGE_LEFT, EDGE_RIGHT), EDGE_BOTTOM)
        if pos.distance_to(player.global_position) >= MIN_SPAWN_DISTANCE:
            break
    return pos


func _on_enemy_died(enemy_kind: String, death_position: Vector2, xp_value: int) -> void:
    kills += 1
    alive_enemies = maxi(0, alive_enemies - 1)
    if xp_value > 0:
        spawn_xp_orb(death_position, xp_value)
    if enemy_kind == "big_demon":
        boss = null
        _set_result(true)
        return
    _update_hud()


func spawn_xp_orb(at_position: Vector2, value: int = 1) -> void:
    var orb = XP_ORB_SCENE.instantiate()
    orb.position = at_position
    orb.value = value
    orb.player = player
    world.add_child(orb)
    orb.collected.connect(_on_xp_collected)


func _on_xp_collected(value: int) -> void:
    if state == State.GAME_OVER or state == State.VICTORY:
        return
    xp += value
    var leveled_up := false
    while xp >= xp_to_next:
        xp -= xp_to_next
        level += 1
        pending_level_ups += 1
        xp_to_next = _xp_threshold(level)
        leveled_up = true
    if leveled_up:
        AudioManager.play_sfx("level_up")
    _update_hud()
    if pending_level_ups > 0 and state == State.PLAYING:
        _begin_upgrade()


func _xp_threshold(for_level: int) -> int:
    return 5 + (for_level - 1) * 5


func _begin_upgrade() -> void:
    state = State.UPGRADE
    get_tree().paused = true
    _offer_next_upgrade()


func _offer_next_upgrade() -> void:
    _current_offer.clear()
    var candidates: Array = []
    for upgrade_id in UPGRADE_ORDER:
        if int(upgrade_levels.get(upgrade_id, 0)) < int(UPGRADE_CAPS[upgrade_id]):
            candidates.append(upgrade_id)
    candidates.shuffle()
    var offers: Array = []
    for upgrade_id in candidates.slice(0, 3):
        _current_offer.append(upgrade_id)
        offers.append(_make_upgrade_offer(upgrade_id))
    while offers.size() < 3:
        _current_offer.append("emergency_heal")
        offers.append(_make_upgrade_offer("emergency_heal"))
    hud.show_upgrade(offers)


func _make_upgrade_offer(upgrade_id: String) -> Dictionary:
    var info: Dictionary = UPGRADE_INFO.get(upgrade_id, {"title": upgrade_id, "description": ""})
    var description: String = info["description"]
    if UPGRADE_CAPS.has(upgrade_id):
        var current_level := int(upgrade_levels.get(upgrade_id, 0))
        var cap := int(UPGRADE_CAPS[upgrade_id])
        description += "\n当前 Lv.%d / %d" % [current_level, cap]
    else:
        description += "\n可重复选择"
    return {
        "id": upgrade_id,
        "title": info["title"],
        "description": description,
    }


func _on_upgrade_chosen(upgrade_id: String) -> void:
    if state != State.UPGRADE:
        return
    if not _current_offer.has(upgrade_id):
        return
    if UPGRADE_CAPS.has(upgrade_id):
        upgrade_levels[upgrade_id] = int(upgrade_levels.get(upgrade_id, 0)) + 1
    player.apply_upgrade(upgrade_id)
    AudioManager.play_sfx("select")
    pending_level_ups = maxi(0, pending_level_ups - 1)
    hud.hide_upgrade()
    if pending_level_ups > 0:
        _offer_next_upgrade()
    else:
        state = State.PLAYING
        get_tree().paused = false
    _update_hud()


func _update_hud() -> void:
    if hud == null:
        return
    hud.set_health(player.health, player.max_health)
    hud.set_time(time_left)
    hud.set_kills(kills)
    hud.set_xp(float(xp), float(xp_to_next))
    hud.set_level(level)
    if boss != null and is_instance_valid(boss):
        hud.set_boss_health(boss.health, boss.max_health)


func _compute_score(victory: bool) -> int:
    var score := kills * SCORE_PER_KILL + int(elapsed_time)
    if victory:
        score += VICTORY_SCORE_BONUS
    return score


func _set_result(victory: bool) -> void:
    if state != State.PLAYING:
        return
    state = State.VICTORY if victory else State.GAME_OVER
    if victory:
        time_left = 0.0
    _update_hud()
    var score := _compute_score(victory)
    var records: Dictionary = SaveData.record_run(victory, kills, score, elapsed_time)
    AudioManager.stop_music()
    AudioManager.play_sfx("victory" if victory else "defeat")
    hud.show_result(victory, elapsed_time, kills, score, records)
    get_tree().paused = true


func _restart() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()


func _pause() -> void:
    if state != State.PLAYING:
        return
    state = State.PAUSED
    get_tree().paused = true
    hud.show_pause()


func _resume() -> void:
    if state != State.PAUSED:
        return
    state = State.PLAYING
    get_tree().paused = false
    hud.hide_pause()


func _return_to_menu() -> void:
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
        if state == State.PLAYING:
            _pause()
            get_viewport().set_input_as_handled()
            return
        if state == State.PAUSED:
            _resume()
            get_viewport().set_input_as_handled()
            return
    if state == State.UPGRADE:
        if event is InputEventKey and event.pressed and not event.echo:
            var index := -1
            match event.keycode:
                KEY_1:
                    index = 0
                KEY_2:
                    index = 1
                KEY_3:
                    index = 2
            if index >= 0 and index < _current_offer.size():
                _on_upgrade_chosen(_current_offer[index])
                get_viewport().set_input_as_handled()
        return
    if state != State.GAME_OVER and state != State.VICTORY:
        return
    if event is InputEventKey and event.pressed and not event.echo:
        if (
            event.keycode == KEY_ENTER
            or event.keycode == KEY_KP_ENTER
            or event.physical_keycode == KEY_R
        ):
            _restart()
            get_viewport().set_input_as_handled()


func _setup_input_map() -> void:
    _ensure_action("move_left", [KEY_A, KEY_LEFT])
    _ensure_action("move_right", [KEY_D, KEY_RIGHT])
    _ensure_action("move_up", [KEY_W, KEY_UP])
    _ensure_action("move_down", [KEY_S, KEY_DOWN])


func _ensure_action(action: StringName, keys: Array) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    for key in keys:
        var event := InputEventKey.new()
        event.physical_keycode = key
        if not InputMap.action_has_event(action, event):
            InputMap.action_add_event(action, event)
