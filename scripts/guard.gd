extends CharacterBody2D

@export var patrol := Vector2(256, 0)
@export var speed := 90.0

var start: Vector2
var heading_out := true
var stunned := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var hurt_zone: Area2D = $Hurt


func _ready():
	start = global_position


func _physics_process(delta):
	if stunned > 0.0:
		stunned -= delta
		sprite.modulate = Color(0.55, 0.55, 1.0) if stunned > 0.0 else Color.WHITE
		return
	var target := start + patrol if heading_out else start
	if global_position.distance_to(target) < 4.0:
		heading_out = not heading_out
	velocity = global_position.direction_to(target) * speed
	if velocity.x != 0.0:
		sprite.flip_h = velocity.x < 0.0
	move_and_slide()
	for body in hurt_zone.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.take_damage(1, global_position)


func take_damage(_amount: int):
	stunned = 2.0
	Sfx.play("stun")
