extends SceneTree

var failures := 0
var hero: NeilPlayer
var guard: CanalGuard
func check(ok: bool,label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)
func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func reset_scene(target: String = "Sentinel1") -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	hero = current_scene.get_node("Neil")
	guard = current_scene.get_node(target)
	for other in get_nodes_in_group("guards"):
		if other != guard:
			other.queue_free()
	await ticks(5)

func _initialize() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	await ticks(4)
	hero = current_scene.get_node("Neil")
	var elite_count := 0
	for enemy: CanalGuard in get_nodes_in_group("guards"):
		check(enemy.position.x>1280,"safe start")
		if enemy.super_armor:
			elite_count += 1
			check(enemy.hp==15 and enemy.position.x>=7800 and enemy.position.x<11500,"armor and location")
		else:
			check(enemy.hp==3,"regular HP")
	check(elite_count==3,"three armored guards")
	check(InputMap.action_get_events("slide")[0].physical_keycode==KEY_C,"roll key")
	check(InputMap.action_get_events("crouch")[0].physical_keycode==KEY_CTRL,"crouch key")
	check(InputMap.action_get_events("dash")[0].physical_keycode==KEY_V,"dash key")
	check(InputMap.action_get_events("attack")[0].button_index==MOUSE_BUTTON_LEFT,"left click")
	check(InputMap.action_get_events("parry")[0].button_index==MOUSE_BUTTON_RIGHT,"right parry")
	var dummy: Area2D = current_scene.get_node("PracticeDummy")
	hero.respawn(Vector2(360,576))
	await ticks(4)
	Input.action_press("attack")
	await ticks(55)
	Input.action_release("attack")
	check(dummy.hits==1 and not hero.action,"hold for a single swing")
	Input.action_press("attack")
	await ticks(2)
	Input.action_release("attack")
	await ticks(13)
	check(current_scene.freeze>0 and dummy.hits==2,"dummy receives first hit")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	Input.parse_input_event(press)
	await ticks(1)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	Input.parse_input_event(release)
	await ticks(52)
	check(dummy.hits==3,"second click during hitstop")
	hero.respawn(Vector2(385,576))
	await ticks(3)
	Input.action_press("dash")
	Input.action_press("attack")
	await ticks(2)
	Input.action_release("dash")
	Input.action_release("attack")
	check(hero.action==&"dash_attack","simultaneous dash attack")
	await ticks(25)
	check(dummy.hits==4,"close range dash attack")
	await reset_scene()
	check(guard.position.x < guard.home.x,"patrol")
	hero.position.x=2180
	await ticks(24)
	check(guard.mode==guard.Mode.CHASE and guard.position.x<guard.home.x-70,"pursuit")
	hero.respawn(Vector2(3250,576))
	guard.position.x=2800
	await ticks(92)
	check(guard.position.x>3080 and guard.mode==guard.Mode.CHASE,"jump across the gap %s"%guard.position)
	hero.respawn(Vector2(1400,480))
	await ticks(60)
	check(guard.mode==guard.Mode.RETURN,"lost sight")
	await ticks(440)
	check(guard.mode==guard.Mode.PATROL,"resume patrol")
	# A floor contact can be slightly above the tile. Exercise the full two-cell drop.
	guard.position = Vector2(2068,384)
	guard.home = Vector2(2400,576)
	guard.mode = guard.Mode.RETURN
	await ticks(85)
	check(guard.position.x>2150 and guard.is_on_floor(),"guard descends tall step")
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
	check(hero.action==&"slide" and hero.sprite.frame==11,"final dodge frame")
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
	await ticks(8)
	check(guard.hp==3,"windup")
	await ticks(5)
	check(guard.hp==2 and current_scene.freeze>0,"active frames")
	Input.parse_input_event(press)
	await ticks(6)
	Input.parse_input_event(release)
	await ticks(41)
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
	await reset_scene("MillGuard")
	hero.respawn(guard.position - Vector2(55,0))
	await ticks(14)
	check(guard.mode==guard.Mode.ATTACK,"armored wind-up")
	var elapsed := guard.elapsed
	guard.take_hit(1)
	check(guard.hp==14 and guard.stun==0 and guard.mode==guard.Mode.ATTACK and guard.elapsed==elapsed,"uninterrupted wind-up")
	for hit in 3:
		for frame in 55:
			if hero.hp<5-hit:
				break
			hero.global_position = guard.global_position + Vector2(55 if hit%2==0 else -55,0)
			await ticks(1)
		check(hero.hp==4-hit,"armored strike %d"%hit)
		if hit<2:
			check(current_scene.shake_remaining==0,"no early heavy shake")
	check(guard.sprite.animation==&"finisher" and guard.sprite.frame==6,"finishing animation")
	check(is_equal_approx(current_scene.finisher_shake_duration,0.3) and current_scene.shake_remaining>0.27 and hero.velocity.x==390,"finishing impact")
	await ticks(21)
	check(current_scene.shake_remaining==0,"shake ends")
	await reset_scene("Sentinel5")
	hero.respawn(guard.position+Vector2(55,0))
	await ticks(3)
	guard.mode = guard.Mode.ATTACK
	guard.elapsed = 23.0/16.0
	Input.action_press("slide")
	await ticks(3)
	Input.action_release("slide")
	await ticks(11)
	check(hero.hp==5 and current_scene.shake_remaining==0,"dodged finisher")
	await reset_scene()
	hero.hp=1
	hero.immunity=0
	hero.take_hit(1)
	await ticks(25)
	check(hero.hp==0 and hero.sprite.animation==&"death","player death")
	await ticks(195)
	check(current_scene.get_node("Neil").hp==5,"restart")
	print("Combat failures: ",failures)
	quit(failures)
