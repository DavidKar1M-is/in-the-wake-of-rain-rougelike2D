extends SceneTree

func _initialize() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	await create_timer(0.5).timeout
	await capture("canal")
	var hero = current_scene.get_node("Player")
	var camera = current_scene.get_node("Camera2D")
	for point in [Vector2(4110,384),Vector2(7850,384),Vector2(11112,288),Vector2(14940,480)]:
		hero.respawn(point)
		await physics_frame
		await physics_frame
		camera.reset_smoothing()
		await create_timer(0.12).timeout
		await capture("canal-%d"%point.x)
	hero.respawn(Vector2(670,620))
	hero.hp=1
	await physics_frame
	await physics_frame
	camera.reset_smoothing()
	await create_timer(0.4).timeout
	await capture("drown")
	quit()

func capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://%s.png"%label)
