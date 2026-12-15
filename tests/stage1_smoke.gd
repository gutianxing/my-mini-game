extends Node

# Headless smoke test for stage 1.
# Run with:
#   Godot_v4.8-stable_win64.exe --headless --path <project> res://tests/stage1_smoke.tscn --fixed-fps 60

const MainScript := preload("res://scripts/main.gd")

var _failures := 0


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    call_deferred("_run")


func _wait_frames(count: int) -> void:
    for _i in range(count):
        await get_tree().process_frame


func _check(condition: bool, message: String) -> void:
    if condition:
        print("[PASS] " + message)
    else:
        _failures += 1
        print("[FAIL] " + message)


func _new_main():
    var main = load("res://scenes/main.tscn").instantiate()
    add_child(main)
    return main


func _clear_projectiles(main) -> void:
    for child in main.world.get_children():
        if child is Area2D:
            child.queue_free()


func _find_enemy(main):
    for child in main.world.get_children():
        if child is CharacterBody2D and child != main.player:
            return child
    return null


func _run() -> void:
    SaveData.save_path = "user://stage1_test_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()

    var main = _new_main()
    await _wait_frames(3)

    _check(main.state == MainScript.State.PLAYING, "starts in PLAYING state")
    _check(main.player != null and main.hud != null, "player and HUD exist")
    _check(is_equal_approx(main.player.health, 100.0), "player starts with 100 HP")
    _check(not get_tree().paused, "scene tree is not paused at start")
    _check(
        InputMap.has_action("move_left")
        and InputMap.has_action("move_right")
        and InputMap.has_action("move_up")
        and InputMap.has_action("move_down"),
        "movement input actions are registered"
    )

    # Keep random spawning out of the way for deterministic checks.
    main.spawn_timer = 9999.0
    main.xp_to_next = 999999

    var start_x: float = main.player.global_position.x
    Input.action_press("move_right")
    await _wait_frames(30)
    Input.action_release("move_right")
    _check(main.player.global_position.x > start_x + 10.0, "move_right moves the player right")

    await _wait_frames(50)
    var projectile_count := 0
    for child in main.world.get_children():
        if child is Area2D:
            projectile_count += 1
    _check(projectile_count > 0, "auto-fire creates player projectiles")

    # Stop firing before the deterministic enemy checks.
    main.player.fire_cooldown = 9999.0
    _clear_projectiles(main)
    await _wait_frames(2)

    # Skeleton contact damage (position the skeleton on top of the player).
    main.kills = 0
    main.player.health = 100.0
    main.player.invuln_timer = 0.0
    main.spawn_enemy("skeleton")
    await _wait_frames(1)
    var contact_skeleton = _find_enemy(main)
    _check(contact_skeleton != null, "spawning adds one skeleton")
    if contact_skeleton != null:
        contact_skeleton.global_position = main.player.global_position
    await _wait_frames(2)
    _check(is_equal_approx(main.player.health, 90.0), "skeleton contact deals 10 damage")
    if contact_skeleton != null:
        contact_skeleton.take_damage(999.0)
    await _wait_frames(2)
    _check(main.kills == 1, "killing a skeleton increments the kill count")
    _check(main.alive_enemies == 0, "killing a skeleton decrements the alive count")

    # Direct damage + invulnerability frames.
    main.player.health = 100.0
    main.player.invuln_timer = 0.0
    main.player.take_damage(10.0)
    _check(is_equal_approx(main.player.health, 90.0), "damage reduces HP from 100 to 90")
    main.player.take_damage(10.0)
    _check(is_equal_approx(main.player.health, 90.0), "invulnerability frames block the second hit")
    main.player.health = 100.0
    main.player.invuln_timer = 0.0

    # Player projectile hits a skeleton through the physics layers.
    main.spawn_enemy("skeleton")
    await _wait_frames(2)
    var hit_skeleton = _find_enemy(main)
    _check(hit_skeleton != null, "skeleton node exists")
    if hit_skeleton != null:
        hit_skeleton.global_position = main.player.global_position + Vector2(110.0, 0.0)
        var projectile = load("res://scenes/projectile.tscn").instantiate()
        projectile.direction = Vector2.RIGHT
        projectile.speed = 340.0
        projectile.damage = 12.0
        projectile.position = hit_skeleton.global_position + Vector2(-40.0, 0.0)
        main.world.add_child(projectile)
        await _wait_frames(20)
        _check(
            is_instance_valid(hit_skeleton) and hit_skeleton.health <= 18.0,
            "player projectile hits a skeleton for 12 damage"
        )
        if is_instance_valid(hit_skeleton):
            hit_skeleton.take_damage(999.0)
    await _wait_frames(2)
    _check(main.alive_enemies == 0, "alive count is zero after the projectile test")

    main.elapsed_time = MainScript.MATCH_TIME - 0.02
    await _wait_frames(5)
    _check(main.boss_spawned and main.boss != null, "timer reaching zero spawns the boss")
    _check(main.state == MainScript.State.PLAYING, "run continues into the boss fight")
    if main.boss != null:
        main.boss.take_damage(999999.0)
    await _wait_frames(3)
    _check(main.state == MainScript.State.VICTORY, "defeating the boss enters the VICTORY state")
    _check(get_tree().paused, "tree is paused on VICTORY")
    _check(main.hud._overlay.visible, "result overlay is visible on VICTORY")

    get_tree().paused = false
    main.queue_free()
    await _wait_frames(3)

    main = _new_main()
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main.xp_to_next = 999999
    main.player.fire_cooldown = 9999.0
    main.player.invuln_timer = 0.0
    main.player.take_damage(999.0)
    await _wait_frames(3)
    _check(main.state == MainScript.State.GAME_OVER, "reaching zero HP enters the GAME_OVER state")
    _check(get_tree().paused, "tree is paused on GAME_OVER")
    _check(main.hud._overlay.visible, "result overlay is visible on GAME_OVER")
    _check(main.hud._title_label.text == "你倒下了", "game-over title is shown")

    get_tree().paused = false
    SaveData.delete_save()
    AudioManager.shutdown()
    await _wait_frames(2)
    print("STAGE1_SMOKE_OK" if _failures == 0 else "STAGE1_SMOKE_FAILED: %d" % _failures)
    get_tree().quit(0 if _failures == 0 else 1)
