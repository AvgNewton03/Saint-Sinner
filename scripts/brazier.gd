extends Node2D

const LIT := preload("res://assets/lamp_on.png")
const DARK := preload("res://assets/lamp_off.png")

@export var id := 0
@export var lit := false


func _ready():
	$Sprite2D.texture = LIT if lit else DARK


func toggle():
	lit = not lit
	$Sprite2D.texture = LIT if lit else DARK
