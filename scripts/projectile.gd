extends Area2D

const BOLT_TEXTURE := preload("res://assets/generated/player_projectile.png")

var direction := Vector2.RIGHT
var speed := 340.0
var damage := 12.0
var life_time := 1.2
var _spent := false


func _ready() -> void:
    collision_layer = 4
    collision_mask = 2
    monitoring = true
    monitorable = false
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 5.0
    shape.shape = circle
    add_child(shape)
    var sprite := Sprite2D.new()
    sprite.texture = BOLT_TEXTURE
    add_child(sprite)
    body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    life_time -= delta
    if (
        life_time <= 0.0
        or global_position.x < -32.0
        or global_position.x > 672.0
        or global_position.y < -32.0
        or global_position.y > 392.0
    ):
        queue_free()


func _on_body_entered(body) -> void:
    if _spent:
        return
    if body.has_method("take_damage"):
        _spent = true
        body.take_damage(damage)
        queue_free()
