extends SceneTree

func _initialize() -> void:
	change_scene_to_file("res://world/approach.tscn")
	await scene_changed
	var hero: NeilPlayer = current_scene.get_node("Neil")
	var camera: Camera2D = current_scene.get_node("Camera2D")
	for point: Vector2 in [Vector2(611,400),Vector2(872,400),Vector2(1160,344),Vector2(1430,400)]:
		hero.respawn(point)
		for i in 5:
			await physics_frame
		camera.reset_smoothing()
		for i in 5:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/stage%d.png"%point.x)
	current_scene.queue_free()
	await process_frame
	var board := Node2D.new()
	root.add_child(board)
	for row in 4:
		for col in 8:
			var rig: NeilRig = preload("res://player/rig/neil_rig.tscn").instantiate()
			board.add_child(rig)
			rig.scale = Vector2.ONE*0.80
			rig.position = Vector2(79+col*158,173+row*177)
			if row == 0:
				rig.pose(&"idle" if col==0 else &"run",col)
			elif row == 1:
				rig.pose(&"attack",col)
			else:
				rig.pose(&"roll_shoulder",mini(19,roundi(((row-2)*8+col)*19.0/15)))
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/poses.png")
	quit()
