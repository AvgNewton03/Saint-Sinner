extends Control


func _ready():
    Sfx.music("jingle")
    $VBox/Start.pressed.connect(_start)
    $VBox/Quit.pressed.connect(Sfx.quit_game)
    $VBox/Quit.visible = not OS.has_feature("web")
    $VBox/Start.grab_focus()


func _start():
    Sfx.play("click")
    GameState.go_to("res://scenes/ui/intro.tscn")
