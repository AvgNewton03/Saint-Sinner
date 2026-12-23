extends CanvasLayer

signal submitted(code: String)

@onready var entry: LineEdit = $Panel/LineEdit


func _ready():
    GameState.busy = true
    entry.text_submitted.connect(_close)
    await get_tree().process_frame
    entry.grab_focus()


func _unhandled_input(event):
    if event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        _close("")


func _close(code: String):
    GameState.busy = false
    submitted.emit(code.strip_edges())
    queue_free()
