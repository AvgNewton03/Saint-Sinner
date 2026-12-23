extends Node2D

const STAR_TEXTURE := preload("res://assets/star_bolt.png")

@export var follows := true

var player: Node2D


func _process(delta):
    if not follows:
        return
    if player == null:
        player = get_tree().get_first_node_in_group("player")
        return
    var spot := player.global_position + Vector2(-48, 8)
    global_position = global_position.lerp(spot, 1.0 - exp(-5.0 * delta))


func start_channeling():
    follows = false
    var glow := create_tween().set_loops()
    glow.tween_property($Sprite2D, "modulate", Color(1.4, 1.3, 0.8), 0.6)
    glow.tween_property($Sprite2D, "modulate", Color.WHITE, 0.6)


func hurl_star_at(target: Node2D, on_hit: Callable):
    Sfx.play("bell")
    Sfx.play("star")
    var star := Sprite2D.new()
    star.texture = STAR_TEXTURE
    star.scale = Vector2(3, 3)
    star.z_index = 5
    get_parent().add_child(star)
    star.global_position = global_position + Vector2(0, -40)
    var flight := star.create_tween().set_parallel()
    flight.tween_property(star, "global_position", target.global_position + Vector2(0, -40), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    flight.tween_property(star, "rotation", TAU * 2.0, 0.45)
    await flight.finished
    star.queue_free()
    on_hit.call()
