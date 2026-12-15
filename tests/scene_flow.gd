extends Node

# Step 6: headless scene-transition smoke test.
# Run with:
#   Godot_v4.8-stable_win64.exe --headless --path <project> --fixed-fps 60 res://tests/scene_flow.tscn
#
# The test node detaches itself as current_scene so it survives the scene changes
# it is driving (menu -> game -> pause -> menu -> game -> restart -> result -> menu).

const MainScript := preload("res://scripts/main.gd")

var _failures := 0


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    get_tree().current_scene = null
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
    SaveData.save_path = "user://scene_flow_test_save.json"
    SaveData.reset_to_defaults()
    SaveData.delete_save()

    get_tree().change_scene_to_file("res://scenes/menu.tscn")
    await _wait_frames(3)
    var menu = get_tree().current_scene
    _check(menu != null and menu.name == "Menu", "scene change loads the main menu")
    if menu == null:
        _finish()
        return

    menu._on_settings_pressed()
    await _wait_frames(1)
    _check(menu._settings_overlay.visible, "menu settings open")
    menu._on_settings_back_pressed()
    _check(not menu._settings_overlay.visible, "menu settings close")

    menu._on_start_pressed()
    await _wait_frames(3)
    var main = get_tree().current_scene
    _check(main != null and main.name == "Main", "start button loads the game scene")
    if main == null:
        _finish()
        return
    _check(main.state == MainScript.State.PLAYING and not get_tree().paused, "game starts in PLAYING")

    main._pause()
    await _wait_frames(1)
    _check(
        main.state == MainScript.State.PAUSED and get_tree().paused and main.hud._pause_overlay.visible,
        "pause overlay is active"
    )
    main.hud._on_menu_button_pressed()
    await _wait_frames(3)
    menu = get_tree().current_scene
    _check(menu != null and menu.name == "Menu", "pause menu button returns to the main menu")
    _check(not get_tree().paused, "returning to the menu unpauses the tree")
    if menu == null:
        _finish()
        return

    menu._on_start_pressed()
    await _wait_frames(3)
    main = get_tree().current_scene
    _check(main != null and main.name == "Main", "second start loads the game again")
    if main == null:
        _finish()
        return
    main._pause()
    await _wait_frames(1)
    main.hud._on_restart_button_pressed()
    await _wait_frames(3)
    main = get_tree().current_scene
    _check(
        main != null and main.name == "Main" and main.state == MainScript.State.PLAYING and not get_tree().paused,
        "restart from pause reloads the game cleanly"
    )
    if main == null:
        _finish()
        return

    main._set_result(true)
    await _wait_frames(2)
    _check(
        main.state == MainScript.State.VICTORY and get_tree().paused and main.hud._overlay.visible,
        "result overlay can be opened from gameplay"
    )
    main.hud._on_menu_button_pressed()
    await _wait_frames(3)
    menu = get_tree().current_scene
    _check(menu != null and menu.name == "Menu", "result menu button returns to the main menu")
    _check(not get_tree().paused, "returning from the result unpauses the tree")

    _finish()


func _finish() -> void:
    get_tree().paused = false
    SaveData.delete_save()
    AudioManager.shutdown()
    await _wait_frames(2)
    print("SCENE_FLOW_OK" if _failures == 0 else "SCENE_FLOW_FAILED: %d" % _failures)
    get_tree().quit(0 if _failures == 0 else 1)
