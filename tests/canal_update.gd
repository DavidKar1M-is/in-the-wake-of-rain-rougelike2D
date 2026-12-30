extends SceneTree

var failures := 0
var steps: Array[StringName] = []
var hero: NeilPlayer
var original: Node
var guard_count: int

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func contact(clip: StringName, frame: int) -> void:
	check(hero.is_on_floor(), "step above ground")
	if clip == &"sneak":
		check(frame in [0, 4], "sneak timing")
	else:
		check(frame in [1, 5], "walk/run timing")
	steps.append(clip)

func check_mouse() -> void:
	var event := InputEventMouseButton.new()
	event.pressed = true
	event.button_index = MOUSE_BUTTON_LEFT
	check(event.is_action_pressed(&"attack") and not event.is_action_pressed(&"parry"), "left click attacks")
	event.button_index = MOUSE_BUTTON_RIGHT
	check(event.is_action_pressed(&"parry") and not event.is_action_pressed(&"attack"), "right click parries")

func check_travel() -> void:
	var pano: CanalPanorama = current_scene.panorama
	var width: float = current_scene.width
	check(pano.planes.size() == 4, "four shore planes")
	for i in range(-5, 107):
		pano.follow(Vector2(640 + (width - 1280) * i / 100.0, 360), width)
		for j in range(1, 4):
			var before := pano.planes[j - 1]
			check(before.position.x + before.texture.get_width() < pano.planes[j].position.x, "overlap")
		for j in 4:
			check(absf(pano.planes[j].position.x - pano.ORIGINS[j]) <= 24, "drift")
		if i <= 0:
			check(pano.position.x == 0 and pano.planes[0].position.x == 0, "left border")
		elif i >= 100:
			check(pano.position.x + pano.WIDTH * pano.scale.x == 1280 and pano.planes[3].position.x == 5630, "right border")

func check_gait() -> void:
	hero.get_node("Footsteps").step.connect(contact)
	Input.action_press("left")
	await ticks(45)
	check(hero.position.x >= 20, "left limit")
	Input.action_release("left")
	for modifier in ["", "run", "crouch"]:
		hero.respawn(Vector2(100, 570))
		await ticks(8)
		steps.clear()
		if modifier:
			Input.action_press(modifier)
		Input.action_press("right")
		var frames := {}
		for j in 70:
			await ticks(1)
			if hero.sprite.animation == &"sneak":
				frames[hero.sprite.frame] = true
		print("Step contacts ", modifier, " ", steps)
		check(steps.size() >= 2, "wet footfalls " + modifier)
		if modifier == "crouch":
			check(frames.size() == 8 and steps.has(&"sneak"), "all eight sneak frames")
		Input.action_release("right")
		if modifier:
			Input.action_release(modifier)
		await ticks(12)
	steps.clear()
	await ticks(60)
	check(steps.is_empty(), "idle footsteps")
	hero.respawn(Vector2(130, 570))
	await ticks(6)
	Input.action_press("jump")
	Input.action_press("right")
	await ticks(25)
	check(steps.is_empty(), "jump footsteps")
	Input.action_release("right")
	Input.action_release("jump")

func check_parry() -> void:
	var guard: CanalGuard = current_scene.get_node("Sentinel1")
	hero.respawn(Vector2(280, 572))
	hero.face(1)
	await ticks(6)
	Input.action_press("parry")
	await ticks(7)
	Input.action_release("parry")
	check(hero.action == &"parry" and hero.sprite.animation == &"parry", "parry pose")
	check(not hero.try_parry(1), "unprotected back")
	guard.global_position = hero.global_position + Vector2(60, 0)
	guard.face(-1)
	guard.strike(&"hero", 92, 110, 100, true)
	check(hero.deflected and hero.hp == 5 and guard.stun > 0, "timed parry")
	check(not hero.try_parry(-1), "one deflection per press")
	guard.global_position = guard.home
	await ticks(30)
	Input.action_press("parry")
	await ticks(19)
	Input.action_release("parry")
	check(not hero.try_parry(-1), "expired window")
	hero.take_hit(-1, true)
	check(hero.hp == 4, "late damage")
	await ticks(23)
	check(hero.action == &"get_up", "heavy knockback recovery")
	await ticks(35)
	check(not hero.action, "recovered")
	Input.action_press("attack")
	await ticks(2)
	Input.action_release("attack")
	await ticks(7)
	Input.action_press("attack")
	await ticks(3)
	Input.action_release("attack")
	await ticks(40)
	check(hero.action == &"recovery", "heavy sword recovery")
	await ticks(22)

func check_lives() -> void:
	var guard: CanalGuard = current_scene.get_node("Sentinel2")
	guard.hp = 1
	guard.take_hit(1)
	await ticks(76)
	check(not is_instance_valid(guard), "defeated patrol removed")
	var remaining := get_nodes_in_group("guards")
	var hp := hero.hp
	hero.respawn(Vector2(2960, 625))
	await ticks(60)
	check(hero.hp == hp - 1 and not current_scene.get_node("Weather/DeathCard").visible, "no false death")
	check(get_nodes_in_group("guards") == remaining, "no patrol changes after a splash")
	Input.action_press("restart")
	await ticks(4)
	Input.action_release("restart")
	check(original == current_scene and get_nodes_in_group("guards") == remaining, "no restart exploit")
	for reason in [&"water", &"sword", &"backstab", &"arrow", &"curse"]:
		check(current_scene.get_node("Weather/DeathCard").REASONS.has(reason), "cause " + str(reason))
	hero.face(1)
	hero.hp = 1
	hero.take_hit(1)
	await ticks(12)
	var card: Control = current_scene.get_node("Weather/DeathCard")
	check(card.visible and card.reason == &"backstab", "backstab brush")
	check(get_nodes_in_group("guards") == remaining, "no spawns on death screen")
	await ticks(211)
	check(current_scene != original and current_scene.get_node("Neil").hp == 5, "fresh life")
	check(get_nodes_in_group("guards").size() == guard_count, "restore patrols only now")

func _initialize() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	original = current_scene
	hero = current_scene.get_node("Neil")
	guard_count = get_nodes_in_group("guards").size()
	await ticks(10)
	check_mouse()
	check_travel()
	await check_gait()
	await check_parry()
	await check_lives()
	print("Canal update failures: ", failures)
	quit(failures)
