extends Node

# Dev tool: captures the boss fight and the victory overlay.
# Run without --headless:
#   Godot_v4.8-stable_win64.exe --path <project> res://tests/capture_stage4.tscn --fixed-fps 60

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
    SaveData.save_path = "user://capture_stage4_save.json"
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
    main.kills = 126
    main.level = 8
    main.xp = 20
    main.xp_to_next = 40
    main.elapsed_time = 300.2
    main._update_hud()
    for _i in range(30):
        await get_tree().process_frame
        if main.boss_spawned:
            break
    if main.boss != null:
        main.boss.health = 780.0
        main.boss.global_position = Vector2(320.0, 112.0)
        main.boss._ring_cooldown = 0.0
        main._update_hud()
    main.spawn_enemy("skeleton").global_position = main.player.global_position + Vector2(-120.0, 30.0)
    main.spawn_enemy("imp").global_position = main.player.global_position + Vector2(115.0, 45.0)
    for offset in [Vector2(50.0, -12.0), Vector2(78.0, -4.0), Vector2(104.0, 6.0)]:
        var projectile = load("res://scenes/projectile.tscn").instantiate()
        projectile.position = main.player.global_position + offset
        projectile.direction = Vector2.RIGHT
        projectile.speed = 0.0
        main.world.add_child(projectile)
    await _wait_frames(8)
    await _capture("stage4_boss.png")

    if main.boss != null:
        main.boss.take_damage(999999.0)
    await _wait_frames(5)
    await _capture("stage4_victory.png")

    get_tree().paused = false
    SaveData.delete_save()
    get_tree().quit(0)
