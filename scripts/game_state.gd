extends Node

signal shards_changed(count)
signal hp_changed(hp)
signal message(text)
signal note_shown(text, source)

const START_TIME := 600.0
const DISPLAY_HOURS := 6.0
const MAX_HP := 5

var time_left := START_TIME
var shards := 0
var hp := MAX_HP
var running := false
var busy := false
var end_text := ""
var level_start_shards := 0
var caught_text := ""


func new_game():
	time_left = START_TIME
	shards = 0
	hp = MAX_HP
	busy = false
	running = true


func _process(delta):
	if not running:
		return
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		lose("Midnight struck before you got out. Christmas is ruined.")


func clock_text() -> String:
	var seconds := maxi(int(time_left / START_TIME * DISPLAY_HOURS * 3600.0), 0)
	return "%d:%02d:%02d" % [floori(seconds / 3600.0), floori(seconds / 60.0) % 60, seconds % 60]


func add_shard():
	shards += 1
	shards_changed.emit(shards)
	say("Shard %d of 3 found!" % shards)


func penalty(seconds: float, text: String):
	time_left = maxf(time_left - seconds, 1.0)
	say("%s  (-%d min)" % [text, int(seconds / START_TIME * DISPLAY_HOURS * 60.0)])


func damage(amount: int):
	hp -= amount
	hp_changed.emit(hp)
	Sfx.play("hurt")
	if hp <= 0:
		lose(caught_text)


func say(text: String):
	message.emit(text)


func show_note(text: String, source: Node2D):
	note_shown.emit(text, source)


func go_to(path: String):
	busy = false
	get_tree().paused = false
	get_tree().change_scene_to_file.call_deferred(path)


func lose(text: String):
	if not running:
		return
	running = false
	end_text = text
	go_to("res://scenes/ui/game_over.tscn")


func win():
	running = false
	go_to("res://scenes/ui/win.tscn")
