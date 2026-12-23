extends Node2D

signal collected

const TEXTURE := preload("res://assets/star_bolt.png")

var sprite := Sprite2D.new()
var age := 0.0


func _ready():
    sprite.texture = TEXTURE
    sprite.scale = Vector2(2, 2)
    add_child(sprite)
    Sfx.play("reveal")


func _process(delta):
    age += delta
    sprite.position.y = -26.0 + sin(age * 4.0) * 5.0
    sprite.rotation = sin(age * 2.0) * 0.3
    queue_redraw()
    var player := get_tree().get_first_node_in_group("player") as Node2D
    if player and player.global_position.distance_to(global_position) < 34.0:
        collected.emit()
        queue_free()


func _draw():
    draw_circle(Vector2(0, -26), 22.0 + sin(age * 6.0) * 3.0, Color(1, 0.9, 0.4, 0.25))
    draw_circle(Vector2(0, 0), 14.0, Color(1, 0.9, 0.4, 0.15))
