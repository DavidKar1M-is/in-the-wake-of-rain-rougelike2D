extends SceneTree

var failures := 0
var hero
var guard
func check(ok: bool,label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)
func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func reset_scene() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	hero = current_scene.get_node("Player")
	guard = current_scene.get_node("Guard")
	for other in get_nodes_in_group("guards"):
		if other != guard:
			other.queue_free()
	await ticks(5)

func _initialize() -> void:
	await reset_scene()
	check(guard.position.x < guard.home.x,"patrol")
	hero.position.x=255
	await ticks(24)
	check(guard.mode==guard.Mode.CHASE and guard.position.x<guard.home.x-70,"pursuit")
	hero.respawn(Vector2(1000,480))
	await ticks(88)
	check(guard.position.x>785 and guard.mode==guard.Mode.CHASE,"jump across the gap %s"%guard.position)
	hero.respawn(Vector2(2100,576))
	await ticks(60)
	check(guard.mode==guard.Mode.RETURN,"lost sight")
	await ticks(150)
	check(guard.mode==guard.Mode.PATROL,"resume patrol")
	for combo in 2:
		await reset_scene()
		guard.combo=combo
		hero.position.x=guard.position.x-54
		await ticks(16)
		check(guard.mode==guard.Mode.ATTACK and hero.hp==5,"telegraph")
		hero.position.x=guard.position.x+42
		await ticks(13)
		check(hero.hp==4 and guard.facing==1,"track crossover %s"%combo)
		await ticks(22)
		hero.respawn(Vector2(guard.position.x-36,576))
		await ticks(23)
		check(hero.hp==3 and guard.facing==-1,"follow up %s"%combo)
	await reset_scene()
	hero.position.x=guard.position.x-60
	await ticks(15)
	Input.action_press("slide")
	await ticks(2)
	Input.action_release("slide")
	for i in 19:
		hero.take_hit(1)
		check(hero.hp==5,"slide immune %d"%i)
		await ticks(1)
	check(hero.action==&"slide" and hero.sprite.frame==4,"final dodge frame")
	await ticks(1)
	check(hero.action!=&"slide","dodge ended")
	hero.take_hit(1)
	check(hero.hp==4 and hero.action==&"hurt","slide expiry")
	await reset_scene()
	hero.position.x=guard.position.x-80
	hero.face(-1)
	Input.action_press("attack")
	await ticks(2)
	Input.action_release("attack")
	await ticks(21)
	check(guard.hp==3,"no back hits")
	await reset_scene()
	hero.position.x=guard.position.x-56
	Input.action_press("attack")
	await ticks(2)
	Input.action_release("attack")
	await ticks(15)
	check(guard.hp==3,"windup")
	await ticks(6)
	check(guard.hp==2 and current_scene.freeze>0,"active frames")
	await ticks(42)
	check(guard.hp==1,"combo damage %d"%guard.hp)
	hero.respawn(Vector2(guard.position.x-160,576))
	Input.action_press("dash")
	await ticks(4)
	Input.action_release("dash")
	Input.action_press("attack")
	await ticks(2)
	Input.action_release("attack")
	check(hero.action==&"dash_attack","dash attack")
	await ticks(17)
	check(guard.hp==0 and guard.mode==guard.Mode.DEAD,"guard defeated")
	await ticks(70)
	check(not is_instance_valid(guard),"despawn")
	hero.hp=1
	hero.immunity=0
	hero.take_hit(1)
	await ticks(25)
	check(hero.hp==0 and hero.sprite.animation==&"death","player death")
	await ticks(80)
	check(current_scene.get_node("Player").hp==5,"restart")
	print("Combat failures: ",failures)
	quit(failures)
