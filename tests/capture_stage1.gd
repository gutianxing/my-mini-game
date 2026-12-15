extends Node

# Dev tool: opens the game, prepares a representative scene, and saves screenshots
# to docs/screenshots/. Run without --headless:
#   Godot_v4.8-stable_win64.exe --path <project> res://tests/capture_stage1.tscn --fixed-fps 60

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
    var error := image.save_png(path)
    if error != OK:
        push_error("Failed to save screenshot: " + path)
    else:
        print("saved ", path)


func _run() -> void:
    SaveData.save_path = "user://capture_stage1_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

    var main = load("res://scenes/main.tscn").instantiate()
    add_child(main)
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main._imp_intro_shown = true
    main._shaman_intro_shown = true
    main.elite_spawned = true
    main.elapsed_time = 137.0
    main.kills = 12
    main._update_hud()

    main.spawn_enemy("skeleton")
    await _wait_frames(1)
    for child in main.world.get_children():
        if child is CharacterBody2D and child != main.player:
            child.global_position = main.player.global_position + Vector2(105.0, -18.0)
            break

    # A few frozen projectiles so the screenshot shows the magic bolts clearly.
    for offset in [Vector2(46, -12), Vector2(70, -4), Vector2(92, 4)]:
        var projectile = load("res://scenes/projectile.tscn").instantiate()
        projectile.position = main.player.global_position + offset
        projectile.direction = Vector2.RIGHT
        projectile.speed = 0.0
        main.world.add_child(projectile)

    await _wait_frames(15)
    await _capture("stage1_gameplay.png")

    main.player.invuln_timer = 0.0
    main.player.take_damage(999.0)
    await _wait_frames(5)
    await _capture("stage1_gameover.png")

    get_tree().paused = false
    SaveData.delete_save()
    get_tree().quit(0)
