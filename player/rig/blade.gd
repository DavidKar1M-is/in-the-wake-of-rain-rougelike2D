extends Node2D

@export var steel := Color("b6d2d5")
@export var length := 145.0

func _draw() -> void:
	var ink := Color("121820")
	var brass := Color("ce9651")
	draw_line(Vector2(-22,0),Vector2(17,0),ink,9,true)
	draw_line(Vector2(-21,0),Vector2(18,0),Color("73472c"),5,true)
	for x in range(-19,12,5):
		draw_line(Vector2(x,-3),Vector2(x+3,3),brass,1,true)
	draw_circle(Vector2(-23,0),5,brass)
	draw_colored_polygon(PackedVector2Array([Vector2(12,-7), Vector2(length-17,-4),
			Vector2(length,0), Vector2(length-18,5), Vector2(12,7)]),ink)
	draw_colored_polygon(PackedVector2Array([Vector2(14,-5), Vector2(length-17,-3),
			Vector2(length-2,0), Vector2(length-16,4), Vector2(14,5)]),steel)
	draw_colored_polygon(PackedVector2Array([Vector2(14,0),Vector2(length-3,0),
			Vector2(length-17,4),Vector2(14,5)]),Color("425464"))
	draw_line(Vector2(16,-5), Vector2(length-16,-3),Color("fff7d5"),1.8,true)
	var guard := PackedVector2Array([Vector2(9,-18),Vector2(14,0),Vector2(9,18)])
	draw_polyline(guard,ink,8,true)
	draw_polyline(guard,brass,5,true)
	draw_circle(Vector2(14,0),5,Color("58432e"))
	draw_circle(Vector2(14,0),3,Color("ffe197"))
