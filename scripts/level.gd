extends Node2D


func _ready():
    if not GameState.running:
        GameState.new_game()
    GameState.level_start_shards = GameState.shards
    GameState.caught_text = "The witch's minions caught you and dragged you to the dungeon."
    Sfx.music("jingle")
