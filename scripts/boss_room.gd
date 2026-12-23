extends Node2D

const STAR_ORB := preload("res://scripts/star_orb.gd")
const STAR_TEXTURE := preload("res://assets/star_bolt.png")

var carrying := false
var orb: Node2D
var open_spots: Array[Vector2] = []
var carried_star := Sprite2D.new()
var orb_timer := Timer.new()
var finished := false

@onready var witch := $World/Witch
@onready var santa := $World/Santa
@onready var player := $World/Player
@onready var health_bar: ProgressBar = $BossUI/BossBar
@onready var status: Label = $BossUI/Status
@onready var hint: Label = $BossUI/Hint


func _ready():
	if not GameState.running:
		GameState.new_game()
		GameState.shards = 3
	GameState.level_start_shards = GameState.shards
	GameState.caught_text = "The witch's magic overwhelmed you. The castle is hers, and Christmas is lost."
	Sfx.music("boss")
	santa.start_channeling()

	health_bar.max_value = witch.max_hp
	health_bar.value = witch.max_hp
	witch.hp_changed.connect(func(hp, _max_hp): health_bar.value = hp)
	witch.shield_changed.connect(_on_shield_changed)
	witch.blocked.connect(_on_hit_blocked)
	witch.died.connect(_on_witch_died)

	var walls: TileMapLayer = $World/Walls
	for x in range(1, 14):
		for y in range(2, 7):
			if walls.get_cell_source_id(Vector2i(x, y)) == -1:
				open_spots.append(Vector2(x * 64 + 32, y * 64 + 60))

	carried_star.texture = STAR_TEXTURE
	carried_star.scale = Vector2(1.6, 1.6)
	carried_star.position = Vector2(0, -84)
	carried_star.hide()
	player.add_child(carried_star)

	orb_timer.one_shot = true
	orb_timer.timeout.connect(_drop_star)
	add_child(orb_timer)
	orb_timer.start(3.0)

	status.text = "SHIELDED"
	hint.text = "Her shield blocks your attacks. Grab a falling star and run it to Santa!"
	GameState.say("Shift to dash through danger. Space to strike when her shield is down.")


func _process(_delta):
	if carrying and player.global_position.distance_to(santa.global_position) < 60.0:
		carrying = false
		carried_star.hide()
		hint.text = ""
		santa.hurl_star_at(witch, _on_star_hit)


func _drop_star():
	if finished:
		return
	if orb != null or carrying or not witch.shielded:
		orb_timer.start(1.5)
		return
	var spots := open_spots.filter(func(spot):
		return spot.distance_to(witch.global_position) > 160.0 \
			and spot.distance_to(player.global_position) > 140.0 \
			and spot.distance_to(santa.global_position) > 160.0)
	if spots.is_empty():
		spots = open_spots
	orb = STAR_ORB.new()
	orb.position = spots.pick_random()
	orb.collected.connect(_on_star_collected)
	$World.add_child(orb)
	GameState.say("A star falls from the sky!")


func _on_star_collected():
	orb = null
	carrying = true
	carried_star.show()
	Sfx.play("shard")
	GameState.say("Got it! Run it to Santa!")


func _on_star_hit():
	if is_instance_valid(witch) and not witch.dead:
		witch.break_shield()


func _on_shield_changed(shielded: bool):
	if shielded:
		status.text = "SHIELDED"
		status.modulate = Color(0.8, 0.6, 1)
		orb_timer.start(2.5)
	else:
		status.text = "SHIELD BROKEN - STRIKE NOW!"
		status.modulate = Color(1, 0.9, 0.3)


func _on_hit_blocked():
	if hint.text == "" and not carrying:
		hint.text = "Your blade bounces off! Only Santa's star can break her shield."


func _on_witch_died():
	finished = true
	player.invulnerable = true
	status.text = ""
	hint.text = ""
	if orb:
		orb.queue_free()
	GameState.say("The witch is defeated!")
	await get_tree().create_timer(2.0).timeout
	GameState.win()
