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
    "big_demon": {
        "actor": "big_demon",
        "max_health": 1200.0,
        "speed": 55.0,
        "contact_damage": 20.0,
        "contact_distance": 28.0,
        "body_radius": 14.0,
        "is_ranged": false,
        "is_boss": true,
        "dash_interval": 3.5,
        "dash_speed": 190.0,
        "dash_duration": 0.45,
        "ring_interval": 4.5,
        "ring_bullet_count": 12,
        "ring_bullet_speed": 115.0,
        "ring_bullet_damage": 8.0,
        "idle_fps": 5.0,
        "run_fps": 8.0,
        "xp_value": 0,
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
var is_boss := false
var dash_interval := 3.5
var dash_speed := 190.0
var dash_duration := 0.45
var ring_interval := 4.5
var ring_bullet_count := 12
var ring_bullet_speed := 115.0
var ring_bullet_damage := 8.0

var _config: Dictionary = {}
var _dead := false
var _hit_flash_timer := 0.0
var _fire_cooldown := 0.0
var _dash_cooldown := 0.0
var _dash_time_left := 0.0
var _dash_direction := Vector2.RIGHT
var _ring_cooldown := 0.0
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
    is_boss = bool(_config.get("is_boss", false))
    dash_interval = float(_config.get("dash_interval", 3.5))
    dash_speed = float(_config.get("dash_speed", 190.0))
    dash_duration = float(_config.get("dash_duration", 0.45))
    ring_interval = float(_config.get("ring_interval", 4.5))
    ring_bullet_count = int(_config.get("ring_bullet_count", 12))
    ring_bullet_speed = float(_config.get("ring_bullet_speed", 115.0))
    ring_bullet_damage = float(_config.get("ring_bullet_damage", 8.0))
    _fire_cooldown = randf_range(0.6, 1.4) if is_ranged else 0.0
    _dash_cooldown = dash_interval
    _ring_cooldown = ring_interval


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
    if is_boss:
        _update_boss(delta, to_player, distance)
    elif is_ranged:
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


func _update_boss(delta: float, to_player: Vector2, distance: float) -> void:
    _dash_cooldown = maxf(0.0, _dash_cooldown - delta)
    _ring_cooldown = maxf(0.0, _ring_cooldown - delta)
    if _dash_time_left > 0.0:
        _dash_time_left = maxf(0.0, _dash_time_left - delta)
        velocity = _dash_direction * dash_speed
        move_and_slide()
    else:
        if distance > 1.0:
            velocity = to_player / distance * speed
            move_and_slide()
            _sprite.flip_h = velocity.x < 0.0
        else:
            velocity = Vector2.ZERO
        if _dash_cooldown <= 0.0 and distance > 1.0:
            _dash_direction = to_player / distance
            _dash_time_left = dash_duration
            _dash_cooldown = dash_interval
    global_position = global_position.clamp(BOUNDS_MIN, BOUNDS_MAX)
    _play_anim("run")
    if _ring_cooldown <= 0.0:
        _fire_ring()
        _ring_cooldown = ring_interval
    var current_distance: float = player.global_position.distance_to(global_position)
    if contact_damage > 0.0 and current_distance <= contact_distance and player.has_method("take_damage"):
        player.take_damage(contact_damage)


func _fire_ring() -> void:
    var count := maxi(1, ring_bullet_count)
    for i in range(count):
        var angle := TAU * float(i) / float(count)
        var direction := Vector2.RIGHT.rotated(angle)
        var projectile = ENEMY_PROJECTILE_SCENE.instantiate()
        projectile.direction = direction
        projectile.speed = ring_bullet_speed
        projectile.damage = ring_bullet_damage
        projectile.position = global_position + direction * 14.0
        get_parent().add_child(projectile)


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
        AudioManager.play_sfx("enemy_die")
        died.emit(kind, global_position, xp_value)
        queue_free()
    else:
        AudioManager.play_sfx("hit")
