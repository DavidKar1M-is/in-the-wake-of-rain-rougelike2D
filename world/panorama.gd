class_name CanalPanorama
extends Node2D

const WIDTH := 10860.0
const VALLEY: Array[Texture2D] = [
	preload("res://art/canal_layers/valley_0.png"),
	preload("res://art/canal_layers/valley_1.png"),
	preload("res://art/canal_layers/valley_2.png")
]
const SHORE: Array[Texture2D] = [
	preload("res://art/canal_layers/falls.png"),
	preload("res://art/canal_layers/islet.png"),
	preload("res://art/canal_layers/glasshouse.png"),
	preload("res://art/canal_layers/old_town.png")
]
const ORIGINS := [0.0, 1660.0, 3230.0, 5630.0]
@export_range(0, 24, 1) var falls_travel := 12.0
@export_range(0, 24, 1) var islet_travel := 15.0
@export_range(0, 24, 1) var glasshouse_travel := 18.0
@export_range(0, 24, 1) var town_travel := 16.0
var planes: Array[Sprite2D] = []

func _ready() -> void:
	for i in VALLEY.size():
		_place(VALLEY[i], 3620 * i)
	for i in SHORE.size():
		planes.append(_place(SHORE[i], ORIGINS[i]))

func _place(image: Texture2D, x: float) -> Sprite2D:
	var piece := Sprite2D.new()
	piece.name = image.resource_path.get_file().get_basename()
	piece.texture = image
	piece.centered = false
	piece.position.x = x
	add_child(piece)
	return piece

func follow(camera_center: Vector2, level_width: float) -> void:
	var progress := clampf((camera_center.x - 640.0) / (level_width - 1280.0), 0, 1)
	var travel := WIDTH * scale.x - 1280
	position = Vector2(-roundf(travel * progress), roundf(360 - camera_center.y) - 155)
	var center := (640 - position.x) / scale.x
	# A bounded offset from each landmark, never an accumulated camera delta.
	planes[0].position.x = falls_travel * smoothstep(512, 1820, center)
	planes[1].position.x = ORIGINS[1] + islet_travel * clampf((center - 2320) / 960, -1, 1)
	planes[2].position.x = ORIGINS[2] + glasshouse_travel * clampf((center - 4270) / 1340, -1, 1)
	planes[3].position.x = ORIGINS[3] - town_travel * (1.0 - smoothstep(5650, WIDTH - 512, center))
