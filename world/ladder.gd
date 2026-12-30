@tool
class_name CanalLadder
extends Node2D

@export var height := 192

func in_reach(point: Vector2, up: bool) -> bool:
	var offset := point - global_position
	if up:
		return absf(offset.x) < 30 and offset.y > 12 and offset.y <= height+2
	return offset.x > 30 and offset.x < 85 and absf(offset.y)<4

func _draw() -> void:
	for y in range(8,height,20):
		draw_line(Vector2(-17,y),Vector2(17,y),Color("1d1521"),9)
		draw_line(Vector2(-17,y-1),Vector2(17,y-1),Color("c39156"),5)
	for x in [-17,17]:
		draw_line(Vector2(x,-8),Vector2(x,height),Color("1b1621"),10)
		draw_line(Vector2(x,-7),Vector2(x,height),Color("71412e"),6)
		draw_line(Vector2(x-2,-7),Vector2(x-2,height),Color("e9a855"),2)
		draw_circle(Vector2(x,-8),5,Color("ffc77e"))

func leads_up(from: Vector2, goal: Vector2) -> bool:
	var dx := global_position.x - from.x
	return dx >= -17 and dx < 360 and absf(from.y-global_position.y-height)<9 \
		and goal.x >= global_position.x - 5 and goal.y < global_position.y + height - 35
