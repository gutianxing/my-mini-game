extends Node

# Step 6: simple automated playtest bot.
# It kites enemies, aims at the nearest one, and picks upgrades by priority.
# Run with:
#   Godot_v4.8-stable_win64.exe --headless --path <project> --fixed-fps 60 res://tests/playtest_bot.tscn

const MainScript := preload("res://scripts/main.gd")
const MAX_FRAMES := 60 * 420
const UPGRADE_PRIORITY := {
    "damage": 5,
    "fire_rate": 4,
    "multishot": 4,
    "vitality": 3,
    "emergency_heal": 1,
}

var _frames := 0
var _picked: Array[String] = []


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    call_deferred("_run")


func _wait_frames(count: int) -> void:
    for _i in range(count):
        await get_tree().process_frame


func _release_moves() -> void:
    for action in ["move_left", "move_right", "move_up", "move_down"]:
        Input.action_release(action)


func _set_move(direction: Vector2) -> void:
    _release_moves()
    if direction.length() < 0.05:
        return
    var normalized := direction.normalized()
    if normalized.x < -0.35:
        Input.action_press("move_left")
    elif normalized.x > 0.35:
        Input.action_press("move_right")
    if normalized.y < -0.35:
        Input.action_press("move_up")
    elif normalized.y > 0.35:
        Input.action_press("move_down")


func _enemies(main) -> Array:
    var result := []
    for child in main.world.get_children():
        if child is CharacterBody2D and child != main.player and is_instance_valid(child):
            result.append(child)
    return result


func _nearest_xp_orb(main, from_position: Vector2):
    var nearest = null
    var nearest_distance := 1e9
    for child in main.world.get_children():
        if child is CharacterBody2D or not (child is Node2D):
            continue
        if child.get("value") == null:
            continue
        var distance := from_position.distance_to(child.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = child
    return nearest


func _pick_upgrade(offers: Array) -> String:
    var best_id: String = offers[0]
    var best_score := -1
    for upgrade_id in offers:
        var score := int(UPGRADE_PRIORITY.get(upgrade_id, 0))
        if score > best_score:
            best_score = score
            best_id = upgrade_id
    return best_id


func _run() -> void:
    SaveData.save_path = "user://stage6_bot_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()

    var main = load("res://scenes/main.tscn").instantiate()
    add_child(main)
    await _wait_frames(3)
    main.player.aim_override_active = true
    main.rng.seed = 20261215

    while _frames < MAX_FRAMES:
        if main.state == MainScript.State.UPGRADE:
            if main._current_offer.size() > 0:
                var choice := _pick_upgrade(main._current_offer)
                _picked.append(choice)
                main._on_upgrade_chosen(choice)
            await get_tree().process_frame
            _frames += 1
            continue
        if main.state == MainScript.State.GAME_OVER or main.state == MainScript.State.VICTORY:
            break
        if main.state == MainScript.State.PLAYING:
            var enemies := _enemies(main)
            var player_position: Vector2 = main.player.global_position
            var center := Vector2(320.0, 180.0)
            var nearest = null
            var nearest_distance := 1e9
            var repulsion := Vector2.ZERO
            for enemy in enemies:
                var to_enemy: Vector2 = enemy.global_position - player_position
                var distance := to_enemy.length()
                if distance < nearest_distance:
                    nearest_distance = distance
                    nearest = enemy
                if distance < 160.0 and distance > 0.01:
                    var weight := (160.0 - distance) / 160.0
                    repulsion += -to_enemy / distance * weight

            var move_direction := Vector2.ZERO
            if nearest != null and nearest_distance < 180.0:
                var away: Vector2 = (player_position - nearest.global_position).normalized()
                var tangent := Vector2(-away.y, away.x)
                if tangent.dot(center - player_position) < 0.0:
                    tangent = -tangent
                move_direction = away + tangent * 0.7 + repulsion * 1.2
            else:
                var orb = _nearest_xp_orb(main, player_position)
                if orb != null:
                    move_direction = orb.global_position - player_position
                else:
                    move_direction = center - player_position
            if player_position.x < 60.0 or player_position.x > 580.0 or player_position.y < 60.0 or player_position.y > 300.0:
                move_direction += (center - player_position).normalized() * 1.5
            _set_move(move_direction)

            if nearest != null:
                main.player.aim_override_target = nearest.global_position
            else:
                main.player.aim_override_target = player_position + Vector2(1.0, 0.0)

        await get_tree().process_frame
        _frames += 1

    _release_moves()
    main.player.aim_override_active = false
    var outcome := "timeout"
    if main.state == MainScript.State.VICTORY:
        outcome = "victory"
    elif main.state == MainScript.State.GAME_OVER:
        outcome = "defeat"
    var boss_hp := -1.0
    if main.boss != null and is_instance_valid(main.boss):
        boss_hp = main.boss.health
    print(
        "PLAYTEST_BOT_RESULT outcome=%s elapsed=%.2f kills=%d level=%d hp=%.1f boss_spawned=%s boss_hp=%.1f upgrades=%s"
        % [outcome, main.elapsed_time, main.kills, main.level, main.player.health, str(main.boss_spawned), boss_hp, str(_picked)]
    )
    get_tree().paused = false
    SaveData.delete_save()
    AudioManager.shutdown()
    await _wait_frames(2)
    get_tree().quit(0)
