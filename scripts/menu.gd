extends Node

const UIStyle := preload("res://scripts/ui_style.gd")

var _root: Control
var _settings_overlay: Control
var _records_labels: Array[Label] = []
var _volume_sliders := {}
var _volume_value_labels := {}
var _fullscreen_button: Button


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    AudioManager.play_music("bgm")
    _build_background()
    _build_ui()
    _refresh_records()


func _build_background() -> void:
    var background := Sprite2D.new()
    background.texture = preload("res://assets/generated/bg_arena.png")
    background.centered = false
    background.modulate = Color(0.58, 0.52, 0.68, 1.0)
    add_child(background)


func _build_ui() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)

    _root = Control.new()
    _root.name = "MenuRoot"
    _root.theme = UIStyle.make_theme(14)
    layer.add_child(_root)
    _root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var dim := ColorRect.new()
    dim.color = Color(0.02, 0.015, 0.04, 0.5)
    dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _root.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var center := CenterContainer.new()
    _root.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var box := VBoxContainer.new()
    box.alignment = BoxContainer.ALIGNMENT_CENTER
    box.add_theme_constant_override("separation", 10)
    center.add_child(box)

    var title := Label.new()
    title.text = "地牢幸存者"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 40)
    title.add_theme_color_override("font_color", Color(0.96, 0.92, 0.80))
    title.add_theme_color_override("font_outline_color", UIStyle.OUTLINE_COLOR)
    title.add_theme_constant_override("outline_size", 4)
    UIStyle.apply_title_font(title)
    box.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "DUNGEON SURVIVOR"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 12)
    subtitle.add_theme_color_override("font_color", Color(0.76, 0.72, 0.9, 0.9))
    box.add_child(subtitle)

    var records_panel := PanelContainer.new()
    records_panel.custom_minimum_size = Vector2(280, 0)
    records_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    records_panel.add_theme_stylebox_override("panel", _panel_style())
    var records_box := VBoxContainer.new()
    records_box.add_theme_constant_override("separation", 3)
    records_panel.add_child(records_box)
    var header := Label.new()
    header.text = "本地记录"
    header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    header.add_theme_font_size_override("font_size", 14)
    header.add_theme_color_override("font_color", UIStyle.GOLD)
    records_box.add_child(header)
    for _i in range(3):
        var line := Label.new()
        line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
        line.add_theme_font_size_override("font_size", 12)
        line.add_theme_color_override("font_color", UIStyle.TEXT_COLOR)
        records_box.add_child(line)
        _records_labels.append(line)
    box.add_child(records_panel)

    var spacer := Control.new()
    spacer.custom_minimum_size = Vector2(0, 4)
    box.add_child(spacer)

    var start_button := Button.new()
    start_button.text = "开始游戏"
    start_button.custom_minimum_size = Vector2(240, 40)
    start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(start_button, 20, true)
    start_button.pressed.connect(_on_start_pressed)
    box.add_child(start_button)

    var settings_button := Button.new()
    settings_button.text = "设置"
    settings_button.custom_minimum_size = Vector2(200, 34)
    settings_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(settings_button, 16)
    settings_button.pressed.connect(_on_settings_pressed)
    box.add_child(settings_button)

    var quit_button := Button.new()
    quit_button.text = "退出"
    quit_button.custom_minimum_size = Vector2(200, 34)
    quit_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(quit_button, 16)
    quit_button.pressed.connect(_on_quit_pressed)
    box.add_child(quit_button)

    _build_settings_overlay()


func _panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.07, 0.05, 0.11, 0.9)
    style.border_width_left = 1
    style.border_width_top = 1
    style.border_width_right = 1
    style.border_width_bottom = 1
    style.border_color = Color(0.35, 0.27, 0.48, 1.0)
    style.content_margin_left = 16.0
    style.content_margin_top = 10.0
    style.content_margin_right = 16.0
    style.content_margin_bottom = 12.0
    return style


func _build_settings_overlay() -> void:
    _settings_overlay = Control.new()
    _settings_overlay.name = "SettingsOverlay"
    _settings_overlay.visible = false
    _settings_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    _root.add_child(_settings_overlay)
    _settings_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var dim := ColorRect.new()
    dim.color = Color(0.02, 0.015, 0.04, 0.85)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    _settings_overlay.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var center := CenterContainer.new()
    _settings_overlay.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(380, 0)
    panel.add_theme_stylebox_override("panel", _panel_style())
    center.add_child(panel)

    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 10)
    panel.add_child(box)

    var title := Label.new()
    title.text = "设置"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    title.add_theme_color_override("font_color", UIStyle.TEXT_COLOR)
    title.add_theme_color_override("font_outline_color", UIStyle.OUTLINE_COLOR)
    title.add_theme_constant_override("outline_size", 2)
    UIStyle.apply_title_font(title)
    box.add_child(title)

    _add_volume_row(box, "主音量", "master_volume")
    _add_volume_row(box, "音乐音量", "music_volume")
    _add_volume_row(box, "音效音量", "sfx_volume")

    var fullscreen_row := HBoxContainer.new()
    fullscreen_row.alignment = BoxContainer.ALIGNMENT_CENTER
    box.add_child(fullscreen_row)
    _fullscreen_button = Button.new()
    _fullscreen_button.toggle_mode = true
    _fullscreen_button.custom_minimum_size = Vector2(180, 34)
    UIStyle.style_button(_fullscreen_button, 14)
    _fullscreen_button.set_pressed_no_signal(bool(SaveData.data.get("fullscreen", false)))
    _fullscreen_button.toggled.connect(_on_fullscreen_toggled)
    fullscreen_row.add_child(_fullscreen_button)
    _update_fullscreen_button_text()

    var back_button := Button.new()
    back_button.text = "返回"
    back_button.custom_minimum_size = Vector2(160, 34)
    back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(back_button, 16)
    back_button.pressed.connect(_on_settings_back_pressed)
    box.add_child(back_button)


func _add_volume_row(parent: VBoxContainer, label_text: String, key: String) -> void:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 8)
    parent.add_child(row)

    var name_label := Label.new()
    name_label.text = label_text
    name_label.custom_minimum_size = Vector2(84, 0)
    name_label.add_theme_font_size_override("font_size", 14)
    name_label.add_theme_color_override("font_color", UIStyle.TEXT_COLOR)
    row.add_child(name_label)

    var slider := HSlider.new()
    slider.min_value = 0.0
    slider.max_value = 1.0
    slider.step = 0.05
    slider.value = float(SaveData.data.get(key, 1.0))
    slider.custom_minimum_size = Vector2(180, 22)
    slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(slider)
    _volume_sliders[key] = slider

    var value_label := Label.new()
    value_label.custom_minimum_size = Vector2(48, 0)
    value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    value_label.add_theme_font_size_override("font_size", 12)
    value_label.add_theme_color_override("font_color", UIStyle.TEXT_COLOR)
    value_label.text = "%d%%" % int(round(float(slider.value) * 100.0))
    row.add_child(value_label)
    _volume_value_labels[key] = value_label

    slider.value_changed.connect(_on_volume_changed.bind(key, value_label))


func _refresh_records() -> void:
    var data: Dictionary = SaveData.data
    _records_labels[0].text = "最高击杀　%d" % int(data.get("best_kills", 0))
    _records_labels[1].text = "最高分　%d" % int(data.get("best_score", 0))
    var fastest := float(data.get("fastest_victory", 0.0))
    _records_labels[2].text = "最快通关　%s" % (_format_time(fastest) if fastest > 0.0 else "—")


func _format_time(seconds: float) -> String:
    var total := int(seconds)
    return "%02d:%02d" % [int(total / 60.0), total % 60]


func _refresh_settings_controls() -> void:
    for key in _volume_sliders:
        var slider: HSlider = _volume_sliders[key]
        slider.value = float(SaveData.data.get(key, 1.0))
        _volume_value_labels[key].text = "%d%%" % int(round(float(slider.value) * 100.0))
    _fullscreen_button.set_pressed_no_signal(bool(SaveData.data.get("fullscreen", false)))
    _update_fullscreen_button_text()


func _update_fullscreen_button_text() -> void:
    _fullscreen_button.text = "全屏：开" if _fullscreen_button.button_pressed else "全屏：关"


func _on_volume_changed(value: float, key: String, value_label: Label) -> void:
    SaveData.update_setting(key, value)
    value_label.text = "%d%%" % int(round(value * 100.0))


func _on_fullscreen_toggled(pressed: bool) -> void:
    SaveData.update_setting("fullscreen", pressed)
    _update_fullscreen_button_text()


func _on_start_pressed() -> void:
    AudioManager.play_sfx("click")
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_settings_pressed() -> void:
    AudioManager.play_sfx("click")
    _refresh_settings_controls()
    _settings_overlay.visible = true


func _on_settings_back_pressed() -> void:
    AudioManager.play_sfx("click")
    _settings_overlay.visible = false


func _on_quit_pressed() -> void:
    AudioManager.play_sfx("click")
    AudioManager.shutdown()
    await get_tree().process_frame
    get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
    if not (event is InputEventKey and event.pressed and not event.echo):
        return
    if _settings_overlay.visible:
        if event.keycode == KEY_ESCAPE:
            AudioManager.play_sfx("click")
            _settings_overlay.visible = false
            get_viewport().set_input_as_handled()
        return
    if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
        _on_start_pressed()
        get_viewport().set_input_as_handled()
