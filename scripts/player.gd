extends CharacterBody2D

const PROJECTILE_SCENE := preload("res://scenes/projectile.tscn")
const SpriteFramesBuilder := preload("res://scripts/sprite_frames_builder.gd")

const MOVE_SPEED := 120.0
const MAX_HEALTH := 100.0
const FIRE_RATE := 2.5
const PROJECTILE_SPEED := 340.0
const PROJECTILE_DAMAGE := 12.0
const INVULN_DURATION := 0.7
const PLAYER_ACTOR := "wizzard_m"
# allowed range for the player's center; keeps the sprite inside the arena border
const BOUNDS := Rect2(24.0, 30.0, 592.0, 300.0)

var max_health := MAX_HEALTH
var health := MAX_HEALTH
var fire_cooldown := 0.0
var invuln_timer := 0.0
var hit_flash_timer := 0.0

var _sprite: AnimatedSprite2D
var _current_anim := ""


func _ready() -> void:
    collision_layer = 1
    collision_mask = 0
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 6.0
    shape.shape = circle
    add_child(shape)

    _sprite = AnimatedSprite2D.new()
    _sprite.sprite_frames = SpriteFramesBuilder.build(PLAYER_ACTOR, 6.0, 10.0)
    add_child(_sprite)
    _play_anim("idle")


func _physics_process(delta: float) -> void:
    invuln_timer = maxf(0.0, invuln_timer - delta)
    hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
    _update_visual()

    var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    velocity = input_dir * MOVE_SPEED
    move_and_slide()
    global_position = global_position.clamp(BOUNDS.position, BOUNDS.end)

    if input_dir.length() > 0.01:
        _play_anim("run")
    else:
        _play_anim("idle")
    _sprite.flip_h = get_global_mouse_position().x < global_position.x

    fire_cooldown -= delta
    if fire_cooldown <= 0.0:
        _fire()
        fire_cooldown = 1.0 / FIRE_RATE


func _play_anim(anim: String) -> void:
    if _current_anim == anim and _sprite.is_playing():
        return
    _current_anim = anim
    _sprite.play(anim)


func _update_visual() -> void:
    var color := Color(1.0, 1.0, 1.0, 1.0)
    if hit_flash_timer > 0.0:
        color = Color(1.0, 0.45, 0.45, 1.0)
    elif invuln_timer > 0.0 and int(invuln_timer * 20.0) % 2 == 0:
        color.a = 0.45
    _sprite.modulate = color


func _fire() -> void:
    var origin := global_position + Vector2(0.0, -6.0)
    var direction := (get_global_mouse_position() - origin).normalized()
    if direction == Vector2.ZERO:
        direction = Vector2.RIGHT
    var projectile = PROJECTILE_SCENE.instantiate()
    projectile.direction = direction
    projectile.speed = PROJECTILE_SPEED
    projectile.damage = PROJECTILE_DAMAGE
    projectile.position = global_position + direction * 12.0
    get_parent().add_child(projectile)


func take_damage(amount: float) -> void:
    if health <= 0.0 or invuln_timer > 0.0:
        return
    health = maxf(0.0, health - amount)
    invuln_timer = INVULN_DURATION
    hit_flash_timer = 0.10
