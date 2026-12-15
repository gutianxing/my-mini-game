extends Node

# Dev tool: captures the main menu, settings panel, and pause overlay.
# Run without --headless:
#   Godot_v4.8-stable_win64.exe --path <project> res://tests/capture_stage5.tscn --fixed-fps 60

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
    SaveData.save_path = "user://capture_stage5_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()
    SaveData.data["best_kills"] = 127
    SaveData.data["best_score"] = 2070
    SaveData.data["fastest_victory"] = 301.0
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

    var menu = load("res://scenes/menu.tscn").instantiate()
    add_child(menu)
    await _wait_frames(20)
    await _capture("stage5_menu.png")
    menu._on_settings_pressed()
    await _wait_frames(5)
    await _capture("stage5_settings.png")
    menu._on_settings_back_pressed()
    await _wait_frames(2)
    menu.queue_free()
    await _wait_frames(4)

    var main = load("res://scenes/main.tscn").instantiate()
    add_child(main)
    await _wait_frames(10)
    main.spawn_timer = 9999.0
    main.player.fire_cooldown = 9999.0
    main._imp_intro_shown = true
    main._shaman_intro_shown = true
    main.elite_spawned = true
    main.elapsed_time = 137.0
    main.kills = 26
    main.level = 4
    main.xp = 12
    main.xp_to_next = 20
    main._update_hud()
    await _wait_frames(5)
    main._pause()
    await _wait_frames(5)
    await _capture("stage5_pause.png")

    get_tree().paused = false
    SaveData.delete_save()
    AudioManager.shutdown()
    await _wait_frames(2)
    get_tree().quit(0)
