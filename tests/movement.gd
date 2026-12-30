extends SceneTree

var player: NeilPlayer
var errors := 0
func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		errors += 1

func on_surface(landing: Vector3i) -> bool:
	if not player.is_on_floor():
		return false
	var base := landing.y * 96.0
	var highest := base
	var space := player.get_world_2d().direct_space_state
	# The rectangle rests on the highest point below its full 36 px footprint.
	for dx in range(-18, 19, 2):
		var from := Vector2(player.position.x + dx, base - 10.0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2.DOWN * 12, 1))
		if not hit.is_empty():
			highest = minf(highest, hit.position.y)
	return absf(player.position.y - highest) < 1.0

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func _initialize() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	player = current_scene.get_node("Neil")
	for guard in get_nodes_in_group("guards"):
		guard.queue_free()
	await ticks(5)
	check(InputMap.action_get_events("run")[0].physical_keycode == KEY_SHIFT,"Shift")
	var clips := {"idle":6,"run":8,"attack":12,"death":11,"hurt":4,"jump":3,"up_to_fall":2,
		"fall":3,"edge_grab":5,"edge_idle":6,"wall_slide":3,"crouch":6,"dash":7,
		"dash_attack":10,"roll_fast":8,"roll_heavy":8,"roll_shoulder":8,"wall_off":3,"brake":3,"ladder_grab":8,"drown":12}
	for key in clips:
		check(player.sprite.sprite_frames.get_frame_count(key)==clips[key],key)
	var tiles: TileMapLayer = current_scene.get_node("Terraces")
	check(tiles.get_cell_source_id(Vector2i(30,7)) == -1,"no underwater ledge")
	var spans: Array[Vector3i] = []
	for x in tiles.get_used_rect().end.x:
		for y in 8:
			if tiles.get_cell_source_id(Vector2i(x,y)) < 0:
				continue
			if spans.size()>0 and spans[-1].y==y and spans[-1].z==x:
				spans[-1].z = x+1
			else:
				spans.append(Vector3i(x,y,x+1))
			break
	Input.action_press("run")
	for direction in [1,-1]:
		var action := "right" if direction == 1 else "left"
		if direction < 0:
			spans.reverse()
		for i in spans.size()-1:
			var s := spans[i]
			var dest := spans[i+1]
			var edge: int = (s.z if direction>0 else s.x)*96
			player.respawn(Vector2(edge-direction*116,s.y*96))
			await ticks(3)
			Input.action_press(action)
			await ticks(14)
			Input.action_press("jump")
			await ticks(3)
			for j in 72:
				if player.is_on_floor():
					break
				if (player.position.x-(dest.x+dest.z)*48)*direction>0:
					Input.action_release(action)
				await ticks(1)
			check(on_surface(dest) and
				player.position.x > dest.x*96 and player.position.x < dest.z*96,
				"jump from %s to %s landed %s" % [s,dest,player.position])
			Input.action_release(action)
			Input.action_release("jump")
			await ticks(2)
	print("Tested ",2*(spans.size()-1)," jumps")
	player.respawn(Vector2(2870,576))
	Input.action_press("right")
	await ticks(12)
	check(not player.is_on_floor(), "left edge")
	Input.action_press("jump")
	await ticks(2)
	check(player.velocity.y < -700, "coyote")
	Input.action_release("right")
	Input.action_release("jump")
	Input.action_release("run")
	await ticks(2)
	check(player.velocity.y > -400, "short jump")
	player.respawn(Vector2(320,460))
	await ticks(17)
	Input.action_press("jump")
	await ticks(7)
	check(player.velocity.y < -650, "buffer")
	Input.action_release("jump")
	player.respawn(Vector2(4000,576))
	await ticks(3)
	Input.action_press("up")
	await ticks(10)
	check(player.action == &"ladder_grab","ladder")
	await ticks(60)
	Input.action_release("up")
	check(player.position.y < 386,"ladder top")
	player.respawn(Vector2(3999,470))
	Input.action_press("right")
	await ticks(20)
	check(player.action == &"edge_grab","reaching for the edge")
	await ticks(7)
	check(player.action == &"edge_idle","grab")
	Input.action_press("jump")
	await ticks(3)
	Input.action_release("jump")
	Input.action_release("right")
	check(player.position.y<=385,"climb")
	player.respawn(Vector2(310,576))
	await ticks(4)
	Input.action_press("crouch")
	await ticks(6)
	check(player.action == &"crouch" and player.body.shape.size.y<60,"crouch")
	Input.action_release("crouch")
	await ticks(3)
	player.respawn(Vector2(2960,614))
	await ticks(18)
	check(player.action == &"drown" and player.hp==4,"water costs one")
	await ticks(49)
	check(player.is_on_floor() and player.hp==4,"water recovery")
	player.hp=1
	player.respawn(Vector2(2960,622))
	await ticks(25)
	check(player.hp==0 and player.sprite.animation==&"drown" and player.sprite.frame>0,"drowning death")
	await ticks(195)
	check(current_scene.get_node("Neil").hp==5,"water death reset")
	print("Movement failures: ",errors)
	quit(errors)
