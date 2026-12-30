extends Control

@onready var neil: NeilPlayer = get_tree().get_first_node_in_group("hero")
@export var end_x := 1280.0

func _process(_delta: float) -> void:
	modulate.a = clampf((end_x-neil.position.x)/240,0,1)

func _draw() -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("06121fdb")
	panel.border_color = Color("d9ad6aa0")
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(9)
	draw_style_box(panel,Rect2(282,21,952,90))
	var key := StyleBoxFlat.new()
	key.bg_color = Color("eed09b")
	key.set_corner_radius_all(4)
	var labels := [["A / D","Ходьба"],["Shift","Бег"],["Пробел","Прыжок"],["Ctrl","Присесть"],["W / S","Лестница"],
		["C","Перекат"],["V","Рывок"],["ЛКМ","Удар / комбо"],["ПКМ","Парирование"],["V + ЛКМ","Удар в рывке"]]
	var font := ThemeDB.fallback_font
	for i in labels.size():
		var entry: Array = labels[i]
		var at := Vector2([301,470,622,810,1008][i%5],33 if i<5 else 72)
		var width := font.get_string_size(entry[0],HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+18
		draw_style_box(key,Rect2(at,Vector2(width,27)))
		draw_string(font,at+Vector2(0,19),entry[0],HORIZONTAL_ALIGNMENT_CENTER,width,16,Color("08192b"))
		draw_string(font,at+Vector2(width+9,20),entry[1],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("fff4db"))
