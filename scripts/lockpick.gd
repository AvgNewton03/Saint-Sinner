extends CanvasLayer

signal finished(success: bool)

const SPEED_STEP := 0.08
const MAX_SPEED := 1.15
const MIN_ZONE := 36.0
const MAX_MISSES := 3
const GRACE := 6.0

var pins := 3
var zone_width := 50.0
var start_speed := 0.8

var position_on_bar := 0.0
var direction := 1.0
var speed := 0.8
var hits := 0
var misses := 0
var paused_for := 0.0
var ready_for_input := false

@onready var bar: ColorRect = $Panel/Bar
@onready var zone: ColorRect = $Panel/Bar/Zone
@onready var needle: ColorRect = $Panel/Bar/Needle
@onready var label: Label = $Panel/Label


func _ready():
    GameState.busy = true
    speed = minf(start_speed, MAX_SPEED)
    zone.size.x = maxf(zone_width, MIN_ZONE)
    _move_zone()
    _update_label()
    await get_tree().process_frame
    ready_for_input = true


func _process(delta):
    if paused_for > 0.0:
        paused_for -= delta
        return
    position_on_bar += direction * speed * delta
    if position_on_bar >= 1.0 or position_on_bar <= 0.0:
        position_on_bar = clampf(position_on_bar, 0.0, 1.0)
        direction = -direction
    needle.position.x = position_on_bar * (bar.size.x - needle.size.x)


func _unhandled_input(event):
    if not ready_for_input or paused_for > 0.0:
        return
    if event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        GameState.busy = false
        GameState.say("You step away from the lock.")
        queue_free()
    elif event.is_action_pressed("interact"):
        get_viewport().set_input_as_handled()
        _try_pin()


func _try_pin():
    var needle_center := needle.position.x + needle.size.x / 2.0
    var inside := needle_center >= zone.position.x - GRACE and needle_center <= zone.position.x + zone.size.x + GRACE
    if inside:
        hits += 1
        Sfx.play("pin", 0.05)
        zone.color = Color(0.6, 1.0, 0.6)
        _update_label()
        if hits >= pins:
            await _hold(0.3)
            _finish(true)
            return
        await _hold(0.35)
        speed = minf(speed + SPEED_STEP, MAX_SPEED)
        zone.size.x = maxf(zone.size.x - 3.0, MIN_ZONE)
        _move_zone()
    else:
        misses += 1
        Sfx.play("miss")
        zone.color = Color(0.9, 0.2, 0.2)
        _update_label()
        if misses >= MAX_MISSES:
            await _hold(0.4)
            _finish(false)
            return
        GameState.penalty(3.0, "Scrape! The pin slipped.")
        await _hold(0.4)
        zone.color = Color(0.2, 0.8, 0.3)


func _hold(seconds: float):
    paused_for = seconds
    await get_tree().create_timer(seconds).timeout


func _move_zone():
    var room := bar.size.x - zone.size.x
    var needle_center := needle.position.x + needle.size.x / 2.0
    var x := randf_range(0.0, room)
    for attempt in 10:
        if absf(x + zone.size.x / 2.0 - needle_center) > bar.size.x * 0.3:
            break
        x = randf_range(0.0, room)
    zone.position.x = x
    zone.color = Color(0.2, 0.8, 0.3)


func _update_label():
    var miss_text := "   misses %d/%d" % [misses, MAX_MISSES] if misses > 0 else ""
    label.text = "Press E in the green!   pins %d/%d%s" % [hits, pins, miss_text]


func _finish(success: bool):
    GameState.busy = false
    finished.emit(success)
    queue_free()
