extends Area2D

var direction := Vector2.RIGHT
var speed := 150.0


func _ready():
    body_entered.connect(_on_body_entered)
    get_tree().create_timer(5.0).timeout.connect(queue_free)


func _physics_process(delta):
    position += direction * speed * delta
    rotation += delta * 6.0


func _on_body_entered(body):
    if body.is_in_group("player"):
        body.take_damage(1, global_position)
        queue_free()
    elif body is TileMapLayer:
        queue_free()
