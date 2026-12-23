extends Node2D

signal changed

var pressed := false


func _physics_process(_delta):
    var crate_on_top := false
    for crate in get_tree().get_nodes_in_group("box"):
        if not crate.moving and crate.global_position.distance_to(global_position) < 8.0:
            crate_on_top = true
            break
    if crate_on_top == pressed:
        return
    pressed = crate_on_top
    modulate = Color(0.5, 1.0, 0.5) if pressed else Color.WHITE
    if pressed:
        Sfx.play("plate")
    changed.emit()
