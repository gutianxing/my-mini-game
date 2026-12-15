extends CharacterBody2D

signal died

const SpriteFramesBuilder := preload("res://scripts/sprite_frames_builder.gd")

const ACTOR := "skelet"
const SPEED := 55.0
const MAX_HEALTH := 30.0
const CONTACT_DAMAGE := 10.0
const CONTACT_DISTANCE := 16.0

var player
var health := MAX_HEALTH
var speed := SPEED
var contact_damage := CONTACT_DAMAGE

var _dead := false
var _hit_flash_timer := 0.0
var _sprite: AnimatedSprite2D


func _ready() -> void:
    collision_layer = 2
    collision_mask = 2
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 6.0
    shape.shape = circle
    add_child(shape)

    _sprite = AnimatedSprite2D.new()
    _sprite.sprite_frames = SpriteFramesBuilder.build(ACTOR, 7.0, 9.0)
    _sprite.play("run")
    add_child(_sprite)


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
    if distance > 1.0:
        velocity = to_player / distance * speed
        move_and_slide()
        _sprite.flip_h = velocity.x < 0.0
    else:
        velocity = Vector2.ZERO
    if distance <= CONTACT_DISTANCE and player.has_method("take_damage"):
        player.take_damage(contact_damage)


func take_damage(amount: float) -> void:
    if _dead:
        return
    health -= amount
    _hit_flash_timer = 0.08
    if health <= 0.0:
        _dead = true
        died.emit()
        queue_free()
