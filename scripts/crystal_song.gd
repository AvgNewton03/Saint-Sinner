extends Node2D

signal solved

@export var verses: Array[int] = [4, 5, 6]
@export var mistake_cost := 12.0

var is_solved := false
var awake := false
var performing := false
var verse := 0
var progress := 0
var song: Array[int] = []
var crystals := {}


func _ready():
    for child in get_children():
        if child.has_signal("touched"):
            crystals[child.id] = child
            child.touched.connect(_on_crystal_touched)
        elif child.has_signal("rung"):
            child.rung.connect(_on_bell_rung)


func _on_bell_rung():
    if is_solved or performing:
        return
    if not awake:
        awake = true
        verse = 0
    _perform_verse()


func _compose(length: int):
    song.clear()
    while song.size() < length:
        var note := randi() % crystals.size()
        if song.size() >= 2 and song[-1] == note and song[-2] == note:
            continue
        song.append(note)


func _perform_verse():
    performing = true
    progress = 0
    _compose(verses[verse])
    GameState.say("Watch the crystals... (verse %d of %d)" % [verse + 1, verses.size()])
    await get_tree().create_timer(1.4).timeout
    var gap := maxf(0.75 - verse * 0.1, 0.5)
    for note in song:
        crystals[note].flash()
        await get_tree().create_timer(gap).timeout
    performing = false
    GameState.say("Your turn. Touch them in the same order.")


func _on_crystal_touched(crystal):
    if is_solved or performing:
        return
    crystal.flash()
    if not awake:
        GameState.say("The crystals are asleep. Maybe the bell wakes them?")
        return
    if crystal.id != song[progress]:
        awake = false
        Sfx.play("wrong")
        GameState.penalty(mistake_cost, "Wrong crystal! The song falls apart. Ring the bell to start over.")
        return
    progress += 1
    if progress < song.size():
        return
    verse += 1
    if verse == verses.size():
        is_solved = true
        Sfx.play("correct")
        GameState.say("The crystals sing together!")
        solved.emit()
        return
    performing = true
    Sfx.play("correct", 0.0, -4.0)
    GameState.say("Good... but the song changes. Listen again.")
    await get_tree().create_timer(1.0).timeout
    _perform_verse()
