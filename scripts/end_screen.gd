extends Control

@export var is_win := false


func _ready():
	if is_win:
		Sfx.music("win")
		$Body.text = "The Saint has his castle, his reindeer and every last gift.\nThe Sinner got out with %s to spare.\nMerry Christmas." % GameState.clock_text()
	else:
		Sfx.music("lose")
		$Body.text = GameState.end_text
	$Button.pressed.connect(_back_to_menu)
	$Button.grab_focus()


func _back_to_menu():
	Sfx.play("click")
	GameState.go_to("res://scenes/ui/main_menu.tscn")
