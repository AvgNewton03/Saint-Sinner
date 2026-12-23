extends Node2D

signal solved

const KEYPAD := preload("res://scenes/ui/keypad_popup.tscn")

@export var code := "0000"
@export var mistake_cost := 20.0

var is_solved := false


func interact():
    if is_solved:
        GameState.say("The lock is already open.")
        return
    Sfx.play("click")
    var keypad := KEYPAD.instantiate()
    keypad.submitted.connect(_check)
    get_tree().current_scene.add_child(keypad)


func _check(attempt: String):
    if attempt == "":
        return
    if attempt == code:
        is_solved = true
        Sfx.play("correct")
        GameState.say("The keypad flashes green.")
        solved.emit()
    else:
        Sfx.play("alarm")
        GameState.penalty(mistake_cost, "WRONG CODE! An alarm shrieks through the castle.")
