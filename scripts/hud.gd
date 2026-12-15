extends CanvasLayer

signal restart_requested
signal upgrade_chosen(upgrade_id: String)
signal resume_requested
signal menu_requested

const UIStyle := preload("res://scripts/ui_style.gd")

var _overlay: Control
var _title_label: Label
var _summary_label: Label
var _hint_label: Label
var _hp_label: Label
var _hp_bar: ProgressBar
var _xp_bar: ProgressBar
var _level_label: Label
var _time_label: Label
var _kills_label: Label
var _boss_label: Label
var _boss_bar: ProgressBar
var _boss_phase := false
var _notice_label: Label
var _notice_time_left := 0.0
var _upgrade_overlay: Control
var _upgrade_cards: HBoxContainer
var _record_label: Label
var _pause_overlay: Control


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    layer = 10
    _build_ui()
    set_health(100.0, 100.0)
    set_time(300.0)
    set_kills(0)
    set_xp(0.0, 5.0)
    set_level(1)


func _build_ui() -> void:
    var theme := UIStyle.make_theme(12)

    var root := Control.new()
    root.name = "HudRoot"
    root.theme = theme
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    _hp_label = Label.new()
    _hp_label.position = Vector2(16, 10)
    _hp_label.text = "生命 100 / 100"
    _style_label(_hp_label)
    root.add_child(_hp_label)

    _hp_bar = ProgressBar.new()
    _hp_bar.position = Vector2(16, 30)
    _hp_bar.size = Vector2(140, 8)
    _hp_bar.show_percentage = false
    _hp_bar.min_value = 0
    _hp_bar.max_value = 100
    _hp_bar.value = 100
    var hp_bg := StyleBoxFlat.new()
    hp_bg.bg_color = Color(0.06, 0.04, 0.09, 0.92)
    hp_bg.border_width_left = 1
    hp_bg.border_width_top = 1
    hp_bg.border_width_right = 1
    hp_bg.border_width_bottom = 1
    hp_bg.border_color = Color(0.34, 0.27, 0.4, 1.0)
    var hp_fill := StyleBoxFlat.new()
    hp_fill.bg_color = Color(0.82, 0.18, 0.32, 1.0)
    _hp_bar.add_theme_stylebox_override("background", hp_bg)
    _hp_bar.add_theme_stylebox_override("fill", hp_fill)
    root.add_child(_hp_bar)

    _xp_bar = ProgressBar.new()
    _xp_bar.position = Vector2(16, 44)
    _xp_bar.size = Vector2(160, 6)
    _xp_bar.show_percentage = false
    _xp_bar.min_value = 0
    _xp_bar.max_value = 100
    _xp_bar.value = 0
    var xp_bg := StyleBoxFlat.new()
    xp_bg.bg_color = Color(0.05, 0.06, 0.1, 0.92)
    xp_bg.border_width_left = 1
    xp_bg.border_width_top = 1
    xp_bg.border_width_right = 1
    xp_bg.border_width_bottom = 1
    xp_bg.border_color = Color(0.24, 0.35, 0.48, 1.0)
    var xp_fill := StyleBoxFlat.new()
    xp_fill.bg_color = Color(0.24, 0.78, 0.88, 1.0)
    _xp_bar.add_theme_stylebox_override("background", xp_bg)
    _xp_bar.add_theme_stylebox_override("fill", xp_fill)
    root.add_child(_xp_bar)

    _time_label = Label.new()
    _time_label.position = Vector2(240, 2)
    _time_label.size = Vector2(160, 36)
    _time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _time_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _time_label.add_theme_font_size_override("font_size", 24)
    _time_label.text = "05:00"
    _style_label(_time_label)
    root.add_child(_time_label)

    _kills_label = Label.new()
    _kills_label.position = Vector2(460, 10)
    _kills_label.size = Vector2(164, 20)
    _kills_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _kills_label.text = "击杀 0"
    _style_label(_kills_label)
    root.add_child(_kills_label)

    _level_label = Label.new()
    _level_label.position = Vector2(460, 30)
    _level_label.size = Vector2(164, 20)
    _level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _level_label.text = "等级 1"
    _style_label(_level_label)
    root.add_child(_level_label)

    _boss_label = Label.new()
    _boss_label.position = Vector2(200, 42)
    _boss_label.size = Vector2(240, 18)
    _boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _boss_label.add_theme_font_size_override("font_size", 12)
    _style_label(_boss_label)
    _boss_label.add_theme_color_override("font_color", Color(1.0, 0.55, 0.62))
    _boss_label.visible = false
    root.add_child(_boss_label)

    _boss_bar = ProgressBar.new()
    _boss_bar.position = Vector2(200, 62)
    _boss_bar.size = Vector2(240, 10)
    _boss_bar.show_percentage = false
    _boss_bar.min_value = 0
    _boss_bar.max_value = 100
    _boss_bar.value = 100
    var boss_bg := StyleBoxFlat.new()
    boss_bg.bg_color = Color(0.08, 0.03, 0.07, 0.95)
    boss_bg.border_width_left = 1
    boss_bg.border_width_top = 1
    boss_bg.border_width_right = 1
    boss_bg.border_width_bottom = 1
    boss_bg.border_color = Color(0.45, 0.2, 0.3, 1.0)
    var boss_fill := StyleBoxFlat.new()
    boss_fill.bg_color = Color(0.88, 0.2, 0.4, 1.0)
    _boss_bar.add_theme_stylebox_override("background", boss_bg)
    _boss_bar.add_theme_stylebox_override("fill", boss_fill)
    _boss_bar.visible = false
    root.add_child(_boss_bar)

    var controls := Label.new()
    controls.position = Vector2(140, 336)
    controls.size = Vector2(360, 18)
    controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    controls.add_theme_font_size_override("font_size", 12)
    controls.add_theme_color_override("font_color", Color(0.76, 0.72, 0.86, 0.92))
    controls.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.06, 0.9))
    controls.add_theme_constant_override("outline_size", 2)
    controls.text = "WASD 移动 · 鼠标瞄准 · 自动开火 · Esc 暂停"
    root.add_child(controls)

    _notice_label = Label.new()
    _notice_label.position = Vector2(170, 84)
    _notice_label.size = Vector2(300, 24)
    _notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _notice_label.add_theme_font_size_override("font_size", 14)
    _style_label(_notice_label)
    _notice_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
    _notice_label.visible = false
    root.add_child(_notice_label)

    _overlay = Control.new()
    _overlay.name = "ResultOverlay"
    _overlay.visible = false
    _overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(_overlay)
    _overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var dim := ColorRect.new()
    dim.color = Color(0.02, 0.015, 0.04, 0.82)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    _overlay.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var center := CenterContainer.new()
    _overlay.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 10)
    center.add_child(box)

    _title_label = Label.new()
    _title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _title_label.add_theme_font_size_override("font_size", 28)
    _style_label(_title_label)
    UIStyle.apply_title_font(_title_label)
    box.add_child(_title_label)

    _summary_label = Label.new()
    _summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _summary_label.add_theme_font_size_override("font_size", 14)
    _style_label(_summary_label)
    box.add_child(_summary_label)

    _record_label = Label.new()
    _record_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _record_label.add_theme_font_size_override("font_size", 12)
    _style_label(_record_label)
    _record_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
    _record_label.visible = false
    box.add_child(_record_label)

    _hint_label = Label.new()
    _hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _hint_label.add_theme_font_size_override("font_size", 12)
    _style_label(_hint_label)
    box.add_child(_hint_label)

    var restart_button := Button.new()
    restart_button.text = "重新开始"
    restart_button.custom_minimum_size = Vector2(160, 32)
    restart_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(restart_button, 14)
    restart_button.pressed.connect(_on_restart_button_pressed)
    box.add_child(restart_button)

    var menu_button := Button.new()
    menu_button.text = "返回主菜单"
    menu_button.custom_minimum_size = Vector2(160, 32)
    menu_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(menu_button, 14)
    menu_button.pressed.connect(_on_menu_button_pressed)
    box.add_child(menu_button)

    _upgrade_overlay = Control.new()
    _upgrade_overlay.name = "UpgradeOverlay"
    _upgrade_overlay.visible = false
    _upgrade_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(_upgrade_overlay)
    _upgrade_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var upgrade_dim := ColorRect.new()
    upgrade_dim.color = Color(0.02, 0.015, 0.04, 0.86)
    upgrade_dim.mouse_filter = Control.MOUSE_FILTER_STOP
    _upgrade_overlay.add_child(upgrade_dim)
    upgrade_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var upgrade_center := CenterContainer.new()
    _upgrade_overlay.add_child(upgrade_center)
    upgrade_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var upgrade_box := VBoxContainer.new()
    upgrade_box.add_theme_constant_override("separation", 10)
    upgrade_center.add_child(upgrade_box)

    var upgrade_title := Label.new()
    upgrade_title.text = "升级！选择一项强化"
    upgrade_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    upgrade_title.add_theme_font_size_override("font_size", 26)
    _style_label(upgrade_title)
    UIStyle.apply_title_font(upgrade_title)
    upgrade_box.add_child(upgrade_title)

    var upgrade_hint := Label.new()
    upgrade_hint.text = "点击卡片，或按数字键 1 / 2 / 3"
    upgrade_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    upgrade_hint.add_theme_font_size_override("font_size", 12)
    _style_label(upgrade_hint)
    upgrade_box.add_child(upgrade_hint)

    _upgrade_cards = HBoxContainer.new()
    _upgrade_cards.add_theme_constant_override("separation", 12)
    _upgrade_cards.alignment = BoxContainer.ALIGNMENT_CENTER
    upgrade_box.add_child(_upgrade_cards)

    _pause_overlay = Control.new()
    _pause_overlay.name = "PauseOverlay"
    _pause_overlay.visible = false
    _pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(_pause_overlay)
    _pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var pause_dim := ColorRect.new()
    pause_dim.color = Color(0.02, 0.015, 0.04, 0.82)
    pause_dim.mouse_filter = Control.MOUSE_FILTER_STOP
    _pause_overlay.add_child(pause_dim)
    pause_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var pause_center := CenterContainer.new()
    _pause_overlay.add_child(pause_center)
    pause_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var pause_box := VBoxContainer.new()
    pause_box.add_theme_constant_override("separation", 10)
    pause_center.add_child(pause_box)

    var pause_title := Label.new()
    pause_title.text = "暂停"
    pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_title.add_theme_font_size_override("font_size", 28)
    _style_label(pause_title)
    UIStyle.apply_title_font(pause_title)
    pause_box.add_child(pause_title)

    var resume_button := Button.new()
    resume_button.text = "继续"
    resume_button.custom_minimum_size = Vector2(200, 36)
    resume_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(resume_button, 16)
    resume_button.pressed.connect(_on_resume_button_pressed)
    pause_box.add_child(resume_button)

    var pause_restart_button := Button.new()
    pause_restart_button.text = "重新开始"
    pause_restart_button.custom_minimum_size = Vector2(200, 36)
    pause_restart_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(pause_restart_button, 16)
    pause_restart_button.pressed.connect(_on_restart_button_pressed)
    pause_box.add_child(pause_restart_button)

    var pause_menu_button := Button.new()
    pause_menu_button.text = "返回主菜单"
    pause_menu_button.custom_minimum_size = Vector2(200, 36)
    pause_menu_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(pause_menu_button, 16)
    pause_menu_button.pressed.connect(_on_menu_button_pressed)
    pause_box.add_child(pause_menu_button)


func _style_label(label: Label) -> void:
    label.add_theme_color_override("font_color", UIStyle.TEXT_COLOR)
    label.add_theme_color_override("font_outline_color", UIStyle.OUTLINE_COLOR)
    label.add_theme_constant_override("outline_size", 2)


func _process(delta: float) -> void:
    if _notice_time_left > 0.0:
        _notice_time_left = maxf(0.0, _notice_time_left - delta)
        if _notice_time_left <= 0.0:
            _notice_label.visible = false
        else:
            _notice_label.modulate.a = clampf(_notice_time_left / 0.4, 0.0, 1.0)


func show_notice(text: String, duration: float = 2.2) -> void:
    _notice_label.text = text
    _notice_label.visible = true
    _notice_label.modulate.a = 1.0
    _notice_time_left = duration


func _on_restart_button_pressed() -> void:
    AudioManager.play_sfx("click")
    restart_requested.emit()


func _on_resume_button_pressed() -> void:
    AudioManager.play_sfx("click")
    resume_requested.emit()


func _on_menu_button_pressed() -> void:
    AudioManager.play_sfx("click")
    menu_requested.emit()


func _on_upgrade_button_pressed(upgrade_id: String) -> void:
    upgrade_chosen.emit(upgrade_id)


func set_health(current: float, maximum: float) -> void:
    _hp_label.text = "生命 %d / %d" % [int(ceil(maxf(current, 0.0))), int(maximum)]
    _hp_bar.max_value = maximum
    _hp_bar.value = current


func set_xp(current: float, needed: float) -> void:
    _xp_bar.max_value = needed
    _xp_bar.value = current


func set_level(level: int) -> void:
    _level_label.text = "等级 %d" % level


func set_time(seconds_left: float) -> void:
    if _boss_phase:
        _time_label.text = "BOSS"
        return
    var total := int(ceil(maxf(seconds_left, 0.0)))
    _time_label.text = "%02d:%02d" % [int(total / 60.0), total % 60]


func set_boss_phase(active: bool) -> void:
    _boss_phase = active
    _boss_label.visible = active
    _boss_bar.visible = active
    if active:
        _time_label.text = "BOSS"


func set_boss_health(current: float, maximum: float) -> void:
    _boss_label.text = "地牢领主  %d / %d" % [int(ceil(maxf(current, 0.0))), int(maximum)]
    _boss_bar.max_value = maximum
    _boss_bar.value = current


func hide_boss_bar() -> void:
    _boss_phase = false
    _boss_label.visible = false
    _boss_bar.visible = false


func set_kills(count: int) -> void:
    _kills_label.text = "击杀 %d" % count


func show_upgrade(options: Array) -> void:
    for child in _upgrade_cards.get_children():
        _upgrade_cards.remove_child(child)
        child.queue_free()
    for i in range(options.size()):
        _upgrade_cards.add_child(_create_upgrade_card(options[i], i))
    _upgrade_overlay.visible = true


func hide_upgrade() -> void:
    _upgrade_overlay.visible = false


func show_pause() -> void:
    _pause_overlay.visible = true


func hide_pause() -> void:
    _pause_overlay.visible = false


func _create_upgrade_card(option: Dictionary, index: int) -> Control:
    var card := PanelContainer.new()
    card.custom_minimum_size = Vector2(186, 170)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.11, 0.075, 0.16, 0.98)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.55, 0.42, 0.72, 1.0)
    style.content_margin_left = 10.0
    style.content_margin_top = 10.0
    style.content_margin_right = 10.0
    style.content_margin_bottom = 10.0
    card.add_theme_stylebox_override("panel", style)

    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 6)
    card.add_child(box)

    var name_label := Label.new()
    name_label.text = str(option.get("title", "强化"))
    name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    name_label.add_theme_font_size_override("font_size", 16)
    _style_label(name_label)
    name_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
    box.add_child(name_label)

    var desc_label := Label.new()
    desc_label.text = str(option.get("description", ""))
    desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
    desc_label.add_theme_font_size_override("font_size", 12)
    _style_label(desc_label)
    box.add_child(desc_label)

    var button := Button.new()
    button.text = "选择 (%d)" % (index + 1)
    button.custom_minimum_size = Vector2(140, 30)
    button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    UIStyle.style_button(button, 14)
    var upgrade_id := str(option.get("id", ""))
    button.pressed.connect(_on_upgrade_button_pressed.bind(upgrade_id))
    box.add_child(button)
    return card


func show_result(victory: bool, survived_seconds: float, kills: int, score: int, records: Dictionary) -> void:
    var total := int(ceil(maxf(survived_seconds, 0.0)))
    var time_text := "%02d:%02d" % [int(total / 60.0), total % 60]
    if victory:
        _title_label.text = "胜利！"
        _hint_label.text = "地牢领主已被击败 · 按 Enter / R 重新开始"
    else:
        _title_label.text = "你倒下了"
        _hint_label.text = "按 Enter / R 或点击下方按钮重新开始"
    _summary_label.text = "存活 %s · 击杀 %d · 得分 %d" % [time_text, kills, score]
    var new_records: Array[String] = []
    if bool(records.get("new_best_kills", false)):
        new_records.append("最高击杀")
    if bool(records.get("new_best_score", false)):
        new_records.append("最高分")
    if bool(records.get("new_fastest_victory", false)):
        new_records.append("最快通关")
    _record_label.visible = new_records.size() > 0
    if new_records.size() > 0:
        _record_label.text = "新纪录：" + "、".join(PackedStringArray(new_records))
    _notice_label.visible = false
    _notice_time_left = 0.0
    _upgrade_overlay.visible = false
    _pause_overlay.visible = false
    hide_boss_bar()
    _overlay.visible = true
