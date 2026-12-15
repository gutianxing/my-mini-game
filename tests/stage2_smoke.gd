extends Node

# Headless smoke test for stage 2 (enemy roster, ranged attack, elite, wave schedule).
# Run with:
#   Godot_v4.8-stable_win64.exe --headless --path <project> res://tests/stage2_smoke.tscn --fixed-fps 60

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


func _find_enemy(main, kind: String):
    for child in main.world.get_children():
        if child is CharacterBody2D and child != main.player and child.get("kind") == kind:
            return child
    return null


func _run() -> void:
    SaveData.save_path = "user://stage2_test_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()

    var main = _new_main()
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main.xp_to_next = 999999
    main.player.fire_cooldown = 9999.0

    # Every enemy kind spawns with its configured stats.
    var expectations := {
        "skeleton": {"health": 30.0, "speed": 55.0, "contact": 10.0},
        "imp": {"health": 15.0, "speed": 105.0, "contact": 6.0},
        "orc_shaman": {"health": 25.0, "speed": 45.0, "contact": 0.0},
        "ogre": {"health": 250.0, "speed": 45.0, "contact": 18.0},
    }
    for kind in expectations.keys():
        var enemy = main.spawn_enemy(kind)
        await _wait_frames(1)
        _check(enemy != null and enemy.kind == kind, "%s can be spawned" % kind)
        if enemy != null:
            _check(is_equal_approx(enemy.health, expectations[kind]["health"]), "%s health matches config" % kind)
            _check(is_equal_approx(enemy.speed, expectations[kind]["speed"]), "%s speed matches config" % kind)
            _check(is_equal_approx(enemy.contact_damage, expectations[kind]["contact"]), "%s contact damage matches config" % kind)
            enemy.take_damage(9999.0)
        await _wait_frames(2)
    _check(main.alive_enemies == 0, "test enemies are removed after being killed")

    _clear_projectiles(main)
    await _wait_frames(2)

    # Orc shaman fires an enemy projectile that damages the player.
    main.player.health = 100.0
    main.player.invuln_timer = 0.0
    var shaman = main.spawn_enemy("orc_shaman")
    await _wait_frames(1)
    if shaman != null:
        shaman.global_position = main.player.global_position + Vector2(100.0, 0.0)
        shaman._fire_cooldown = 0.0
    var enemy_projectile_seen := false
    for _i in range(120):
        await get_tree().process_frame
        for child in main.world.get_children():
            if child is Area2D and child.collision_mask == 1:
                enemy_projectile_seen = true
                break
        if enemy_projectile_seen and main.player.health < 100.0:
            break
    _check(enemy_projectile_seen, "orc_shaman fires an enemy projectile")
    _check(main.player.health <= 92.0, "enemy projectile damages the player")
    if is_instance_valid(shaman):
        shaman.take_damage(9999.0)
    _clear_projectiles(main)
    await _wait_frames(2)

    # Elite ogre appears at 2:30 elapsed, with a notice, and only once.
    main.elapsed_time = MainScript.ELITE_TIME
    await _wait_frames(3)
    _check(main.elite_spawned, "elite flag is set at 2:30 elapsed")
    var ogre = _find_enemy(main, "ogre")
    _check(ogre != null, "elite ogre is spawned")
    if ogre != null:
        _check(
            main.hud._notice_label.visible and main.hud._notice_label.text == "精英食人魔出现！",
            "elite notice is shown"
        )
    await _wait_frames(10)
    var ogre_count := 0
    for child in main.world.get_children():
        if child is CharacterBody2D and child != main.player and child.get("kind") == "ogre":
            ogre_count += 1
    _check(ogre_count == 1, "elite ogre spawns only once")

    # Wave composition sanity.
    main.rng.seed = 20261215
    _check(main._pick_normal_kind(10.0) == "skeleton", "before 0:20 only skeletons are chosen")
    var early := {}
    for _i in range(50):
        early[main._pick_normal_kind(35.0)] = true
    _check(
        early.has("skeleton") and early.has("imp") and not early.has("orc_shaman") and not early.has("ogre"),
        "0:20-1:00 chooses skeleton/imp only"
    )
    var mid := {}
    for _i in range(80):
        mid[main._pick_normal_kind(75.0)] = true
    _check(
        mid.has("skeleton") and mid.has("imp") and mid.has("orc_shaman") and not mid.has("ogre"),
        "after 1:00 chooses all three normal kinds"
    )

    get_tree().paused = false
    SaveData.delete_save()
    AudioManager.shutdown()
    await _wait_frames(2)
    print("STAGE2_SMOKE_OK" if _failures == 0 else "STAGE2_SMOKE_FAILED: %d" % _failures)
    get_tree().quit(0 if _failures == 0 else 1)
