extends Area2D

const TEXTURE := preload("res://assets/generated/enemy_projectile.png")

var direction := Vector2.RIGHT
var speed := 150.0
var damage := 8.0
var life_time := 5.0
var _spent := false


func _ready() -> void:
    collision_layer = 8
    collision_mask = 1
    monitoring = true
    monitorable = false
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 4.0
    shape.shape = circle
    add_child(shape)
    var sprite := Sprite2D.new()
    sprite.texture = TEXTURE
    add_child(sprite)
    body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    life_time -= delta
    if (
        life_time <= 0.0
        or global_position.x < -40.0
        or global_position.x > 680.0
        or global_position.y < -40.0
        or global_position.y > 400.0
    ):
        queue_free()


func _on_body_entered(body) -> void:
    if _spent:
        return
    if body.has_method("take_damage"):
        _spent = true
        body.take_damage(damage)
        queue_free()
