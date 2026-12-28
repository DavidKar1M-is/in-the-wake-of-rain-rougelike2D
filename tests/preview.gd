extends SceneTree

func _initialize() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await create_timer(0.6).timeout
	root.get_texture().get_image().save_png("user://canal.png")
	print(ProjectSettings.globalize_path("user://canal.png"))
	quit()
