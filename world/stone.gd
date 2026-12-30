extends Node2D

@export_range(1.0, 6.0, 0.5) var ridge_height := 4.0
@export_range(0.0, 1.0, 0.05) var grain := 0.7
@onready var tiles: TileMapLayer = get_parent()
var ridges: Array[PackedVector2Array] = []

func _ready() -> void:
	var spans: Array[Vector3i] = []
	for x in tiles.get_used_rect().end.x:
		for row in 8:
			if tiles.get_cell_source_id(Vector2i(x, row)) < 0:
				continue
			if not spans.is_empty() and spans[-1].y == row and spans[-1].z == x:
				spans[-1].z += 1
			else:
				spans.append(Vector3i(x, row, x + 1))
			break
	var body := StaticBody2D.new()
	add_child(body)
	for span in spans:
		var left := span.x * 96
		var right := span.z * 96
		var top := span.y * 96
		var edge := PackedVector2Array()
		for x in range(left, right + 1, 12):
			var fade := smoothstep(0, 48, mini(x - left, right - x))
			var rise := 0.56 + 0.28 * sin(0.036 * x) + 0.16 * sin(0.071 * x)
			edge.append(Vector2(x, top - fade * ridge_height * rise))
		ridges.append(edge)
		var cap := CollisionPolygon2D.new()
		cap.polygon = edge + PackedVector2Array([Vector2(right, top + 6), Vector2(left, top + 6)])
		body.add_child(cap)

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 724
	for edge in ridges:
		var base := edge[0].y
		var shape := edge.duplicate()
		shape.append(Vector2(edge[-1].x, base + 9))
		shape.append(Vector2(edge[0].x, base + 9))
		draw_colored_polygon(shape, Color("847361"))
		draw_polyline(edge, Color("112a32"), 2.0, true)
		for j in range(1, edge.size()):
			var a := edge[j - 1]
			var b := edge[j]
			var width := rng.randf_range(1.8, 3.5)
			draw_line(a + Vector2.DOWN * 1.5, b + Vector2.DOWN * 1.5, Color("d8b67a"), width, true)
			for k in 18:
				var p := a.lerp(b, rng.randf())
				p.y += rng.randf_range(0.6, 8.0)
				var fleck := Color("ffdfa2") if rng.randf() > 0.53 else Color("343a3a")
				fleck.a = rng.randf_range(0.0, grain)
				draw_line(p, p + Vector2(rng.randf_range(0.6, 3.4), 0.3), fleck, 1.0, true)
			if j % 4 == 0:
				draw_line(b, b + Vector2(rng.randf_range(-3, 3), 8), Color("313134"), 1.3, true)
		for side: int in [-1,1]:
			var rim := edge[0] if side < 0 else edge[-1]
			var adjacent := Vector2i(floori((rim.x+side)/96),roundi(rim.y/96))
			if rim.y+85 < 619 and tiles.get_cell_source_id(adjacent)<0:
				_draw_grip(rim,side)

# These overhanging stone lips meet Neil's fingers without blocking his ascent.
func _draw_grip(rim: Vector2, side: int) -> void:
	var dir := Vector2(side,0)
	var tip := rim + dir*14
	var inner := rim - dir*18
	var corners := PackedVector2Array([inner,tip,tip+Vector2.DOWN*6,rim+Vector2.DOWN*16,inner+Vector2.DOWN*12])
	draw_colored_polygon(corners,Color("725d4c"))
	draw_polyline(corners,Color("0e1b2b"),2,true)
	draw_line(inner+Vector2.DOWN*2,tip+Vector2.DOWN*2,Color("ffda91"),3,true)
	draw_line(inner+Vector2.DOWN*6,tip+Vector2.DOWN*6,Color("b49664"),1,true)
