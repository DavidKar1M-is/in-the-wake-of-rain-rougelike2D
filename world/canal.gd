extends Node2D

@onready var player := $Player
@onready var camera: Camera2D = $Camera2D
@onready var panorama: Sprite2D = $Sky/Panorama
@onready var start: Vector2 = player.position
@onready var checkpoint := start
@onready var width: float = $Terraces.get_used_rect().end.x * 96

func _physics_process(_delta: float) -> void:
	player.position.x = clampf(player.position.x, 20, width - 20)
	var restart := Input.is_action_just_pressed("restart")
	if restart:
		checkpoint = start
	if restart or player.position.y > 728:
		player.respawn(checkpoint)
		camera.position = _target()
		camera.reset_smoothing()
	elif player.is_on_floor():
		# Return to the center of a solid tile, away from its edges.
		var cell: Vector2i = $Terraces.local_to_map(player.position + Vector2.DOWN * 4)
		if $Terraces.get_cell_source_id(cell) != -1:
			checkpoint = $Terraces.map_to_local(cell) - Vector2(0, 48)
	camera.position = _target()

func _target() -> Vector2:
	return Vector2(clampf(player.position.x, 640, width - 640),
		clampf(player.position.y * 0.32 + 176, 244, 360))

func _process(_delta: float) -> void:
	var progress := (camera.get_screen_center_position().x - 640) / (width - 1280)
	panorama.position.x = -(panorama.texture.get_width() - 1280) * clampf(progress, 0, 1)
