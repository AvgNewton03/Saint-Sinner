extends Node2D

signal pulled(lever)

@export var id := 0


func interact():
	$Sprite2D.flip_h = not $Sprite2D.flip_h
	Sfx.play("lever", 0.08)
	pulled.emit(self)
