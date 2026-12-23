extends Node2D

@export var puzzle: Node
@export var cost := 5.0


func interact():
    if puzzle.is_solved:
        GameState.say("No need. That puzzle is already solved.")
        return
    puzzle.reset()
    $Sprite2D.flip_h = not $Sprite2D.flip_h
    Sfx.play("lever")
    Sfx.play("crate", 0.0, -3.0)
    GameState.penalty(cost, "Gears grind. The crates slide back to the start.")
