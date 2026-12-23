extends Node2D

@export_multiline var text := ""


func interact():
    Sfx.play("paper", 0.1)
    GameState.show_note(text, self)
