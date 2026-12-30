extends Area2D

signal impact(point: Vector2, direction: int)
@export var portrait: Texture2D
var hp := 1
var hits := 0
var sway: Tween

func take_hit(direction: int, _finisher: bool = false) -> void:
	hits += 1
	if sway:
		sway.kill()
	sway = create_tween()
	sway.tween_property(self,"rotation",0.17*direction,0.08)
	sway.tween_property(self,"rotation",0.0,0.42).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	impact.emit(global_position + Vector2(0,-73), direction)

func _draw() -> void:
	if portrait:
		draw_texture_rect(portrait, Rect2(-34,-93,68,95),false)
		return
	var ink := Color("211923")
	var brass := Color("eab666")
	var wood := Color("915036")
	var center := Vector2(0,-74)
	for segment: PackedVector2Array in [
		PackedVector2Array([Vector2(-26,-4),Vector2(0,-33),Vector2(26,-4)]),
		PackedVector2Array([Vector2(0,-5),Vector2(0,-111)]),
		PackedVector2Array([Vector2(-42,-71),Vector2(42,-71)])]:
		draw_polyline(segment,ink,16,true)
		draw_polyline(segment,wood,11,true)
		draw_polyline(segment,Color("bd8050"),3,true)
	for x in [-36,36]:
		for i in range(-1,2):
			draw_line(Vector2(x+3*i,-78),Vector2(x+3*i,-64),brass,2,true)
	for y in range(-44,-28,4):
		draw_line(Vector2(-8,y),Vector2(8,y-3),brass,3,true)
	draw_circle(center,34,ink,true,-1,true)
	draw_circle(center,31,brass,true,-1,true)
	draw_circle(center,28,Color("153947"),true,-1,true)
	draw_arc(center,20,0,TAU,64,brass,2,true)
	for i in 8:
		draw_circle(center+Vector2.from_angle(i*PI/4)*24,1.6,brass,true,-1,true)
	draw_circle(center,13,Color("fff0c6"),true,-1,true)
	draw_circle(center,10,Color("b83426"),true,-1,true)
	draw_circle(center,4,brass,true,-1,true)
