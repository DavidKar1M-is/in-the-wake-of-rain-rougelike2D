extends Node2D

var drops := PackedVector2Array()

func _ready() -> void:
	for i in 300:
		drops.append(Vector2(randf_range(0, 1300), randf_range(-30, 720)))

func _process(delta: float) -> void:
	for i in drops.size():
		var p := drops[i] + Vector2(-210, 790) * delta * (0.7 + (i % 5) * 0.16)
		if p.y > 720:
			p = Vector2(randf_range(0, 1300), -30)
		if p.x < 0:
			p.x += 1300
		drops[i] = p
	queue_redraw()

func _draw() -> void:
	for i in drops.size():
		var length := 0.5 + (i % 5) * 0.22
		draw_line(drops[i], drops[i] + Vector2(-5, 19) * length,
			Color(0.75, 0.96, 1, length * 0.23), 1, true)
