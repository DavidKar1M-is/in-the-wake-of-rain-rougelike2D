extends SceneTree

var failures := 0
var hero
var guard

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func swing() -> void:
	Input.action_press("attack")
	await ticks(2)
	Input.action_release("attack")

func _initialize() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	hero = current_scene.get_node("Player")
	guard = current_scene.get_node("Guard")
	await ticks(14)
	check(guard.position.x < guard.home.x, "patrol")
	hero.position.x = 410
	await ticks(5)
	check(guard.mode == guard.Mode.CHASE, "detect")
	hero.position.x = 90
	await ticks(3)
	check(guard.mode == guard.Mode.RETURN, "leash")
	await ticks(25)
	hero.position.x = guard.position.x - 74
	hero.face(-1)
	await swing()
	await ticks(16)
	check(guard.hp == 3, "no backwards hits")
	await ticks(23)
	check(hero.hp == 4, "guard attack")
	await ticks(27)
	hero.position.x = guard.position.x - 80
	hero.face(1)
	await swing()
	await ticks(7)
	check(guard.hp == 3, "windup")
	await ticks(4)
	check(guard.hp == 2 and current_scene.freeze > 0, "active frames + hitstop")
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://strike.png")
	await ticks(9)
	check(guard.hp == 2 and guard.velocity.x > 0, "one hit and knockback")
	await ticks(20)
	for i in 2:
		hero.position.x = guard.position.x + 70 if guard.position.x < 595 else guard.position.x - 70
		hero.face(guard.position.x - hero.position.x)
		await swing()
		await ticks(36)
	check(guard.hp == 0 and guard.mode == guard.Mode.DEAD, "guard defeated")
	await ticks(50)
	check(not is_instance_valid(guard), "despawn")
	hero.immunity = 0
	hero.hp = 1
	hero.take_hit(1)
	check(hero.hp == 0, "player death")
	await ticks(105)
	check(current_scene.get_node("Player").hp == 5, "restart after death")
	hero = current_scene.get_node("Player")
	await ticks(6)
	Input.action_press("jump")
	await ticks(24)
	check(hero.position.y < 430 and current_scene.get_node("Water").global_position.y == 619, "water height")
	Input.action_release("jump")
	if ResourceLoader.exists("res://assets/pixramen-valley-asset-pack-v2/dark-knight/spritesheets/1x/dark-knight-idle.png"):
		hero._load_knight()
		hero.face(-1)
		await swing()
		await ticks(11)
		check(hero.get_node("Sword").sheet.frame == 3 and hero.hitbox.end.x == hero.position.x, "knight left swing")
	print("Combat failures: ",failures)
	quit(failures)
