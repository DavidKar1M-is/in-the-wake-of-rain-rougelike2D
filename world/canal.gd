extends RainStage

func _ready() -> void:
	super()
	(panorama as CanalPanorama).bind_water(water)

func stage_width() -> float:
	return $Terraces.get_used_rect().end.x * 96

func update_checkpoint() -> void:
	var terraces: TileMapLayer = $Terraces
	var cell := terraces.local_to_map(player.position + Vector2.DOWN * 12)
	if terraces.get_cell_source_id(cell) != -1:
		checkpoint = terraces.map_to_local(cell) - Vector2(0,48)

func _target() -> Vector2:
	return Vector2(clampf(player.position.x, 640, width - 640),
		clampf(player.position.y * 0.32 + 176, 244, 360))

func follow_camera(center: Vector2) -> void:
	(panorama as CanalPanorama).follow(center,width)
