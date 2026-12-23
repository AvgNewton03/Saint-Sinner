extends CanvasLayer

var text := ""


func _ready():
    layer = 8
    GameState.busy = true
    Sfx.play("wrong")

    var panel := Panel.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.offset_left = -250
    panel.offset_right = 250
    panel.offset_top = -110
    panel.offset_bottom = 110
    add_child(panel)

    var column := VBoxContainer.new()
    column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
    column.add_theme_constant_override("separation", 12)
    panel.add_child(column)

    var title := Label.new()
    title.text = "OOPS!"
    title.add_theme_font_size_override("font_size", 38)
    title.add_theme_color_override("font_color", Color(1, 0.75, 0.3))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    column.add_child(title)

    var body := Label.new()
    body.text = text
    body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_child(body)

    var ok_button := Button.new()
    ok_button.text = "   Got it   "
    ok_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    ok_button.pressed.connect(_close)
    column.add_child(ok_button)
    ok_button.grab_focus.call_deferred()


func _close():
    Sfx.play("click")
    GameState.busy = false
    queue_free()
