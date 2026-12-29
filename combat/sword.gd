extends Node2D

const SHEET := "res://assets/pixramen-valley-asset-pack-v2/dark-knight/spritesheets/1x/dark-knight-normal-combo-a.png"
const PIVOTS := [Vector2(223,420),Vector2(650,418),Vector2(1090,416),Vector2(1460,413),
	Vector2(167,839),Vector2(628,842),Vector2(1085,850),Vector2(1534,849)]

var sheet: Sprite2D
var courier := Sprite2D.new()
var index := 0

func _ready() -> void:
	if ResourceLoader.exists(SHEET):
		sheet = Sprite2D.new()
		sheet.texture = load(SHEET)
		sheet.hframes = 8
		sheet.scale = Vector2(5.5,5.5)
		sheet.position = Vector2(6,-92)
		if not get_parent().use_original_knight:
			sheet.material = ShaderMaterial.new()
			sheet.material.shader = preload("res://combat/blade.gdshader")
		add_child(sheet)
	courier.texture = preload("res://art/swing.png")
	courier.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	courier.region_enabled = true
	courier.centered = false
	courier.scale = Vector2(0.325,0.325)
	add_child(courier)

func pose(frame: int, direction: int) -> void:
	visible = true
	scale.x = direction
	index = frame
	var knight: bool = get_parent().use_original_knight and sheet != null
	if sheet:
		sheet.frame = frame
		sheet.visible = knight or frame in [3,4]
		if knight:
			sheet.material = null
	courier.visible = not knight
	var corner := Vector2((frame % 4) * 444, 445 if frame >= 4 else 0)
	courier.region_rect = Rect2(corner,Vector2(442,442))
	courier.position = (corner - PIVOTS[frame]) * courier.scale
	queue_redraw()

func _draw() -> void:
	if index in [3,4] and courier.visible:
		for i in 24:
			var a := deg_to_rad((3 if index == 3 else 32) - i * 3.7)
			draw_arc(Vector2(26,-59), 74-i*0.45,a-0.085,a+0.01,4,
				Color(0.55,1,0.95,0.85-i*0.034),3+i*0.32,true)
