extends CanvasLayer

var resume_button: Button


func _ready():
    process_mode = Node.PROCESS_MODE_ALWAYS
    layer = 20
    var shade := ColorRect.new()
    shade.color = Color(0, 0, 0, 0.6)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(shade)

    var panel := Panel.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.offset_left = -150
    panel.offset_right = 150
    panel.offset_top = -215
    panel.offset_bottom = 215
    add_child(panel)

    var column := VBoxContainer.new()
    column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)
    column.add_theme_constant_override("separation", 10)
    panel.add_child(column)

    var title := Label.new()
    title.text = "PAUSED"
    title.add_theme_font_size_override("font_size", 34)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    column.add_child(title)

    resume_button = _add_button(column, "Resume", resume)
    _add_button(column, "Restart room", _restart_room)
    _add_button(column, "Main menu", _main_menu)
    if not OS.has_feature("web"):
        _add_button(column, "Quit game", Sfx.quit_game)
    _add_slider(column, "Music", Sfx.music_volume, Sfx.set_music_volume)
    _add_slider(column, "Sound effects", Sfx.effects_volume, _on_effects_changed)
    hide()


func _add_slider(parent: Node, text: String, value: float, on_change: Callable):
    var label := Label.new()
    label.text = text
    parent.add_child(label)
    var slider := HSlider.new()
    slider.min_value = 0.0
    slider.max_value = 1.0
    slider.step = 0.05
    slider.value = value
    slider.custom_minimum_size = Vector2(0, 24)
    slider.value_changed.connect(on_change)
    parent.add_child(slider)


func _on_effects_changed(value: float):
    Sfx.set_effects_volume(value)
    Sfx.play("click")


func _add_button(parent: Node, text: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(0, 40)
    button.pressed.connect(func():
        Sfx.play("click")
        action.call())
    parent.add_child(button)
    return button


func _unhandled_input(event):
    if not event.is_action_pressed("ui_cancel"):
        return
    if visible:
        resume()
    elif _in_a_room() and not GameState.busy:
        _pause()
    else:
        return
    get_viewport().set_input_as_handled()


func _in_a_room() -> bool:
    var scene := get_tree().current_scene
    return scene != null and scene.has_node("World")


func _pause():
    show()
    get_tree().paused = true
    Sfx.play("click")
    resume_button.grab_focus()


func resume():
    hide()
    get_tree().paused = false


func _restart_room():
    resume()
    GameState.shards = GameState.level_start_shards
    GameState.busy = false
    get_tree().reload_current_scene()


func _main_menu():
    resume()
    GameState.running = false
    GameState.go_to("res://scenes/ui/main_menu.tscn")
