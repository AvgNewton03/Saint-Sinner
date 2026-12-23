extends StaticBody2D

signal moved

var home: Vector2
var moving := false


func _ready():
	home = position


func try_push(direction: Vector2) -> bool:
	if moving:
		return false
	var target := global_position + direction * 64.0
	var query := PhysicsPointQueryParameters2D.new()
	query.position = target
	query.collision_mask = 3
	for hit in get_world_2d().direct_space_state.intersect_point(query, 4):
		if hit.collider != self:
			return false
	moving = true
	Sfx.play("crate", 0.12)
	var slide := create_tween()
	slide.tween_property(self, "global_position", target, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	slide.finished.connect(_on_arrived)
	return true


func _on_arrived():
	moving = false
	moved.emit()


func go_home():
	position = home
