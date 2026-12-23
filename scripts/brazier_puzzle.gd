extends Node2D

signal solved

@export var chains: Array[String] = []

var is_solved := false
var braziers := {}


func _ready():
	for child in get_children():
		if child.has_method("toggle"):
			braziers[child.id] = child
		elif child.has_signal("pulled"):
			child.pulled.connect(_on_lever_pulled)


func _on_lever_pulled(lever):
	if is_solved:
		return
	for id in chains[lever.id].split(","):
		braziers[int(id)].toggle()
	Sfx.play("flame", 0.1, -4.0)
	if braziers.values().all(func(brazier): return brazier.lit):
		is_solved = true
		Sfx.play("correct")
		GameState.say("All five flames roar! The witch's seal on this room breaks.")
		solved.emit()
