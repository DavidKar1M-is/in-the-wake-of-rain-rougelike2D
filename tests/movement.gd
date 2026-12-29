extends SceneTree

var player
var errors := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		errors += 1

func _initialize() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	player = current_scene.get_node("Player")
	for guard in get_nodes_in_group("guards"):
		guard.queue_free()
	await ticks(5)
	check(player.is_on_floor(), "spawn")
	for direction in [1,-1]:
		var action := "right" if direction == 1 else "left"
		var spans := [[0,6,7],[8,5,3],[13,4,2],[17,5,3],[22,6,2],[26,5,2],[30,4,2],[34,5,5]]
		if direction < 0:
			spans.reverse()
		for i in 7:
			var s: Array = spans[i]
			var edge: int = (s[0] + (s[2] if direction > 0 else 0)) * 96
			player.respawn(Vector2(edge - direction * 117, s[1]*96))
			await ticks(3)
			Input.action_press(action)
			await ticks(14)
			Input.action_press("jump")
			await ticks(3)
			check(player.velocity.y < 0, "takeoff")
			for j in 64:
				if player.is_on_floor():
					break
				await ticks(1)
			var dest: Array = spans[i+1]
			check(player.is_on_floor() and abs(player.position.y - dest[1]*96) < 1 and
				player.position.x > dest[0]*96 and player.position.x < (dest[0]+dest[2])*96, "gap %s dir %s" % [i,direction])
			Input.action_release(action)
			Input.action_release("jump")
			await ticks(2)
	player.respawn(Vector2(662,576))
	Input.action_press("right")
	await ticks(12)
	check(not player.is_on_floor(), "left edge")
	Input.action_press("jump")
	await ticks(2)
	check(player.velocity.y < -700, "coyote")
	Input.action_release("right")
	Input.action_release("jump")
	await ticks(2)
	check(player.velocity.y > -400, "short jump")
	player.respawn(Vector2(320,460))
	await ticks(17)
	check(player.velocity.y > 0, "fall")
	Input.action_press("jump")
	await ticks(7)
	check(player.velocity.y < -650, "buffer")
	Input.action_release("jump")
	player.respawn(Vector2(712,730))
	await ticks(5)
	check(player.is_on_floor(), "water recovery")
	if ResourceLoader.exists("res://assets/pixramen-valley-asset-pack-v2/dark-knight/spritesheets/1x/dark-knight-idle.png"):
		player._load_knight()
		for state in ["idle", "run", "jump", "fall"]:
			check(player.sprite.sprite_frames.has_animation(state), state)
		check(player.sprite.sprite_frames.get_frame_count("jump") == 5, "original sheet")
	print("Movement failures: ", errors)
	quit(errors)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame
