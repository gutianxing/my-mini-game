extends Node

# Headless smoke test for stage 4 (boss fight, victory, score, save data).
# Run with:
#   Godot_v4.8-stable_win64.exe --headless --path <project> res://tests/stage4_smoke.tscn --fixed-fps 60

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


func _count_enemy_projectiles(main) -> int:
    var count := 0
    for child in main.world.get_children():
        if child is Area2D and child.collision_mask == 1:
            count += 1
    return count


func _run() -> void:
    SaveData.save_path = "user://stage4_test_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()

    var main = _new_main()
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main.xp_to_next = 999999
    main.player.fire_cooldown = 9999.0

    main.elapsed_time = MainScript.MATCH_TIME - 0.02
    for _i in range(10):
        await get_tree().process_frame
        if main.boss_spawned:
            break
    _check(main.boss_spawned and main.boss != null, "5:00 spawns the boss")
    if main.boss == null:
        get_tree().paused = false
        SaveData.delete_save()
        print("STAGE4_SMOKE_FAILED: no boss")
        get_tree().quit(1)
        return

    _check(main.boss.kind == "big_demon", "boss is big_demon")
    _check(is_equal_approx(main.boss.max_health, 1200.0), "boss has configured health")
    _check(main.state == MainScript.State.PLAYING, "game continues during the boss fight")
    _check(main.hud._boss_phase and main.hud._boss_bar.visible, "boss health bar is shown")
    _check(main.hud._time_label.text == "BOSS", "timer display switches to BOSS")
    _check(
        main.hud._notice_label.visible and main.hud._notice_label.text == "地牢领主降临！",
        "boss arrival notice is shown"
    )

    await _wait_frames(3)
    var boss_count := 0
    for child in main.world.get_children():
        if child is CharacterBody2D and child != main.player and child.get("kind") == "big_demon":
            boss_count += 1
    _check(boss_count == 1, "only one boss exists")

    main.boss._ring_cooldown = 0.0
    await _wait_frames(3)
    _check(
        _count_enemy_projectiles(main) >= main.boss.ring_bullet_count,
        "boss fires a ring of projectiles"
    )

    main.boss.global_position = main.player.global_position + Vector2(160.0, 0.0)
    main.boss._dash_cooldown = 0.0
    main.boss._dash_time_left = 0.0
    await _wait_frames(2)
    _check(main.boss._dash_time_left > 0.0, "boss starts a dash")

    main.boss.health = 600.0
    main._update_hud()
    _check(is_equal_approx(main.hud._boss_bar.value, 600.0), "boss health bar follows boss HP")

    var alive_before: int = main.alive_enemies
    main.boss_add_timer = 0.0
    await _wait_frames(2)
    _check(main.alive_enemies == alive_before + 1, "boss phase periodically spawns an add")

    main.boss.take_damage(999999.0)
    await _wait_frames(3)
    _check(main.state == MainScript.State.VICTORY, "defeating the boss enters VICTORY")
    _check(get_tree().paused, "tree is paused after victory")
    _check(main.hud._overlay.visible, "victory overlay is visible")
    _check(main.hud._title_label.text == "胜利！", "victory title is shown")
    _check(main.hud._summary_label.text.contains("得分"), "result shows the score")
    _check(main.hud._record_label.visible, "new-record line is visible on the first win")
    _check(int(SaveData.data["best_kills"]) == main.kills, "best kills is saved")
    _check(int(SaveData.data["best_score"]) == main._compute_score(true), "best score is saved")
    _check(float(SaveData.data["fastest_victory"]) > 0.0, "fastest victory time is saved")
    _check(
        float(SaveData.data["fastest_victory"]) <= main.elapsed_time + 0.001,
        "fastest victory time matches the run"
    )
    _check(FileAccess.file_exists(SaveData.save_path), "save file is written to disk")

    var loaded = load("res://scripts/save_data.gd").new()
    loaded.save_path = SaveData.save_path
    loaded.load_data()
    _check(
        int(loaded.data["best_score"]) == int(SaveData.data["best_score"]),
        "saved data reloads from disk"
    )
    loaded.free()

    var previous_fastest: float = float(SaveData.data["fastest_victory"])
    get_tree().paused = false
    main.queue_free()
    await _wait_frames(3)

    main = _new_main()
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main.xp_to_next = 999999
    main.player.fire_cooldown = 9999.0
    main.elapsed_time = 42.0
    main.kills = 99
    main.player.invuln_timer = 0.0
    main.player.take_damage(9999.0)
    await _wait_frames(3)
    _check(main.state == MainScript.State.GAME_OVER, "player death enters GAME_OVER")
    _check(main.hud._title_label.text == "你倒下了", "game-over title is shown during the defeat test")
    _check(
        is_equal_approx(float(SaveData.data["fastest_victory"]), previous_fastest),
        "defeat does not change fastest victory"
    )
    _check(int(SaveData.data["best_kills"]) == 99, "defeat can still update best kills")
    _check(
        int(SaveData.data["best_score"]) == main._compute_score(false),
        "defeat score is saved"
    )

    get_tree().paused = false
    SaveData.delete_save()
    AudioManager.shutdown()
    await _wait_frames(2)
    print("STAGE4_SMOKE_OK" if _failures == 0 else "STAGE4_SMOKE_FAILED: %d" % _failures)
    get_tree().quit(0 if _failures == 0 else 1)
