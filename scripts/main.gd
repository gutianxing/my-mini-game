extends Node2D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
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

enum State { PLAYING, GAME_OVER, VICTORY }

var state: State = State.PLAYING
var time_left := MATCH_TIME
var kills := 0
var alive_enemies := 0
var spawn_timer := FIRST_SPAWN_DELAY
var elite_spawned := false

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
    _update_hud()


func _process(delta: float) -> void:
    if state != State.PLAYING:
        return

    time_left = maxf(0.0, time_left - delta)

    if player.health <= 0.0:
        _set_result(false)
        return
    if time_left <= 0.0:
        _set_result(true)
        return

    var elapsed := MATCH_TIME - time_left
    _update_director(elapsed)

    spawn_timer -= delta
    if spawn_timer <= 0.0:
        if alive_enemies < MAX_ALIVE_ENEMIES:
            spawn_enemy(_pick_normal_kind(elapsed))
        spawn_timer = _current_spawn_interval()

    _update_hud()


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


func _current_spawn_interval() -> float:
    var elapsed := MATCH_TIME - time_left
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


func _on_enemy_died() -> void:
    kills += 1
    alive_enemies = maxi(0, alive_enemies - 1)
    _update_hud()


func _update_hud() -> void:
    if hud == null:
        return
    hud.set_health(player.health, player.max_health)
    hud.set_time(time_left)
    hud.set_kills(kills)


func _set_result(victory: bool) -> void:
    if state != State.PLAYING:
        return
    state = State.VICTORY if victory else State.GAME_OVER
    if victory:
        time_left = 0.0
    _update_hud()
    var survived := MATCH_TIME - time_left
    hud.show_result(victory, survived, kills)
    get_tree().paused = true


func _restart() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()


func _unhandled_input(event: InputEvent) -> void:
    if state == State.PLAYING:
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
