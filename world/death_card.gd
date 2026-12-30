extends Control

const INK := preload("res://art/death/brush.png")
const LETTERS := preload("res://art/death/ink.fnt")
const REASONS := {
	&"water": ["Слабак не допрыгнул", "Канал забрал его на дно"],
	&"sword": ["Не успел отбить удар", "Клинок стража оказался быстрее"],
	&"backstab": ["Зря повернулся спиной", "Страж достал мечом со спины"],
	&"arrow": ["Стрела нашла цель", "Лучник оказался метче"],
	&"curse": ["Проклятие настигло", "Даже дождь его не смыл"]
}
@export_range(0.2, 1.0, 0.05) var brush_opacity := 0.78
@onready var player: NeilPlayer = get_tree().get_first_node_in_group("hero")
var reason: StringName
var seconds := 0.0

func _ready() -> void:
	hide()
	player.died.connect(_show_death)

func _show_death() -> void:
	if player.hp != 0:
		return
	reason = player.death_cause
	show()
	queue_redraw()

func _process(_delta: float) -> void:
	if visible:
		seconds = player.death_time
		queue_redraw()

func _draw() -> void:
	if not visible:
		return
	var index := clampi(1 + int(maxf(0, seconds - 0.2) / 0.04), 0, 60) if seconds >= 0.2 else 0
	var fade := 1.0 - smoothstep(2.95, 3.30, seconds)
	var source := Rect2(index % 5 * 704, floori(index / 5.0) * 150, 704, 150)
	var center := size * 0.5
	draw_texture_rect_region(INK, Rect2(center - Vector2(544, 104), Vector2(1088, 208)),
			source, Color(1, 1, 1, brush_opacity * fade))
	var text_alpha := smoothstep(0.38, 0.78, seconds) * fade
	var lines: Array = REASONS.get(reason, REASONS[&"sword"])
	for i in 2:
		var label: String = lines[i]
		var pixels := 45 if i == 0 else 28
		while LETTERS.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x > 770:
			pixels -= 1
		var pos := center + Vector2(-400, 0 if i == 0 else 38)
		var red := Color("fa4248") if i == 0 else Color("ff7970")
		red.a = text_alpha
		draw_string_outline(LETTERS, pos, label, HORIZONTAL_ALIGNMENT_CENTER, 800, pixels, 4, Color(0, 0, 0, 0.92 * text_alpha))
		draw_string(LETTERS, pos, label, HORIZONTAL_ALIGNMENT_CENTER, 800, pixels, red)
