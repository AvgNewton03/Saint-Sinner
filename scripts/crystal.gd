extends Node2D

signal touched(crystal)

@export var id := 0
@export var color := Color.WHITE

@onready var sprite: Sprite2D = $Sprite2D


func _ready():
	sprite.modulate = color.darkened(0.45)


func interact():
	touched.emit(self)


func flash():
	Sfx.play("crystal%d" % id)
	sprite.modulate = color.lightened(0.5)
	sprite.scale = Vector2(1.25, 1.25)
	var fade := create_tween().set_parallel()
	fade.tween_property(sprite, "modulate", color.darkened(0.45), 0.45)
	fade.tween_property(sprite, "scale", Vector2.ONE, 0.45)
