extends RefCounted

const FRAME_DIR := "res://assets/0x72/frames/"
const ANIMATIONS := ["idle", "run"]


static func build(actor: String, idle_fps: float = 6.0, run_fps: float = 10.0) -> SpriteFrames:
    var frames := SpriteFrames.new()
    if frames.has_animation("default"):
        frames.remove_animation("default")
    for anim in ANIMATIONS:
        frames.add_animation(anim)
        frames.set_animation_speed(anim, idle_fps if anim == "idle" else run_fps)
        frames.set_animation_loop(anim, true)
        for i in range(4):
            var path := "%s%s_%s_anim_f%d.png" % [FRAME_DIR, actor, anim, i]
            var texture: Texture2D = load(path)
            if texture == null:
                push_error("Missing animation frame: " + path)
                continue
            frames.add_frame(anim, texture)
    return frames
