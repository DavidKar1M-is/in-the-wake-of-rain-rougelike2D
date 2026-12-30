extends SceneTree

var errors := 0
var hero: NeilPlayer

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		errors += 1

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func _initialize() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var street := current_scene
	check(street.name == "Approach","initial level")
	hero = street.get_node("Neil")
	await ticks(8)
	check(hero.is_on_floor() and absf(hero.position.y-400)<1,"spawn by door")
	check(get_nodes_in_group("guards").is_empty(),"no canal patrols before crossing")
	var rig: NeilRig = hero.get_node("NeilRig")
	check(rig.rest.size()==19 and rig.is_visible_in_tree(),"anatomical rig")
	# Exercise all poses, including clips reached only by enemy actions.
	for clip: StringName in hero.sprite.sprite_frames.get_animation_names():
		var count := 20 if clip in NeilPlayer.ROLL_CLIPS else hero.sprite.sprite_frames.get_frame_count(clip)
		for i in count:
			rig.pose(clip,i)
			check(rig.head.global_position.is_finite(),str(clip)+" valid pose")
			if clip in NeilPlayer.ROLL_CLIPS:
				for cloth: Sprite2D in [rig.coat,rig.lining,rig.scarf]:
					var hem := cloth.offset+Vector2(0,cloth.texture.get_height())
					check(rig.point(cloth,hem).y<3.0, "%s frame %d fabric above ground"%[clip,i])
	hero.roll_rng.seed = 5
	for i in 3:
		hero.respawn(Vector2(606,400))
		await ticks(23)
		Input.action_press("slide")
		await ticks(2)
		Input.action_release("slide")
		var seen: Dictionary[int,bool] = {}
		for tick in 21:
			if hero.action != &"slide":
				break
			seen[rig.pose_index] = true
			await ticks(1)
		check(seen.size()==20,"20 distinct rig ticks per dodge, saw %d"%seen.size())
	hero.respawn(Vector2(611,400))
	await ticks(8)
	Input.action_press("right")
	await ticks(70)
	Input.action_press("jump")
	await ticks(52)
	Input.action_release("jump")
	Input.action_release("right")
	await ticks(12)
	check(hero.is_on_floor() and absf(hero.position.y-344)<1,"walk and jump onto pier "+str(hero.position))
	var last_safe := hero.position
	hero.respawn(Vector2(1331,486))
	await ticks(63)
	check(hero.hp==4 and hero.position.distance_to(last_safe)<3,"safe pier checkpoint after splash "+str(hero.position))
	Input.action_press("right")
	await ticks(16)
	Input.action_press("jump")
	await ticks(58)
	Input.action_release("jump")
	Input.action_release("right")
	await ticks(10)
	check(hero.position.x>=1376 and hero.is_on_floor(),"jump across channel "+str(hero.position))
	var dummy: Area2D = street.get_node("PracticeDummy")
	hero.face(dummy.position.x-hero.position.x)
	Input.action_press("attack")
	await ticks(2)
	Input.action_release("attack")
	await ticks(35)
	check(dummy.get("hits")==1,"training hit at "+str(hero.position))
	Input.action_press("right")
	await ticks(99)
	Input.action_release("right")
	await ticks(45)
	check(current_scene!=street and current_scene.name=="Canal","portal exit")
	check(current_scene.get_node("Neil").hp==4,"HP survives crossing")
	check(get_nodes_in_group("guards").size()==11,"initial canal patrols")
	print("Approach failures: ",errors)
	quit(errors)
