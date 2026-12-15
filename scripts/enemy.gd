extends CharacterBody2D

signal died(enemy_kind: String, death_position: Vector2, xp: int)

const SpriteFramesBuilder := preload("res://scripts/sprite_frames_builder.gd")
const ENEMY_PROJECTILE_SCENE := preload("res://scenes/enemy_projectile.tscn")

const ENEMY_CONFIG := {
    "skeleton": {
        "actor": "skelet",
        "max_health": 30.0,
        "speed": 55.0,
        "contact_damage": 10.0,
        "contact_distance": 16.0,
        "body_radius": 6.0,
        "is_ranged": false,
        "idle_fps": 7.0,
        "run_fps": 9.0,
        "xp_value": 1,
    },
    "imp": {
        "actor": "imp",
        "max_health": 15.0,
        "speed": 105.0,
        "contact_damage": 6.0,
        "contact_distance": 14.0,
        "body_radius": 5.0,
        "is_ranged": false,
        "idle_fps": 8.0,
        "run_fps": 12.0,
        "xp_value": 1,
    },
    "orc_shaman": {
        "actor": "orc_shaman",
        "max_health": 25.0,
        "speed": 45.0,
        "contact_damage": 0.0,
        "contact_distance": 0.0,
        "body_radius": 6.0,
        "is_ranged": true,
        "preferred_distance": 170.0,
        "fire_interval": 2.2,
        "projectile_damage": 8.0,
        "projectile_speed": 150.0,
        "idle_fps": 6.0,
        "run_fps": 8.0,
        "xp_value": 2,
    },
    "ogre": {
        "actor": "ogre",
        "max_health": 250.0,
        "speed": 45.0,
        "contact_damage": 18.0,
        "contact_distance": 22.0,
        "body_radius": 12.0,
        "is_ranged": false,
        "idle_fps": 5.0,
        "run_fps": 7.0,
        "xp_value": 10,
    },
}

const BOUNDS_MIN := Vector2(24.0, 24.0)
const BOUNDS_MAX := Vector2(616.0, 336.0)

var kind := "skeleton"
var player
var health := 30.0
var max_health := 30.0
var speed := 55.0
var contact_damage := 10.0
var contact_distance := 16.0
var is_ranged := false
var preferred_distance := 0.0
var fire_interval := 2.2
var projectile_damage := 8.0
var projectile_speed := 150.0
var xp_value := 1

var _config: Dictionary = {}
var _dead := false
var _hit_flash_timer := 0.0
var _fire_cooldown := 0.0
var _sprite: AnimatedSprite2D
var _current_anim := ""


func setup(enemy_kind: String) -> void:
    kind = enemy_kind
    _config = ENEMY_CONFIG.get(kind, ENEMY_CONFIG["skeleton"])
    max_health = float(_config["max_health"])
    health = max_health
    speed = float(_config["speed"])
    contact_damage = float(_config["contact_damage"])
    contact_distance = float(_config["contact_distance"])
    is_ranged = bool(_config.get("is_ranged", false))
    preferred_distance = float(_config.get("preferred_distance", 0.0))
    fire_interval = float(_config.get("fire_interval", 2.2))
    projectile_damage = float(_config.get("projectile_damage", 8.0))
    projectile_speed = float(_config.get("projectile_speed", 150.0))
    xp_value = int(_config.get("xp_value", 1))
    _fire_cooldown = randf_range(0.6, 1.4) if is_ranged else 0.0


func _ready() -> void:
    if _config.is_empty():
        setup("skeleton")
    var radius := float(_config.get("body_radius", 6.0))
    collision_layer = 2
    collision_mask = 2
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = radius
    shape.shape = circle
    add_child(shape)

    var actor: String = _config.get("actor", "skelet")
    var idle_fps := float(_config.get("idle_fps", 7.0))
    var run_fps := float(_config.get("run_fps", 9.0))
    _sprite = AnimatedSprite2D.new()
    _sprite.sprite_frames = SpriteFramesBuilder.build(actor, idle_fps, run_fps)
    add_child(_sprite)
    _play_anim("run")


func _physics_process(delta: float) -> void:
    if _dead:
        return
    _hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
    _sprite.modulate = (
        Color(1.0, 0.5, 0.5, 1.0) if _hit_flash_timer > 0.0 else Color(1.0, 1.0, 1.0, 1.0)
    )
    if player == null or not is_instance_valid(player):
        return
    var to_player: Vector2 = player.global_position - global_position
    var distance := to_player.length()
    if is_ranged:
        _update_ranged(delta, to_player, distance)
    else:
        _update_melee(to_player, distance)


func _update_melee(to_player: Vector2, distance: float) -> void:
    if distance > 1.0:
        velocity = to_player / distance * speed
        move_and_slide()
        _sprite.flip_h = velocity.x < 0.0
    else:
        velocity = Vector2.ZERO
    global_position = global_position.clamp(BOUNDS_MIN, BOUNDS_MAX)
    _play_anim("run")
    if contact_damage > 0.0 and distance <= contact_distance and player.has_method("take_damage"):
        player.take_damage(contact_damage)


func _update_ranged(delta: float, to_player: Vector2, distance: float) -> void:
    var moving := false
    if distance > preferred_distance + 15.0:
        velocity = to_player / distance * speed
        moving = true
    elif distance < preferred_distance - 15.0:
        velocity = -to_player / distance * speed
        moving = true
    else:
        velocity = Vector2.ZERO
    if moving:
        move_and_slide()
    global_position = global_position.clamp(BOUNDS_MIN, BOUNDS_MAX)
    _sprite.flip_h = to_player.x < 0.0
    _play_anim("run" if moving else "idle")

    _fire_cooldown = maxf(0.0, _fire_cooldown - delta)
    if _fire_cooldown <= 0.0 and distance <= 420.0:
        _fire_projectile(to_player)
        _fire_cooldown = fire_interval


func _fire_projectile(to_player: Vector2) -> void:
    var direction := to_player.normalized()
    if direction == Vector2.ZERO:
        direction = Vector2.RIGHT
    var projectile = ENEMY_PROJECTILE_SCENE.instantiate()
    projectile.direction = direction
    projectile.speed = projectile_speed
    projectile.damage = projectile_damage
    projectile.position = global_position + direction * 12.0
    get_parent().add_child(projectile)


func _play_anim(anim: String) -> void:
    if _current_anim == anim and _sprite.is_playing():
        return
    _current_anim = anim
    _sprite.play(anim)


func take_damage(amount: float) -> void:
    if _dead:
        return
    health -= amount
    _hit_flash_timer = 0.08
    if health <= 0.0:
        _dead = true
        died.emit(kind, global_position, xp_value)
        queue_free()
