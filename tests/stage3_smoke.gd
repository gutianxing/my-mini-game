extends Node

# Headless smoke test for stage 3 (XP orbs, level-up pause, three-choice upgrades).
# Run with:
#   Godot_v4.8-stable_win64.exe --headless --path <project> res://tests/stage3_smoke.tscn --fixed-fps 60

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


func _run() -> void:
    SaveData.save_path = "user://stage3_test_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()

    var main = _new_main()
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main.player.fire_cooldown = 9999.0

    # Enemy death drops an XP orb; collecting it adds XP.
    var skeleton = main.spawn_enemy("skeleton")
    skeleton.global_position = main.player.global_position + Vector2(20.0, 0.0)
    await _wait_frames(1)
    skeleton.take_damage(9999.0)
    var orb_seen := false
    var xp_gained := false
    for _i in range(120):
        await get_tree().process_frame
        for child in main.world.get_children():
            if child is Node2D and child.has_method("get") and child.get("value") != null and not (child is CharacterBody2D):
                orb_seen = true
        if main.xp > 0 or main.level > 1:
            xp_gained = true
            break
    _check(orb_seen, "enemy death creates an XP orb")
    _check(xp_gained, "collecting the XP orb increases XP")

    # Collecting enough XP raises the level and opens a paused three-choice upgrade.
    main.spawn_xp_orb(main.player.global_position + Vector2(10.0, 0.0), 4)
    for _i in range(120):
        await get_tree().process_frame
        if main.state == MainScript.State.UPGRADE:
            break
    _check(main.level == 2, "reaching the XP threshold raises the level")
    _check(main.state == MainScript.State.UPGRADE, "level-up enters the UPGRADE state")
    _check(get_tree().paused, "tree is paused during the upgrade choice")
    _check(main.hud._upgrade_overlay.visible, "upgrade overlay is visible")
    _check(main.hud._upgrade_cards.get_child_count() == 3, "upgrade overlay shows three cards")
    _check(main._current_offer.size() == 3, "three upgrade options are offered")

    var chosen_id: String = main._current_offer[0]
    var count_before := int(main.upgrade_levels.get(chosen_id, 0))
    main._on_upgrade_chosen(chosen_id)
    await _wait_frames(2)
    _check(main.state == MainScript.State.PLAYING, "choosing an upgrade resumes the game")
    _check(not get_tree().paused, "tree is unpaused after choosing")
    _check(not main.hud._upgrade_overlay.visible, "upgrade overlay hides after choosing")
    if chosen_id == "emergency_heal":
        _check(int(main.upgrade_levels.get(chosen_id, 0)) == count_before, "emergency heal is not counted as a normal upgrade")
    else:
        _check(int(main.upgrade_levels.get(chosen_id, 0)) == count_before + 1, "chosen upgrade level is recorded")

    # Player upgrade effects.
    var p = main.player
    var rate_before: float = p.fire_rate
    p.apply_upgrade("fire_rate")
    _check(is_equal_approx(p.fire_rate, rate_before * 1.15), "fire_rate upgrade multiplies fire rate")
    var damage_before: float = p.projectile_damage
    p.apply_upgrade("damage")
    _check(is_equal_approx(p.projectile_damage, damage_before * 1.25), "damage upgrade multiplies projectile damage")
    var count_before_proj: int = p.projectile_count
    p.apply_upgrade("multishot")
    _check(p.projectile_count == count_before_proj + 1, "multishot upgrade adds one projectile")
    var max_hp_before: float = p.max_health
    p.apply_upgrade("vitality")
    _check(is_equal_approx(p.max_health, max_hp_before + 20.0), "vitality upgrade raises max HP by 20")
    p.health = 50.0
    p.max_health = 120.0
    p.apply_upgrade("emergency_heal")
    _check(is_equal_approx(p.health, 86.0), "emergency heal restores 30% of max HP")

    # Multishot actually creates multiple projectiles.
    for child in main.world.get_children():
        if child is Area2D:
            child.queue_free()
    await _wait_frames(2)
    p.fire_cooldown = 0.0
    await _wait_frames(3)
    var player_projectiles := 0
    for child in main.world.get_children():
        if child is Area2D and child.collision_mask == 2:
            player_projectiles += 1
    _check(player_projectiles >= 2, "multishot fires more than one projectile per shot")

    get_tree().paused = false
    main.queue_free()
    await _wait_frames(3)

    # Multiple queued level-ups: one choice per pending level, then resume.
    main = _new_main()
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main.player.fire_cooldown = 9999.0
    main.spawn_xp_orb(main.player.global_position, 15)
    for _i in range(120):
        await get_tree().process_frame
        if main.state == MainScript.State.UPGRADE:
            break
    _check(main.level == 3, "15 XP from level 1 reaches level 3")
    _check(main.pending_level_ups == 2, "large XP gain queues two level-ups")
    _check(main.hud._level_label.text == "等级 3", "HUD level label updates to level 3")
    main._on_upgrade_chosen(main._current_offer[0])
    await _wait_frames(1)
    _check(main.state == MainScript.State.UPGRADE and get_tree().paused, "queued level-up keeps the game paused")
    _check(main.pending_level_ups == 1, "pending level count decrements after one choice")
    main._on_upgrade_chosen(main._current_offer[0])
    await _wait_frames(1)
    _check(main.state == MainScript.State.PLAYING and not get_tree().paused, "second choice resumes the game")

    get_tree().paused = false
    SaveData.delete_save()
    AudioManager.shutdown()
    await _wait_frames(2)
    print("STAGE3_SMOKE_OK" if _failures == 0 else "STAGE3_SMOKE_FAILED: %d" % _failures)
    get_tree().quit(0 if _failures == 0 else 1)
