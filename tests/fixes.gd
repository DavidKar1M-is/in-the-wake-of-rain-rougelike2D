extends SceneTree

var failures := 0
var neil: NeilPlayer
var guard: CanalGuard

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func _initialize() -> void:
	change_scene_to_file("res://world/canal.tscn")
	await scene_changed
	neil = current_scene.get_node("Neil")
	guard = current_scene.get_node("MillGuard")
	for other in get_nodes_in_group("guards"):
		if other != guard:
			other.queue_free()
	await ticks(6)
	await check_roll()
	await check_running()
	await check_walls()
	await check_ladders()
	await check_stagger()
	await check_pause()
	check_moon()
	print("Fixes failures: ",failures)
	quit(failures)

func check_roll() -> void:
	var clips := neil.sprite.sprite_frames
	var replacement := clips.get_frame_texture(&"slide",4) as AtlasTexture
	check(replacement.atlas.resource_path.ends_with("neil_roll_entry.png"),"forearm landing on frame five")
	check(clips.get_animation_speed(&"slide")==36,"roll frame rate")
	var start := neil.position
	var frames := {}
	Input.action_press("slide")
	await ticks(1)
	Input.action_release("slide")
	for i in 20:
		if not neil.action and i==0:
			await ticks(1)
		check(neil.action==&"slide","dodge duration")
		frames[neil.sprite.frame]=true
		check(absf(neil.velocity.x-560.0)<0.5,"roll speed")
		if i==19:
			check(absf(neil.position.x-start.x-560.0/3.0)<1,"roll distance")
		await ticks(1)
	check(frames.size()==12 and not neil.action,"twelve roll poses in 20 physics ticks")
	neil.respawn(start)
	await ticks(4)

func check_running() -> void:
	Input.action_press("right")
	await ticks(9)
	Input.action_press("jump")
	await ticks(5)
	Input.action_press("run")
	await ticks(9)
	check(neil.velocity.x == neil.walk_speed, "cannot start sprint midair")
	Input.action_release("jump")
	neil.respawn(Vector2(150,570))
	await ticks(17)
	check(neil.velocity.x == neil.speed,"sprint on ground")
	Input.action_press("jump")
	await ticks(6)
	Input.action_release("run")
	await ticks(6)
	check(neil.velocity.x == neil.speed, "carry sprint after takeoff")
	Input.action_release("jump")
	Input.action_press("run")
	neil.respawn(Vector2(145,570))
	await ticks(22)
	Input.action_release("right")
	await ticks(6)
	check(neil.sprite.animation==&"brake","brake pose")
	Input.action_release("run")
	await ticks(13)
	check(neil.sprite.animation==&"idle","end brake")

func check_walls() -> void:
	for side: int in [1,-1]:
		var toward := "right" if side>0 else "left"
		var away := "left" if side>0 else "right"
		neil.respawn(Vector2(835 if side>0 else 1278,440))
		Input.action_press(toward)
		await ticks(30)
		check(neil.action==&"edge_idle" and absf(neil.position.y-469)<2,"hands at rim %d"%side)
		Input.action_release(toward)
		Input.action_press(away)
		Input.action_press("jump")
		await ticks(4)
		check(neil.sprite.animation==&"wall_off" and neil.velocity.x*side<0 and neil.velocity.y<0,"push away")
		Input.action_release(away)
		Input.action_release("jump")
		await ticks(30)
	neil.respawn(Vector2(4014,502))
	neil.face(1)
	await ticks(9)
	check(neil.sprite.animation==&"wall_slide" and neil.velocity.y<=neil.wall_descent,"neutral wall slide")

func check_ladders() -> void:
	for rail: CanalLadder in get_nodes_in_group("ladders"):
		neil.respawn(rail.position+Vector2(62,0))
		guard.position = rail.position + Vector2(-34,rail.height-4)
		guard.velocity = Vector2.ZERO
		guard.mode = CanalGuard.Mode.PATROL
		guard.home = guard.position
		guard.patrol_dir = 1
		await ticks(25)
		check(guard.ladder==rail, "climb %s %s %s"%[rail.name,guard.position,guard.mode])
		var start := guard.position.y
		await ticks(30)
		check(absf(start-guard.position.y-neil.ladder_speed*0.375)<0.1, "75 percent climb speed")
		await ticks(48)
		check(guard.ladder==null and absf(guard.position.y-rail.position.y)<9,"reached top")
		guard.cooldown = 0

func check_stagger() -> void:
	neil.respawn(Vector2(8100,380))
	neil.face(1)
	guard.position = Vector2(8164,380)
	guard.home = guard.position
	guard.mode = CanalGuard.Mode.CHASE
	guard.elapsed = 0
	guard.struck.clear()
	guard.velocity = Vector2.ZERO
	await ticks(7)
	Input.action_press("parry")
	await ticks(7)
	Input.action_release("parry")
	guard.face(-1)
	guard.strike(&"hero",104,110,106,true)
	check(neil.deflected and guard.vulnerable() and guard.stun==2.5 and neil.hp==5, "elite parry")
	await ticks(45)
	check(guard.sprite.animation==&"stagger" and guard.sprite.frame>=6 and guard.position.x>8170, "recoil and kneel")
	Input.action_press("attack")
	await ticks(3)
	Input.action_release("attack")
	await ticks(28)
	check(guard.hp==13 and guard.mode==CanalGuard.Mode.STAGGER, "double damage while kneeling")
	guard.take_hit(1)
	check(guard.hp==11 and guard.vulnerable(), "stay staggered after damage")
	await ticks(65)
	check(guard.vulnerable(),"stagger persists")
	await ticks(34)
	check(not guard.vulnerable() and guard.mode!=CanalGuard.Mode.STAGGER,"stagger runs out")
	guard.take_hit(1)
	check(guard.hp==10,"normal damage resumes")

func key_p(pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_P
	event.pressed = pressed
	Input.parse_input_event(event)

func check_pause() -> void:
	key_p(true)
	await ticks(2)
	key_p(false)
	var time: float = current_scene.water_time
	var pano: CanalPanorama = current_scene.panorama
	var offset := pano.cloud_offset
	var at := guard.position
	await ticks(12)
	check(pano.cloud_offset==offset,"clouds stop on pause")
	check(paused and current_scene.water_time==time and guard.position==at,"pause stops scene")
	key_p(true)
	await ticks(2)
	key_p(false)
	check(not paused, "P resumes")
	paused = false

func check_moon() -> void:
	var pano: CanalPanorama = current_scene.panorama
	var wind := pano.cloud_offset
	pano._process(1.0)
	check(wind != pano.cloud_offset and pano.water.get_shader_parameter("cloud_offset")==pano.cloud_offset,"autonomous clouds")
	check(pano.moon_center.is_equal_approx(Vector2(263.68,120.24)),"moon coordinates")
	check(pano.sky.get_index()==0,"sky is behind all planes")
	var clearance := INF
	# At the lowest camera position the ridge is highest on screen.
	var floor_y := pano.position.y
	pano.position.y = -155
	for x in range(int(pano.WIDTH)):
		clearance = minf(clearance,pano.ridge_y(pano.position.x+x*pano.scale.x) - pano.moon_center.y-pano.moon_radius)
	pano.position.y = floor_y
	print("Minimum clearance ",clearance)
	check(clearance>0,"disc clears every mountain and tower in the distant range")
	var brightest := 0.0
	var darkest := 1.0
	for i in range(101):
		pano.follow(Vector2(640+(current_scene.width-1280)*i/100.0,360),current_scene.width)
		check(pano.water.get_shader_parameter("moon_visible")==pano.moon_visible,"reflection follows occlusion")
		brightest = maxf(brightest,pano.moon_visible)
		darkest = minf(darkest,pano.moon_visible)
		check(pano.sky.get_global_transform().origin.length()<0.1,"camera-relative night sky")
	check(brightest==1 and darkest==0,"moon occlusion %s to %s"%[darkest,brightest])
