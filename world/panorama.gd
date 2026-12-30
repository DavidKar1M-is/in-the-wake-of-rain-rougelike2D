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

@export_range(18,70,1) var moon_radius := 43.0
@export_range(60,300,1) var halo_radius := 155.0
@export_range(0,2,0.05) var background_blur := 0.94
var sky := ColorRect.new()
var moon_center := Vector2(924,113)
var moon_visible := 0.0
var palette := ShaderMaterial.new()

func _ready() -> void:
	palette.shader = preload("res://world/night.gdshader")
	palette.set_shader_parameter("softness",background_blur)
	for i in VALLEY.size():
		var valley := _place(VALLEY[i], 3620 * i)
		if i == 1:
			valley.material = palette.duplicate()
			valley.material.set_shader_parameter("painted_moon",true)
	# A single viewport-sized sky behind every near plane, independent of level width.
	sky.name = "NightSky"
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.size = Vector2(1280,720)
	sky.scale = Vector2.ONE / scale
	sky.material = ShaderMaterial.new()
	sky.material.shader = preload("res://world/moon.gdshader")
	sky.material.set_shader_parameter("radius",moon_radius)
	sky.material.set_shader_parameter("halo_size",halo_radius)
	add_child(sky)
	for i in SHORE.size():
		planes.append(_place(SHORE[i], ORIGINS[i]))

func _place(image: Texture2D, x: float) -> Sprite2D:
	var piece := Sprite2D.new()
	piece.name = image.resource_path.get_file().get_basename()
	piece.texture = image
	piece.centered = false
	piece.material = palette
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
	sky.position = -position / scale
	moon_center = Vector2(924 - progress*92,113 + (360-camera_center.y)*0.09)
	sky.material.set_shader_parameter("center",moon_center)
	moon_visible = _visible_fraction()

func _visible_fraction() -> float:
	# Use the same transformed alpha silhouettes that actually obscure the disc.
	var clear := 0
	var samples := 0
	for x in range(-4,5):
		for y in range(-4,5):
			if x*x+y*y > 16:
				continue
			var probe := moon_center + Vector2(x,y)*moon_radius/4.0
			var point := (probe-position)/scale
			samples += 1
			var covered := false
			for plane in planes:
				var local := point - plane.position
				if plane.get_rect().has_point(local) and plane.is_pixel_opaque(local):
					covered = true
					break
			if not covered:
				clear += 1
	return float(clear)/samples
