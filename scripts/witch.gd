extends CharacterBody2D

signal hp_changed(hp: int, max_hp: int)
signal shield_changed(shielded: bool)
signal blocked
signal died

const BOLT := preload("res://scenes/boss/projectile.tscn")
const SPIKE := preload("res://scripts/ice_spike.gd")
const SOLDIER := preload("res://scenes/enemies/guard.tscn")

@export var max_hp := 24
@export var hits_per_opening := 6
@export var dizzy_time := 4.5

var hp := 24
var shielded := true
var dead := false
var attacking := false
var dash_velocity := Vector2.ZERO
var hits_this_opening := 0
var opening := 0
var phase := 1
var soldiers: Array[Node] = []

@onready var sprite: Sprite2D = $Sprite2D
@onready var hurt_zone: Area2D = $Hurt
@onready var attack_timer: Timer = $StateTimer


func _ready():
    hp = max_hp
    attack_timer.timeout.connect(_next_attack)
    attack_timer.start(2.0)


func _player() -> Node2D:
    return get_tree().get_first_node_in_group("player")


func _wait(seconds: float):
    await get_tree().create_timer(seconds).timeout


func _physics_process(_delta):
    queue_redraw()
    var player := _player()
    if dead or player == null:
        return
    if not shielded:
        velocity = Vector2.ZERO
    elif dash_velocity != Vector2.ZERO:
        velocity = dash_velocity
    elif attacking:
        velocity = Vector2.ZERO
    else:
        velocity = global_position.direction_to(player.global_position) * (40.0 + phase * 15.0)
    move_and_slide()
    if shielded:
        for body in hurt_zone.get_overlapping_bodies():
            if body.is_in_group("player"):
                body.take_damage(1, global_position)


func _draw():
    if dead:
        return
    var now := Time.get_ticks_msec() / 1000.0
    var center := Vector2(0, -40)
    if shielded:
        var pulse := 0.5 + 0.5 * sin(now * 5.0)
        draw_circle(center, 48.0, Color(0.55, 0.35, 1.0, 0.1 + 0.08 * pulse))
        draw_arc(center, 48.0, 0.0, TAU, 40, Color(0.8, 0.6, 1.0, 0.75), 2.5)
        return
    for i in 3:
        var angle := now * 4.0 + i * TAU / 3.0
        draw_circle(Vector2(0, -98) + Vector2(cos(angle) * 20.0, sin(angle) * 6.0), 4.0, Color(1, 0.9, 0.3))


func _next_attack():
    if dead:
        return
    var player := _player()
    if not shielded or player == null:
        attack_timer.start(0.5)
        return
    if phase >= 2 and soldiers.is_empty():
        await _summon_soldiers()
    else:
        var moves := ["ring", "spikes", "dash"]
        if phase == 3:
            moves.append("spiral")
        match moves.pick_random():
            "ring":
                await _ring()
            "spikes":
                await _spikes()
            "dash":
                await _dash()
            "spiral":
                await _spiral()
    if not dead:
        attack_timer.start(maxf(1.5 - phase * 0.3, 0.6))


func _wind_up(seconds: float):
    sprite.modulate = Color(1.6, 0.9, 1.7)
    await _wait(seconds)
    sprite.modulate = Color.WHITE


func _fire(direction: Vector2, bolt_speed: float):
    var bolt := BOLT.instantiate()
    bolt.global_position = global_position + Vector2(0, -40)
    bolt.direction = direction
    bolt.speed = bolt_speed
    get_parent().add_child(bolt)


func _ring():
    attacking = true
    await _wind_up(0.5)
    if shielded and not dead:
        Sfx.play("shoot")
        var count := 8 + phase * 3
        var twist := randf() * TAU
        for i in count:
            _fire(Vector2.RIGHT.rotated(twist + TAU * i / count), 125.0 + phase * 15.0)
    attacking = false


func _spikes():
    attacking = true
    await _wind_up(0.3)
    for i in 2 + phase:
        var player := _player()
        if not shielded or dead or player == null:
            break
        var spike := SPIKE.new()
        var scatter := Vector2.ZERO if i == 0 else Vector2(randf_range(-110, 110), randf_range(-70, 70))
        spike.position = player.global_position + scatter
        spike.delay = 0.95 - phase * 0.1
        get_parent().add_child(spike)
        await _wait(0.25)
    attacking = false


func _dash():
    attacking = true
    var player := _player()
    if player == null:
        attacking = false
        return
    var direction := global_position.direction_to(player.global_position)
    var warning := Line2D.new()
    warning.width = 14.0
    warning.default_color = Color(1, 0.2, 0.3, 0.35)
    warning.points = PackedVector2Array([Vector2(0, -10), direction * 450.0 + Vector2(0, -10)])
    add_child(warning)
    Sfx.play("charge")
    await _wait(0.75 - phase * 0.1)
    warning.queue_free()
    if shielded and not dead:
        Sfx.play("dash")
        dash_velocity = direction * (360.0 + phase * 40.0)
        await _wait(0.45)
        dash_velocity = Vector2.ZERO
    attacking = false


func _spiral():
    attacking = true
    await _wind_up(0.4)
    for i in 28:
        if not shielded or dead:
            break
        if i % 4 == 0:
            Sfx.play("shoot", 0.1, -6.0)
        _fire(Vector2.RIGHT.rotated(i * 0.45), 160.0)
        _fire(Vector2.LEFT.rotated(i * 0.45), 160.0)
        await _wait(0.09)
    attacking = false


func _summon_soldiers():
    attacking = true
    await _wind_up(0.6)
    if shielded and not dead:
        Sfx.play("bell")
        GameState.say("The witch summons her toy soldiers!")
        var posts := [[Vector2(160, 188), Vector2(0, 192)], [Vector2(800, 444), Vector2(0, -256)]]
        for post in posts:
            var soldier := SOLDIER.instantiate()
            soldier.position = post[0]
            soldier.patrol = post[1]
            soldier.speed = 70.0 + phase * 10.0
            get_parent().add_child(soldier)
            soldiers.append(soldier)
    attacking = false


func break_shield():
    if not shielded or dead:
        return
    shielded = false
    attacking = false
    dash_velocity = Vector2.ZERO
    hits_this_opening = 0
    opening += 1
    var this_opening := opening
    shield_changed.emit(false)
    Sfx.play("correct")
    await _wait(dizzy_time)
    if opening == this_opening:
        _raise_shield()


func _raise_shield():
    if dead or shielded:
        return
    opening += 1
    shielded = true
    shield_changed.emit(true)
    Sfx.play("shield")


func take_damage(amount: int):
    if dead:
        return
    if shielded:
        Sfx.play("locked", 0.05, -4.0)
        blocked.emit()
        return
    hp -= amount
    hits_this_opening += 1
    hp_changed.emit(hp, max_hp)
    Sfx.play("witch_hit", 0.1)
    sprite.modulate = Color(1, 0.4, 0.4)
    create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.15)
    if hp <= 0:
        _die()
        return
    var new_phase := 1 if hp > max_hp * 2 / 3.0 else (2 if hp > max_hp / 3.0 else 3)
    if new_phase != phase:
        phase = new_phase
        for soldier in soldiers:
            if is_instance_valid(soldier):
                soldier.queue_free()
        soldiers.clear()
        GameState.say("The witch shrieks with rage! (phase %d of 3)" % phase)
        _raise_shield()
    elif hits_this_opening >= hits_per_opening:
        _raise_shield()


func _die():
    dead = true
    for soldier in soldiers:
        if is_instance_valid(soldier):
            soldier.queue_free()
    Sfx.play("witch_die")
    died.emit()
    var vanish := create_tween().set_parallel()
    vanish.tween_property(self, "modulate:a", 0.0, 1.2)
    vanish.tween_property(self, "scale", Vector2(1.4, 0.2), 1.2)
    await vanish.finished
    queue_free()
