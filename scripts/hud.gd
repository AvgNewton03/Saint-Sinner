extends CanvasLayer

const NOTE_RANGE := 160.0

var note_source: Node2D

@onready var clock: Label = $Timer
@onready var shard_label: Label = $Shards
@onready var hp_label: Label = $HP
@onready var message_label: Label = $Msg


func _ready():
	GameState.message.connect(_show_message)
	GameState.note_shown.connect(_show_note)
	GameState.shards_changed.connect(_update_shards)
	GameState.hp_changed.connect(_update_hp)
	_update_shards(GameState.shards)
	_update_hp(GameState.hp)
	message_label.text = ""


func _process(_delta):
	clock.text = "Christmas in " + GameState.clock_text()
	clock.modulate = Color.RED if GameState.time_left < 60.0 else Color.WHITE
	if note_source == null:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(note_source) or player == null or player.global_position.distance_to(note_source.global_position) > NOTE_RANGE:
		note_source = null
		message_label.text = ""


func _update_shards(count: int):
	shard_label.text = "Shards: %d/3" % count


func _update_hp(hp: int):
	hp_label.text = "HP: " + "♥".repeat(maxi(hp, 0)) + "♡".repeat(maxi(GameState.MAX_HP - hp, 0))


func _show_note(text: String, source: Node2D):
	note_source = source
	message_label.text = text


func _show_message(text: String):
	note_source = null
	message_label.text = text
	await get_tree().create_timer(3.5).timeout
	if message_label.text == text:
		message_label.text = ""
