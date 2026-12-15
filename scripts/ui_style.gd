extends RefCounted

const TITLE_FONT := preload("res://assets/fonts/ZCOOLKuaiLe-Regular.ttf")
const BODY_FONT := preload("res://assets/fonts/NotoSansSC-Variable.ttf")

const TEXT_COLOR := Color(0.95, 0.94, 1.0)
const OUTLINE_COLOR := Color(0.04, 0.03, 0.06, 0.9)
const GOLD := Color(1.0, 0.84, 0.45)


static func make_theme(default_size: int = 12) -> Theme:
    var theme := Theme.new()
    theme.default_font = BODY_FONT
    theme.default_font_size = default_size
    return theme


static func apply_title_font(label: Label) -> void:
    label.add_theme_font_override("font", TITLE_FONT)


static func style_button(button: Button, font_size: int = 14, use_title_font: bool = false) -> void:
    button.add_theme_stylebox_override(
        "normal", _button_box(Color(0.12, 0.08, 0.18, 0.98), Color(0.42, 0.32, 0.58, 1.0))
    )
    button.add_theme_stylebox_override(
        "hover", _button_box(Color(0.20, 0.13, 0.28, 1.0), Color(0.78, 0.62, 0.95, 1.0))
    )
    button.add_theme_stylebox_override(
        "pressed", _button_box(Color(0.08, 0.05, 0.12, 1.0), Color(0.60, 0.45, 0.80, 1.0))
    )
    button.add_theme_stylebox_override(
        "focus", _button_box(Color(0.20, 0.13, 0.28, 1.0), Color(0.78, 0.62, 0.95, 1.0))
    )
    button.add_theme_font_size_override("font_size", font_size)
    if use_title_font:
        button.add_theme_font_override("font", TITLE_FONT)
    button.add_theme_color_override("font_color", TEXT_COLOR)
    button.add_theme_color_override("font_hover_color", GOLD)
    button.add_theme_color_override("font_pressed_color", Color(0.85, 0.80, 0.95))


static func _button_box(bg: Color, border: Color) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = bg
    box.border_width_left = 2
    box.border_width_top = 2
    box.border_width_right = 2
    box.border_width_bottom = 2
    box.border_color = border
    box.content_margin_left = 10.0
    box.content_margin_top = 6.0
    box.content_margin_right = 10.0
    box.content_margin_bottom = 6.0
    return box
