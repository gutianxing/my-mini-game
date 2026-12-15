extends Node2D

signal collected(value: int)

const TEXTURE := preload("res://assets/generated/xp_orb.png")
const MAGNET_RADIUS := 72.0
const MAGNET_ACCELERATION := 900.0
const MAX_MAGNET_SPEED := 600.0
const BOB_HEIGHT := 1.5

var player
var value := 1
var _magnet_speed := 0.0
var _bob_time := 0.0
var _sprite: Sprite2D


func _ready() -> void:
    var sprite := Sprite2D.new()
    sprite.texture = TEXTURE
    add_child(sprite)
    _sprite = sprite


func _physics_process(delta: float) -> void:
    _bob_time += delta
    _sprite.position.y = sin(_bob_time * 5.0) * BOB_HEIGHT
    if player == null or not is_instance_valid(player):
        return
    var offset: Vector2 = player.global_position - global_position
    var distance := offset.length()
    if distance > MAGNET_RADIUS:
        _magnet_speed = 0.0
        return
    _magnet_speed = minf(_magnet_speed + MAGNET_ACCELERATION * delta, MAX_MAGNET_SPEED)
    var step := _magnet_speed * delta
    if step >= distance:
        collected.emit(value)
        queue_free()
        return
    global_position += offset / distance * step
