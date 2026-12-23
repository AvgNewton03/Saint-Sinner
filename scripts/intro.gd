extends Control

const PAGES := [
    "Six hours before Christmas, a witch seized Santa's castle at the North Pole.",
    "His reindeer are gone. The gifts are gone. And inside his own walls, the Saint's magic doesn't work.",
    "So Santa did something he has never done before. He called a Sinner, the best thief alive.",
    "Three sealed rooms. Three shards of Santa's power. Every mistake costs time.",
    "Find the shards. Break the seals. Save Christmas.\n\n[E] to begin",
]

var page := 0


func _ready():
    $Label.text = PAGES[0]


func _unhandled_input(event):
    var clicked: bool = event is InputEventMouseButton and event.pressed
    if not (clicked or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
        return
    Sfx.play("paper", 0.1)
    page += 1
    if page < PAGES.size():
        $Label.text = PAGES[page]
        return
    GameState.new_game()
    GameState.go_to("res://scenes/levels/level_1.tscn")
