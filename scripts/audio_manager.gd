extends Node

const SFX_DEFS := {
    "shoot": {"path": "res://assets/audio/sfx/shoot.ogg", "volume_db": -12.0, "pitch_min": 0.96, "pitch_max": 1.04},
    "hit": {"path": "res://assets/audio/sfx/hit.ogg", "volume_db": -8.0, "pitch_min": 0.95, "pitch_max": 1.05},
    "enemy_die": {"path": "res://assets/audio/sfx/enemy_die.ogg", "volume_db": -6.0, "pitch_min": 0.92, "pitch_max": 1.08},
    "hurt": {"path": "res://assets/audio/sfx/hurt.ogg", "volume_db": -3.0, "pitch_min": 0.95, "pitch_max": 1.05},
    "level_up": {"path": "res://assets/audio/sfx/level_up.ogg", "volume_db": -3.0, "pitch_min": 1.0, "pitch_max": 1.0},
    "select": {"path": "res://assets/audio/sfx/select.ogg", "volume_db": -3.0, "pitch_min": 1.0, "pitch_max": 1.0},
    "click": {"path": "res://assets/audio/sfx/click.ogg", "volume_db": -6.0, "pitch_min": 1.0, "pitch_max": 1.0},
    "boss": {"path": "res://assets/audio/sfx/boss.ogg", "volume_db": -2.0, "pitch_min": 1.0, "pitch_max": 1.0},
    "victory": {"path": "res://assets/audio/sfx/victory.ogg", "volume_db": -1.0, "pitch_min": 1.0, "pitch_max": 1.0},
    "defeat": {"path": "res://assets/audio/sfx/defeat.ogg", "volume_db": -2.0, "pitch_min": 1.0, "pitch_max": 1.0},
}
const BGM_PATHS := {
    "bgm": "res://assets/audio/bgm/bgm_dungeon.wav",
}

var _sfx_streams := {}
var _bgm_streams := {}
var _music_player: AudioStreamPlayer
var _current_music := ""
var _audio_enabled := true
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _ensure_bus("Music")
    _ensure_bus("SFX")
    _audio_enabled = DisplayServer.get_name() != "headless"
    if _audio_enabled:
        _load_streams()
        _music_player = AudioStreamPlayer.new()
        _music_player.bus = "Music"
        _music_player.finished.connect(_on_music_finished)
        add_child(_music_player)
    SaveData.settings_changed.connect(_apply_volumes)
    _apply_volumes()


func _ensure_bus(bus_name: String) -> void:
    if AudioServer.get_bus_index(bus_name) != -1:
        return
    AudioServer.add_bus()
    var index := AudioServer.bus_count - 1
    AudioServer.set_bus_name(index, bus_name)
    AudioServer.set_bus_send(index, "Master")


func _load_streams() -> void:
    for key in SFX_DEFS:
        var path: String = SFX_DEFS[key]["path"]
        var stream = load(path)
        if stream != null:
            _sfx_streams[key] = stream
    for key in BGM_PATHS:
        var stream = load(BGM_PATHS[key])
        if stream != null:
            _bgm_streams[key] = stream


func _on_music_finished() -> void:
    if _current_music != "" and _music_player.stream != null:
        _music_player.play()


func play_music(track: String = "bgm") -> void:
    if not _audio_enabled:
        return
    if not _bgm_streams.has(track):
        return
    if _current_music == track and _music_player.playing:
        return
    _current_music = track
    _music_player.stream = _bgm_streams[track]
    _music_player.play()


func stop_music() -> void:
    _current_music = ""
    if _music_player != null:
        _music_player.stop()


func stop_all_sfx() -> void:
    for child in get_children():
        if child is AudioStreamPlayer and child != _music_player:
            child.stop()
            child.queue_free()


func shutdown() -> void:
    stop_music()
    stop_all_sfx()


func play_sfx(sfx_name: String) -> void:
    if not _audio_enabled:
        return
    if not _sfx_streams.has(sfx_name):
        return
    var def: Dictionary = SFX_DEFS[sfx_name]
    var player := AudioStreamPlayer.new()
    player.stream = _sfx_streams[sfx_name]
    player.bus = "SFX"
    player.volume_db = float(def.get("volume_db", 0.0))
    player.pitch_scale = _rng.randf_range(
        float(def.get("pitch_min", 1.0)),
        float(def.get("pitch_max", 1.0))
    )
    add_child(player)
    player.finished.connect(player.queue_free)
    player.play()


func _apply_volumes() -> void:
    _set_bus_volume("Master", float(SaveData.data["master_volume"]))
    _set_bus_volume("Music", float(SaveData.data["music_volume"]))
    _set_bus_volume("SFX", float(SaveData.data["sfx_volume"]))


func _set_bus_volume(bus_name: String, linear_volume: float) -> void:
    var index := AudioServer.get_bus_index(bus_name)
    if index < 0:
        return
    var volume := clampf(linear_volume, 0.0, 1.0)
    AudioServer.set_bus_mute(index, volume <= 0.0001)
    AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
