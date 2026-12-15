extends Node

# Dev tool: stages an XP/level HUD gameplay frame and the three-choice upgrade overlay.
# Run without --headless:
#   Godot_v4.8-stable_win64.exe --path <project> res://tests/capture_stage3.tscn --fixed-fps 60

const OUT_DIR := "res://docs/screenshots/"


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    call_deferred("_run")


func _wait_frames(count: int) -> void:
    for _i in range(count):
        await get_tree().process_frame


func _capture(file_name: String) -> void:
    await RenderingServer.frame_post_draw
    var image := get_viewport().get_texture().get_image()
    var path := ProjectSettings.globalize_path(OUT_DIR + file_name)
    image.save_png(path)
    print("saved ", path)


func _run() -> void:
    SaveData.save_path = "user://capture_stage3_save.json"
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
    main.elapsed_time = 128.0
    main.kills = 27
    main.level = 4
    main.xp = 12
    main.xp_to_next = 20
    main._update_hud()

    main.spawn_enemy("skeleton").global_position = main.player.global_position + Vector2(-110.0, -20.0)
    main.spawn_enemy("imp").global_position = main.player.global_position + Vector2(100.0, -30.0)
    main.spawn_enemy("orc_shaman").global_position = main.player.global_position + Vector2(140.0, 40.0)
    for offset in [Vector2(90.0, 70.0), Vector2(-85.0, 75.0), Vector2(30.0, 95.0), Vector2(-25.0, -95.0)]:
        main.spawn_xp_orb(main.player.global_position + offset, 1)

    await _wait_frames(10)
    await _capture("stage3_gameplay.png")

    main._begin_upgrade()
    await _wait_frames(5)
    await _capture("stage3_upgrade.png")

    get_tree().paused = false
    SaveData.delete_save()
    get_tree().quit(0)
