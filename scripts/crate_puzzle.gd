extends Node2D

signal solved

const WARNING := preload("res://scripts/warning_popup.gd")
const DIRECTIONS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

@export var solved_text := "Every plate is down. Something clicks deep in the walls."

var is_solved := false
var warned := false

@onready var walls: TileMapLayer = get_parent().get_node("Walls")


func _ready():
	for child in get_children():
		if child.has_signal("changed"):
			child.changed.connect(_check_plates)
		elif child.has_signal("moved"):
			child.moved.connect(_on_crate_moved)


func _crates() -> Array:
	return get_children().filter(func(child): return child.has_method("try_push"))


func _plates() -> Array:
	return get_children().filter(func(child): return child.has_signal("changed"))


func _check_plates():
	if is_solved or not _plates().all(func(plate): return plate.pressed):
		return
	is_solved = true
	Sfx.play("correct")
	GameState.say(solved_text)
	solved.emit()


func reset():
	warned = false
	for crate in _crates():
		crate.go_home()


func _cell_of(node: Node2D) -> Vector2i:
	return walls.local_to_map(walls.to_local(node.global_position))


func _is_wall(cell: Vector2i) -> bool:
	return walls.get_cell_source_id(cell) != -1


func _reset_lever() -> Node2D:
	for lever in get_tree().get_nodes_in_group("reset_lever"):
		if lever.puzzle == self:
			return lever
	return null


func _crate_wedged() -> bool:
	var plate_cells := _plates().map(_cell_of)
	for crate in _crates():
		var cell := _cell_of(crate)
		if cell in plate_cells:
			continue
		var stuck_sideways := _is_wall(cell + Vector2i.LEFT) or _is_wall(cell + Vector2i.RIGHT)
		var stuck_upright := _is_wall(cell + Vector2i.UP) or _is_wall(cell + Vector2i.DOWN)
		if stuck_sideways and stuck_upright:
			return true
	return false


func _player_boxed_in() -> bool:
	var lever := _reset_lever()
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if lever == null or player == null:
		return false
	var crate_cells := {}
	for crate in _crates():
		crate_cells[_cell_of(crate)] = true
	var start := _cell_of(player)
	var goal := _cell_of(lever)
	var visited := {start: true}
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_front()
		if cell == goal:
			return false
		for step in DIRECTIONS:
			var next: Vector2i = cell + step
			if visited.has(next) or crate_cells.has(next) or _is_wall(next):
				continue
			if next.x < 0 or next.y < 0 or next.x > 60 or next.y > 60:
				continue
			visited[next] = true
			frontier.append(next)
	for cell in crate_cells:
		for step in DIRECTIONS:
			var behind: Vector2i = cell - step
			var ahead: Vector2i = cell + step
			if visited.has(behind) and not crate_cells.has(ahead) and not _is_wall(ahead):
				return false
	return true


func _on_crate_moved():
	if is_solved or warned:
		return
	var popup := WARNING.new()
	if _player_boxed_in():
		popup.text = "You've boxed yourself in and there's no crate left to push. Press Esc and choose Restart room."
	elif _crate_wedged():
		popup.text = "A crate is wedged against the walls and can never reach a plate now. Walk back to the blue lever and pull it to reset the crates."
	else:
		popup.free()
		return
	warned = true
	get_tree().current_scene.add_child(popup)
