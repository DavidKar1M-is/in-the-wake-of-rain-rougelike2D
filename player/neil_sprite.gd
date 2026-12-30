extends AnimatedSprite2D

func _ready() -> void:
	frame_changed.connect(_align)
	animation_changed.connect(_align)
	_align()

func _align() -> void:
	var item := sprite_frames.get_frame_texture(animation, frame) as AtlasTexture
	if not item:
		return
	var pivot := 370.0
	var ratio := 0.36
	if item.atlas.resource_path.ends_with("swing.png"):
		pivot = 445
		ratio = 0.325
	elif item.atlas.resource_path.ends_with("neil_moves.png"):
		pivot = 355
		ratio = 0.365
	scale = Vector2.ONE * ratio
	position.y = (item.get_height() * 0.5 - pivot) * ratio
	if animation == &"edge_idle" or animation == &"edge_grab":
		position.y -= 3
	if animation == &"idle" or animation == &"edge_idle":
		position.y += sin(frame*TAU/6.0)*1.25
