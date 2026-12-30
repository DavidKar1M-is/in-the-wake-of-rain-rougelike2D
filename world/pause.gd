extends CanvasLayer

func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color("0410209c")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var title := Label.new()
	title.text = "ПАУЗА"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 41)
	title.add_theme_color_override("font_color", Color("f8deab"))
	title.position = Vector2(0,296)
	title.size.x = 1280
	add_child(title)
	var hint := Label.new()
	hint.text = "P   ·   Продолжить"
	hint.position = Vector2(0,370)
	hint.size.x = 1280
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 20)
	add_child(hint)
	visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not event.is_echo():
		get_tree().paused = not get_tree().paused
		visible = get_tree().paused
		get_viewport().set_input_as_handled()
