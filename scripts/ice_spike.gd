extends Node2D

var delay := 0.8
var radius := 40.0
var elapsed := 0.0
var burst := false


func _ready():
    z_index = -1


func _process(delta):
    elapsed += delta
    if not burst and elapsed >= delay:
        _burst()
    queue_redraw()


func _draw():
    if not burst:
        var progress := elapsed / delay
        draw_circle(Vector2.ZERO, radius, Color(1, 0.2, 0.3, 0.15))
        draw_circle(Vector2.ZERO, radius * progress, Color(1, 0.3, 0.3, 0.35))
        draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(1, 0.4, 0.4, 0.9), 2.0)
        return
    var fade := clampf(1.0 - (elapsed - delay) / 0.35, 0.0, 1.0)
    for i in 7:
        var angle := i * TAU / 7.0
        var base := Vector2(cos(angle), sin(angle) * 0.5) * radius * 0.55
        var height := 30.0 + (i % 3) * 10.0
        var shard := PackedVector2Array([base + Vector2(-8, 0), base + Vector2(8, 0), base + Vector2(0, -height)])
        draw_colored_polygon(shard, Color(0.75, 0.92, 1.0, fade))


func _burst():
    burst = true
    z_index = 0
    Sfx.play("spike", 0.1, -3.0)
    var player := get_tree().get_first_node_in_group("player") as Node2D
    if player and player.global_position.distance_to(global_position) < radius:
        player.take_damage(1, global_position)
    await get_tree().create_timer(0.35).timeout
    queue_free()
