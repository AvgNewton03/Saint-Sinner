extends Node

const SOUNDS := [
    "click", "lever", "flame", "crate", "plate", "reveal", "shard", "door", "locked",
    "pin", "miss", "snap", "alarm", "correct", "wrong", "paper", "bell",
    "crystal0", "crystal1", "crystal2", "crystal3", "hurt", "swing", "stun", "growl",
    "shoot", "star", "witch_hit", "witch_die", "spike", "dash", "charge", "shield",
]
const SONGS := ["jingle", "boss", "win", "lose"]

var streams := {}
var voices: Array[AudioStreamPlayer] = []
var music_player := AudioStreamPlayer.new()
var current_song := ""
var music_volume := 0.8
var effects_volume := 0.8


func _ready():
    process_mode = Node.PROCESS_MODE_ALWAYS
    get_tree().auto_accept_quit = false
    for sound in SOUNDS:
        streams[sound] = load("res://audio/%s.wav" % sound)
    for song in SONGS:
        streams[song] = load("res://audio/music_%s.wav" % song)
    for i in 10:
        var voice := AudioStreamPlayer.new()
        add_child(voice)
        voices.append(voice)
    add_child(music_player)
    _load_settings()
    _apply_music_volume()
    music_player.finished.connect(_on_song_finished)


func play(sound: String, pitch_wobble := 0.0, volume := 0.0):
    if not streams.has(sound):
        return
    var voice := voices[0]
    for candidate in voices:
        if not candidate.playing:
            voice = candidate
            break
    voice.stream = streams[sound]
    voice.pitch_scale = 1.0 + randf_range(-pitch_wobble, pitch_wobble)
    voice.volume_db = volume + linear_to_db(maxf(effects_volume, 0.0001))
    voice.play()


func music(song: String):
    if song == current_song and music_player.playing:
        return
    current_song = song
    music_player.stream = streams[song]
    music_player.play()


func set_music_volume(value: float):
    music_volume = value
    _apply_music_volume()
    _save_settings()


func set_effects_volume(value: float):
    effects_volume = value
    _save_settings()


func _apply_music_volume():
    music_player.volume_db = -9.0 + linear_to_db(maxf(music_volume, 0.0001))


func _load_settings():
    var config := ConfigFile.new()
    if config.load("user://settings.cfg") == OK:
        music_volume = config.get_value("audio", "music", music_volume)
        effects_volume = config.get_value("audio", "effects", effects_volume)


func _save_settings():
    var config := ConfigFile.new()
    config.set_value("audio", "music", music_volume)
    config.set_value("audio", "effects", effects_volume)
    config.save("user://settings.cfg")


func _on_song_finished():
    if current_song in ["jingle", "boss"]:
        music_player.play()



func _notification(what):
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        quit_game()


func quit_game():
    music_player.stop()
    for voice in voices:
        voice.stop()
    await get_tree().create_timer(0.15).timeout
    music_player.stream = null
    for voice in voices:
        voice.stream = null
    streams.clear()
    get_tree().quit()
