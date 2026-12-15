extends Node

signal settings_changed

const DEFAULT_PATH := "user://save.json"
const DEFAULT_DATA := {
    "best_kills": 0,
    "best_score": 0,
    "fastest_victory": 0.0,
    "master_volume": 1.0,
    "music_volume": 1.0,
    "sfx_volume": 1.0,
    "fullscreen": false,
}

var save_path := DEFAULT_PATH
var data: Dictionary = DEFAULT_DATA.duplicate(true)


func _ready() -> void:
    load_data()
    apply_display_settings()


func load_data() -> void:
    if not FileAccess.file_exists(save_path):
        return
    var file := FileAccess.open(save_path, FileAccess.READ)
    if file == null:
        return
    var text := file.get_as_text()
    file.close()
    var parsed = JSON.parse_string(text)
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    for key in DEFAULT_DATA.keys():
        if parsed.has(key):
            data[key] = parsed[key]
    _sanitize()


func _sanitize() -> void:
    data["best_kills"] = maxi(0, int(data.get("best_kills", 0)))
    data["best_score"] = maxi(0, int(data.get("best_score", 0)))
    data["fastest_victory"] = maxf(0.0, float(data.get("fastest_victory", 0.0)))
    data["master_volume"] = clampf(float(data.get("master_volume", 1.0)), 0.0, 1.0)
    data["music_volume"] = clampf(float(data.get("music_volume", 1.0)), 0.0, 1.0)
    data["sfx_volume"] = clampf(float(data.get("sfx_volume", 1.0)), 0.0, 1.0)
    data["fullscreen"] = bool(data.get("fullscreen", false))


func save_data() -> void:
    var file := FileAccess.open(save_path, FileAccess.WRITE)
    if file == null:
        push_warning("SaveData: unable to write " + save_path)
        return
    file.store_string(JSON.stringify(data, "  "))
    file.close()


func record_run(victory: bool, kills: int, score: int, elapsed: float) -> Dictionary:
    var results := {
        "new_best_kills": false,
        "new_best_score": false,
        "new_fastest_victory": false,
    }
    if kills > int(data["best_kills"]):
        data["best_kills"] = kills
        results["new_best_kills"] = true
    if score > int(data["best_score"]):
        data["best_score"] = score
        results["new_best_score"] = true
    if victory:
        var previous := float(data["fastest_victory"])
        if previous <= 0.0 or elapsed < previous:
            data["fastest_victory"] = elapsed
            results["new_fastest_victory"] = true
    save_data()
    return results


func update_setting(key: String, value) -> void:
    if not data.has(key):
        return
    data[key] = value
    _sanitize()
    if key == "fullscreen":
        apply_display_settings()
    save_data()
    settings_changed.emit()


func apply_display_settings() -> void:
    if DisplayServer.get_name() == "headless":
        return
    var mode := (
        DisplayServer.WINDOW_MODE_FULLSCREEN
        if bool(data["fullscreen"])
        else DisplayServer.WINDOW_MODE_WINDOWED
    )
    DisplayServer.window_set_mode(mode)


func reset_to_defaults() -> void:
    data = DEFAULT_DATA.duplicate(true)


func delete_save() -> void:
    if FileAccess.file_exists(save_path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
