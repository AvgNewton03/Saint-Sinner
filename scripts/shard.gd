extends Area2D

signal solved

@export var hidden_until: Node

var is_solved := false


func _ready():
    body_entered.connect(_on_body_entered)
    if hidden_until:
        hide()
        monitoring = false
        hidden_until.solved.connect(_appear)
    var bob := create_tween().set_loops()
    bob.tween_property($Sprite2D, "position:y", -4.0, 0.6).set_trans(Tween.TRANS_SINE)
    bob.tween_property($Sprite2D, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)


func _appear():
    show()
    set_deferred("monitoring", true)
    Sfx.play("reveal")
    GameState.say("Something glimmers on the carpet...")


func _on_body_entered(body):
    if is_solved or not body.is_in_group("player"):
        return
    is_solved = true
    hide()
    set_deferred("monitoring", false)
    Sfx.play("shard")
    GameState.add_shard()
    solved.emit()
