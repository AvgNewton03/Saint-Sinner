extends StaticBody2D

const LOCKPICK := preload("res://scenes/ui/lockpick.tscn")

@export var requirements: Array[Node] = []
@export var needs_lockpick := true
@export var lockpick_pins := 3
@export var lockpick_zone := 50.0
@export var lockpick_speed := 0.8
@export_file("*.tscn") var next_scene := ""
@export var open_texture: Texture2D

var open := false


func _ready():
	$ExitZone.body_entered.connect(_on_exit_entered)


func interact():
	if open:
		return
	var still_locked := requirements.filter(func(lock): return not lock.is_solved).size()
	if still_locked > 0:
		Sfx.play("locked")
		GameState.say("Sealed by witch-magic. %d lock(s) in this room still hold it shut." % still_locked)
		return
	if not needs_lockpick:
		_open()
		return
	var lockpick := LOCKPICK.instantiate()
	lockpick.pins = lockpick_pins
	lockpick.zone_width = lockpick_zone
	lockpick.start_speed = lockpick_speed
	lockpick.finished.connect(_on_lockpick_finished)
	get_tree().current_scene.add_child(lockpick)


func _on_lockpick_finished(success: bool):
	if success:
		_open()
	else:
		Sfx.play("snap")
		GameState.penalty(8.0, "The pick snapped! You fumble for a new one.")


func _open():
	open = true
	$Sprite2D.texture = open_texture
	$CollisionShape2D.set_deferred("disabled", true)
	Sfx.play("door")
	GameState.say("The door creaks open...")


func _on_exit_entered(body):
	if open and body.is_in_group("player") and next_scene != "":
		GameState.go_to(next_scene)
