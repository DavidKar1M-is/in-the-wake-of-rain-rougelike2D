extends RainStage

@export var street_width := 1900.0
@export_range(0.6,1.0,0.01) var house_scroll := 0.91
@export_range(0.6,1.0,0.01) var citadel_scroll := 0.81
@onready var house: Sprite2D = $Sky/Panorama/House
@onready var citadel: Sprite2D = $Sky/Panorama/Citadel
@onready var half_view := get_viewport_rect().size * 0.5 / camera.zoom

func stage_width() -> float:
	return street_width

func update_checkpoint() -> void:
	for platform: CollisionShape2D in $Terraces.get_children():
		var surface := (platform.shape as RectangleShape2D).size
		var difference := player.position - platform.position
		if absf(difference.y + surface.y/2) < 1 and absf(difference.x) < surface.x/2 - 22:
			checkpoint = player.position
			return

func _target() -> Vector2:
	return Vector2(clampf(player.position.x,half_view.x,width-half_view.x),
			288 + clampf((player.position.y - 400)*0.33,-84,0))

func follow_camera(center: Vector2) -> void:
	var travel := clampf(center.x-half_view.x,0,width-2*half_view.x)
	panorama.scale = camera.zoom
	panorama.position.y = (-89 + (288-center.y)*0.84) * camera.zoom.y
	house.position.x = -travel*house_scroll
	var max_scroll := (664 + citadel.texture.get_width()*citadel.scale.x - 2*half_view.x)/(width-2*half_view.x)
	citadel.position.x = 664 - travel*minf(citadel_scroll,max_scroll)
