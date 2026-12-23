extends CharacterBody2D

const SPEED := 175.0
const ACCELERATION := 1500.0
const FRICTION := 2000.0
const PUSH_DELAY := 0.2
const DASH_SPEED := 520.0
const DASH_TIME := 0.16
const DASH_COOLDOWN := 0.7
const ATTACK_COOLDOWN := 0.3

var facing := Vector2.DOWN
var invulnerable := false
var knockback := Vector2.ZERO
var knockback_time := 0.0
var push_time := 0.0
var dash_time := 0.0
var dash_direction := Vector2.DOWN
var next_dash_at := 0.0
var next_attack_at := 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var reach: Area2D = $InteractArea
@onready var hitbox: Area2D = $Hitbox


func _ready():
    hitbox.monitoring = false
    hitbox.body_entered.connect(_on_hitbox_body_entered)
    GameState.hp_changed.emit.call_deferred(GameState.hp)


func _physics_process(delta):
    if knockback_time > 0.0:
        knockback_time -= delta
        velocity = knockback
        move_and_slide()
        return
    if dash_time > 0.0:
        dash_time -= delta
        velocity = dash_direction * DASH_SPEED
        move_and_slide()
        return

    var input := Vector2.ZERO
    if not GameState.busy:
        input = Input.get_vector("move_left", "move_right", "move_up", "move_down")

    var rate := ACCELERATION if input != Vector2.ZERO else FRICTION
    velocity = velocity.move_toward(input * SPEED, rate * delta)
    move_and_slide()
    _push_crates(input, delta)

    if input != Vector2.ZERO:
        facing = input
    _animate(input != Vector2.ZERO)

    if GameState.busy:
        return
    if Input.is_action_just_pressed("interact"):
        _interact()
    if Input.is_action_just_pressed("attack"):
        _attack()
    if Input.is_action_just_pressed("dash"):
        _dash(input)


func _seconds() -> float:
    return Time.get_ticks_msec() / 1000.0


func _dash(input: Vector2):
    if _seconds() < next_dash_at:
        return
    next_dash_at = _seconds() + DASH_COOLDOWN
    dash_direction = input.normalized() if input != Vector2.ZERO else facing.normalized()
    dash_time = DASH_TIME
    Sfx.play("dash", 0.1)
    sprite.modulate.a = 0.45
    create_tween().tween_property(sprite, "modulate:a", 1.0, 0.25)


func _animate(moving: bool):
    var animation := "walk" if moving else "idle"
    if absf(facing.y) > absf(facing.x):
        animation += "_down" if facing.y > 0.0 else "_up"
    else:
        animation += "_side"
        sprite.flip_h = facing.x < 0.0
    if sprite.animation != animation and sprite.sprite_frames.has_animation(animation):
        sprite.play(animation)


func _interact():
    for area in reach.get_overlapping_areas():
        if area.name == "InteractZone" and area.get_parent().has_method("interact"):
            area.get_parent().interact()
            return


func _attack():
    if _seconds() < next_attack_at:
        return
    next_attack_at = _seconds() + ATTACK_COOLDOWN
    Sfx.play("swing", 0.1)
    hitbox.position = facing.normalized() * 30.0 + Vector2(0, -16)
    hitbox.monitoring = true
    await get_tree().create_timer(0.15).timeout
    hitbox.monitoring = false


func _on_hitbox_body_entered(body):
    if body != self and body.has_method("take_damage"):
        body.take_damage(1)


func _push_crates(input: Vector2, delta: float):
    var leaning := false
    for i in get_slide_collision_count():
        var collision := get_slide_collision(i)
        var crate = collision.get_collider()
        if crate == null or not crate.is_in_group("box"):
            continue
        var push := -collision.get_normal().round()
        if absf(push.x) + absf(push.y) != 1.0 or input.dot(push) < 0.7:
            continue
        leaning = true
        push_time += delta
        if push_time >= PUSH_DELAY:
            push_time = 0.0
            crate.try_push(push)
    if not leaning:
        push_time = 0.0


func take_damage(amount: int, from := Vector2.INF):
    if invulnerable or dash_time > 0.0:
        return
    GameState.damage(amount)
    if from != Vector2.INF:
        knockback = from.direction_to(global_position) * 320.0
        knockback_time = 0.18
    invulnerable = true
    var blink := create_tween().set_loops(5)
    blink.tween_property(sprite, "modulate:a", 0.3, 0.1)
    blink.tween_property(sprite, "modulate:a", 1.0, 0.1)
    await get_tree().create_timer(1.0).timeout
    invulnerable = false
    sprite.modulate.a = 1.0
