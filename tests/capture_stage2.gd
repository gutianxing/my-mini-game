extends Node

# Dev tool: opens the game, stages the stage-2 enemy roster and saves a screenshot.
# Run without --headless:
#   Godot_v4.8-stable_win64.exe --path <project> res://tests/capture_stage2.tscn --fixed-fps 60

const OUT_DIR := "res://docs/screenshots/"


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    call_deferred("_run")


func _wait_frames(count: int) -> void:
    for _i in range(count):
        await get_tree().process_frame


func _run() -> void:
    SaveData.save_path = "user://capture_stage2_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

    var main = load("res://scenes/main.tscn").instantiate()
    add_child(main)
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main.player.fire_cooldown = 9999.0
    main._imp_intro_shown = true
    main._shaman_intro_shown = true
    main.elite_spawned = true
    main.elapsed_time = 132.0
    main.kills = 18
    main._update_hud()

    var offsets := {
        "skeleton": Vector2(-110.0, -20.0),
        "imp": Vector2(100.0, -30.0),
        "orc_shaman": Vector2(140.0, 40.0),
        "ogre": Vector2(-90.0, 60.0),
    }
    for kind in offsets.keys():
        var enemy = main.spawn_enemy(kind)
        enemy.global_position = main.player.global_position + offsets[kind]

    for offset in [Vector2(46.0, -12.0), Vector2(70.0, -4.0), Vector2(92.0, 4.0)]:
        var projectile = load("res://scenes/projectile.tscn").instantiate()
        projectile.position = main.player.global_position + offset
        projectile.direction = Vector2.RIGHT
        projectile.speed = 0.0
        main.world.add_child(projectile)

    var enemy_projectile = load("res://scenes/enemy_projectile.tscn").instantiate()
    enemy_projectile.position = main.player.global_position + Vector2(36.0, 18.0)
    enemy_projectile.direction = Vector2.LEFT
    enemy_projectile.speed = 0.0
    main.world.add_child(enemy_projectile)

    main.hud.show_notice("精英食人魔出现！", 3.0)
    await _wait_frames(10)
    await RenderingServer.frame_post_draw
    var image := get_viewport().get_texture().get_image()
    var path := ProjectSettings.globalize_path(OUT_DIR + "stage2_gameplay.png")
    image.save_png(path)
    print("saved ", path)

    get_tree().paused = false
    SaveData.delete_save()
    get_tree().quit(0)
