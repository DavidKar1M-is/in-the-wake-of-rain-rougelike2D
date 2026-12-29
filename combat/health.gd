extends Control

@onready var player := get_tree().get_first_node_in_group("hero")
var shown := -1
var pulse := 0.0

func _process(delta: float) -> void:
	if shown != player.hp:
		pulse = 0.22 if shown >= 0 else 0.0
		shown = player.hp
		queue_redraw()
	if pulse > 0:
		pulse = maxf(pulse - delta, 0)
		queue_redraw()

func _draw() -> void:
	var gold := Color("edbd75")
	var ink := Color("101d2b")
	var w: float = player.max_hp * 32 + 22
	draw_line(Vector2(0,0),Vector2(w,0),ink,26,true)
	for y in [-12,12]:
		draw_line(Vector2(0,y),Vector2(w,y),gold,1.6,true)
	for i in player.max_hp:
		var x: int = 10 + 32 * i
		draw_rect(Rect2(x,-7,29,14),Color("512b36"))
		if i < player.hp:
			draw_rect(Rect2(x,-7,29,14),Color("c73740").lerp(Color.WHITE,pulse*3))
			draw_rect(Rect2(x,-7,29,5),Color("ff7161"))
			draw_line(Vector2(x+1,-6),Vector2(x+28,-6),Color("ffb995"),1)
	draw_circle(Vector2.ZERO,23,ink)
	draw_arc(Vector2.ZERO,20,0,TAU,48,gold,2,true)
	draw_circle(Vector2(6,-3),13,gold)
	draw_circle(Vector2(10,-7),11,ink)
	draw_colored_polygon(PackedVector2Array([Vector2(-12,-12),Vector2(-9,-5),Vector2(-4,-3),Vector2(-9,-1),Vector2(-12,6),Vector2(-14,-1),Vector2(-19,-3),Vector2(-14,-5)]),Color("9debd9"))
	draw_colored_polygon(PackedVector2Array([Vector2(w-6,0),Vector2(w,-12),Vector2(w+8,0),Vector2(w,12)]),gold)
