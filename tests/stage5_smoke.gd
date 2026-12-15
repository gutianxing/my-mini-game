extends Node

# Headless smoke test for stage 5 (menu, settings, pause, bundled assets).
# Run with:
#   Godot_v4.8-stable_win64.exe --headless --path <project> res://tests/stage5_smoke.tscn --fixed-fps 60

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


func _run() -> void:
    SaveData.save_path = "user://stage5_test_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()

    _check(
        ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/menu.tscn",
        "project starts at the main menu"
    )
    _check(FileAccess.file_exists("res://assets/fonts/NotoSansSC-Variable.ttf"), "bundled body font exists")
    _check(FileAccess.file_exists("res://assets/fonts/ZCOOLKuaiLe-Regular.ttf"), "bundled title font exists")
    _check(FileAccess.file_exists("res://assets/audio/bgm/bgm_dungeon.wav"), "BGM file exists")
    _check(FileAccess.file_exists("res://assets/audio/sfx/shoot.ogg"), "SFX files exist")
    _check(
        AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("SFX") >= 0,
        "audio buses exist"
    )

    SaveData.update_setting("music_volume", 0.3)
    await _wait_frames(1)
    _check(
        is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), linear_to_db(0.3)),
        "music bus volume follows SaveData"
    )
    SaveData.update_setting("master_volume", 0.5)
    await _wait_frames(1)
    _check(
        is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(0.5)),
        "master bus volume follows SaveData"
    )

    SaveData.update_setting("master_volume", 0.8)
    SaveData.update_setting("music_volume", 0.6)
    SaveData.update_setting("sfx_volume", 0.4)
    var loaded = load("res://scripts/save_data.gd").new()
    loaded.save_path = SaveData.save_path
    loaded.load_data()
    _check(
        is_equal_approx(float(loaded.data["master_volume"]), 0.8)
        and is_equal_approx(float(loaded.data["music_volume"]), 0.6)
        and is_equal_approx(float(loaded.data["sfx_volume"]), 0.4),
        "volume settings persist to disk"
    )
    loaded.free()

    SaveData.data["best_kills"] = 7
    SaveData.data["best_score"] = 1234
    SaveData.data["fastest_victory"] = 305.0
    var menu = load("res://scenes/menu.tscn").instantiate()
    add_child(menu)
    await _wait_frames(3)
    _check(menu._records_labels.size() == 3, "menu has three record lines")
    _check(menu._records_labels[0].text.contains("7"), "menu shows best kills")
    _check(menu._records_labels[1].text.contains("1234"), "menu shows best score")
    _check(menu._records_labels[2].text.contains("05:05"), "menu shows fastest victory")
    _check(not menu._settings_overlay.visible, "settings overlay is hidden initially")
    menu._on_settings_pressed()
    await _wait_frames(1)
    _check(menu._settings_overlay.visible, "settings overlay opens")
    var slider: HSlider = menu._volume_sliders["music_volume"]
    slider.value = 0.25
    await _wait_frames(1)
    _check(is_equal_approx(float(SaveData.data["music_volume"]), 0.25), "settings slider updates SaveData")
    _check(
        is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), linear_to_db(0.25)),
        "settings slider updates the audio bus"
    )
    menu._on_settings_back_pressed()
    _check(not menu._settings_overlay.visible, "settings overlay closes")
    menu.queue_free()
    await _wait_frames(2)

    SaveData.delete_save()
    var main = load("res://scenes/main.tscn").instantiate()
    add_child(main)
    await _wait_frames(3)
    main.spawn_timer = 9999.0
    main.xp_to_next = 999999
    main.player.fire_cooldown = 9999.0
    main._pause()
    await _wait_frames(1)
    _check(main.state == MainScript.State.PAUSED, "pause enters PAUSED state")
    _check(get_tree().paused and main.hud._pause_overlay.visible, "pause pauses the tree and shows the overlay")
    main._resume()
    await _wait_frames(1)
    _check(
        main.state == MainScript.State.PLAYING and not get_tree().paused and not main.hud._pause_overlay.visible,
        "resume restores gameplay"
    )
    main.queue_free()
    await _wait_frames(2)

    get_tree().paused = false
    SaveData.delete_save()
    AudioManager.shutdown()
    await _wait_frames(2)
    print("STAGE5_SMOKE_OK" if _failures == 0 else "STAGE5_SMOKE_FAILED: %d" % _failures)
    get_tree().quit(0 if _failures == 0 else 1)
