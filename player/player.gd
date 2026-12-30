extends "res://combat/fighter.gd"
class_name NeilPlayer

const ROLL_CLIPS: Array[StringName] = [&"roll_fast", &"roll_heavy", &"roll_shoulder"]
var roll_rng := RandomNumberGenerator.new()

@export var speed := 420.0
@export var walk_speed := 245.0
@export var acceleration := 3100.0
@export var braking := 3900.0
@export var gravity := 1950.0
@export var jump_speed := 918.0
@export var coyote_time := 0.11
@export var jump_buffer := 0.14
@export var slide_speed := 560.0
@export var ladder_speed := 185.0
@export var wall_descent := 150.0
@export var grip_height := 85.0
var sprinting := false
var brake_time := 0.0
var push_time := 0.0
var wall_side := 0
@export var dash_speed := 670.0
@export_range(0.0, 0.2, 0.01) var parry_start := 0.05
@export_range(0.1, 0.35, 0.01) var parry_end := 0.24
@export var sneak_speed := 65.0
var deflected := false
var heavy_stagger := false
var death_cause: StringName = &"sword"
var sneak_phase := 0.0
var travel_limit := INF

@onready var body: CollisionShape2D = $Body
@onready var combo: NeilCombo = $Combo
var grace := 0.0
var buffered := 0.0
var action: StringName = &""
var elapsed := 0.0
var death_time := 0.0
var dodge_cd := 0.0
var dash_cd := 0.0
var detached := 0.0
var ledge := Vector2.ZERO
var ladder: CanalLadder
var water_y := 619.0

func _action(next: StringName) -> void:
	if next in [&"ladder_grab",&"edge_grab",&"hurt",&"drown"]:
		sprinting = false
		push_time = 0
	if next != &"attack":
		combo.reset()
		if next:
			combo.recovery = 0
	action = next
	elapsed = 0
	struck.clear()
	hitbox = Rect2()
	if next:
		sprite.speed_scale = 1
		sprite.stop()
		# Draw once per accepted dodge. Physics and immunity still share the slide action.
		var clip := next
		if next == &"slide":
			clip = ROLL_CLIPS[roll_rng.randi_range(0, ROLL_CLIPS.size() - 1)]
		sprite.play(clip)
		sprite.pause()
	body.shape.size.y = 52 if next in [&"slide",&"crouch"] else 102
	body.position.y = -body.shape.size.y / 2

func _pose(delta: float) -> bool:
	var frames := sprite.sprite_frames
	var f := int(elapsed * frames.get_animation_speed(sprite.animation) + 0.0001)
	if action == &"attack":
		f += combo.first_frame()
	var count := frames.get_frame_count(sprite.animation)
	sprite.frame = mini(count - 1, f)
	elapsed += delta
	return f >= count

func _physics_process(delta: float) -> void:
	_step(delta)
	if is_finite(travel_limit):
		position.x = clampf(position.x, 20, travel_limit - 20)
		if (position.x <= 20 and velocity.x < 0) or (position.x >= travel_limit - 20 and velocity.x > 0):
			velocity.x = 0

func _step(delta: float) -> void:
	tick_status(delta)
	dodge_cd = maxf(0,dodge_cd-delta)
	dash_cd = maxf(0,dash_cd-delta)
	detached = maxf(0,detached-delta)
	if action == &"drown":
		_pose(delta)
		position.y = water_y + 24 + 85 * pow(minf(1,elapsed/1.2),2) + 7*sin(elapsed*13)
		if hp == 0:
			death_time += delta
		return
	if hp == 0:
		death_time += delta
		_pose(delta)
		recover_motion(delta)
		return
	if stun > 0:
		_pose(delta)
		recover_motion(delta)
		return
	if action == &"hurt":
		if heavy_stagger:
			if not is_on_floor():
				recover_motion(delta)
				return
			_action(&"get_up")
			heavy_stagger = false
		else:
			_action(&"")
	if action in [&"parry", &"recovery", &"get_up"]:
		if not _pose(delta):
			recover_motion(delta)
			return
		_action(&"")
	combo.tick(delta)
	var attack_pressed := Input.is_action_just_pressed("attack")
	if action == &"attack":
		if attack_pressed:
			combo.queue_next()
		if elapsed * sprite.sprite_frames.get_animation_speed(action) >= 6 - 0.0001:
			if combo.advance():
				elapsed = 0
				struck.clear()
				hitbox = Rect2()
				face(Input.get_axis("left","right"))
			else:
				if combo.second:
					_action(&"recovery")
					recover_motion(delta)
					return
				_action(&"")
				attack_pressed = false
	# End movement and invulnerability on the same tick, before processing input.
	if action in [&"slide",&"dash",&"dash_attack"]:
		var frames := sprite.sprite_frames
		if elapsed * frames.get_animation_speed(sprite.animation) + 0.0001 >= frames.get_frame_count(sprite.animation):
			velocity.x = clampf(velocity.x,-speed,speed)
			_action(&"")
	sprite.modulate.a = 0.55 if immunity > 0 and int(immunity*15)%2 else 1.0
	var axis := Input.get_axis("left","right")
	var up := Input.is_action_pressed("up")
	var low := Input.is_action_pressed("crouch")
	var jump := Input.is_action_just_pressed("jump")
	if action in [&"edge_grab",&"edge_idle",&"ladder_grab"]:
		_climb(delta,axis,jump,up,low)
		return
	if not action and detached <= 0 and (up or Input.is_action_pressed("down")):
		for rail in get_tree().get_nodes_in_group("ladders"):
			if rail.in_reach(global_position,up):
				ladder = rail
				_action(&"ladder_grab")
				velocity = Vector2.ZERO
				global_position.x = rail.global_position.x
				return
	jump = jump or Input.is_action_just_pressed("up")
	if action == &"crouch" and (not low or jump or not is_on_floor()):
		_action(&"")
		if not jump and is_on_floor():
			sprite.animation = &"crouch"
			sprite.frame = 5
			sprite.pause()
			return
	if not action or action == &"crouch":
		if push_time <= 0 or attack_pressed:
			face(axis)
		if Input.is_action_just_pressed("parry"):
			deflected = false
			_action(&"parry")
		elif Input.is_action_just_pressed("slide") and is_on_floor() and dodge_cd <= 0:
			_action(&"slide")
			dodge_cd = 0.60
			immunity = 0
		elif Input.is_action_just_pressed("dash") and dash_cd <= 0:
			_action(&"dash")
			dash_cd = 0.75
		elif attack_pressed:
			_action(&"attack")
			combo.start()
		elif low and is_on_floor() and not jump and not action:
			_action(&"crouch")
	if action == &"dash" and attack_pressed:
		_action(&"dash_attack")
	# Sprint can start only on the ground. Carry the takeoff speed through the jump.
	if is_on_floor():
		if sprinting and not action and absf(velocity.x)>walk_speed+35 and axis*velocity.x<=0:
			brake_time = 0.18
		sprinting = Input.is_action_pressed("run") and axis != 0 and action != &"crouch"
	if action or not is_on_floor() or axis*velocity.x>0:
		brake_time = 0
	else:
		brake_time = maxf(0,brake_time-delta)
	var pace := speed if sprinting else walk_speed
	if action == &"crouch":
		pace = sneak_speed
	push_time = maxf(0,push_time-delta)
	if push_time <= 0:
		velocity.x = move_toward(velocity.x,axis*pace,(acceleration if axis else braking)*delta)
	if action == &"slide":
		velocity.x = slide_speed*facing
	elif action == &"dash" or (action == &"dash_attack" and elapsed < 0.2):
		velocity.x = dash_speed*facing
		if action == &"dash_attack" and elapsed < 0.15:
			_limit_windup(delta)
	grace = coyote_time if is_on_floor() else maxf(0,grace-delta)
	buffered = jump_buffer if jump else maxf(0,buffered-delta)
	if buffered > 0 and grace > 0 and action not in [&"slide",&"dash"]:
		velocity.y = -jump_speed
		grace = 0
		buffered = 0
	if not (Input.is_action_pressed("jump") or up) and velocity.y < -380:
		velocity.y = -380
	velocity.y = minf(velocity.y + gravity*delta,1180)
	if action == &"dash":
		velocity.y = 0
	wall_side = 0
	if not action and not is_on_floor() and detached <= 0 and velocity.y >= 0:
		for side: int in [facing,-facing]:
			if side*axis >= 0 and test_move(global_transform, Vector2(side * 1.5,0)):
				wall_side = side
				face(side)
				velocity.y = minf(velocity.y,wall_descent)
				break
	move_and_slide()
	if action:
		_animate_action(delta)
	else:
		_locomotion(axis)

# Keep the first target in front of the blade until the active dash frames.
func _limit_windup(delta: float) -> void:
	var targets := get_tree().get_nodes_in_group("guards")
	targets.append_array(get_tree().get_nodes_in_group("practice"))
	for target: Node2D in targets:
		var distance := (target.global_position.x-global_position.x)*facing
		if distance >= 0 and target.hp > 0 and absf(global_position.y-target.global_position.y)<65:
			velocity.x = facing * minf(absf(velocity.x),maxf(0,distance-42)/delta)

func _animate_action(delta: float) -> void:
	if action == &"crouch":
		if elapsed >= 0.1 and is_on_floor() and absf(velocity.x) > 6:
			var frames := sprite.sprite_frames
			sneak_phase = fmod(sneak_phase + absf(velocity.x) * delta / sneak_speed * frames.get_animation_speed(&"sneak"), 8.0)
			sprite.animation = &"sneak"
			sprite.frame = int(sneak_phase)
		else:
			sneak_phase = 0.0
			sprite.animation = &"crouch"
			sprite.frame = mini(int(elapsed * 20), 2)
		elapsed += delta
		return
	_pose(delta)
	if action == &"attack":
		if sprite.frame in [3,4,7,8]:
			strike(&"guards", 104, 98, 78)
	elif action == &"dash_attack" and sprite.frame in [3,4,5,6,7]:
		strike(&"guards", 116, 92, 67)

func _locomotion(axis: float) -> void:
	sprite.speed_scale = 1
	if is_on_floor():
		if brake_time > 0:
			sprite.flip_h = velocity.x < 0 if absf(velocity.x)>1 else facing<0
			sprite.animation = &"brake"
			sprite.pause()
			sprite.frame = mini(2,int((0.18-brake_time)*15))
		elif absf(velocity.x)>12:
			sprite.speed_scale = clampf(absf(velocity.x)/speed,0.5,1)
			sprite.play(&"run")
		else:
			sprite.play(&"idle")
	elif push_time > 0:
		sprite.play(&"wall_off")
	elif (wall_side or is_on_wall()) and velocity.y >= 0 and detached <= 0:
		var probe := global_position + Vector2(facing*24,0)
		var ray := PhysicsRayQueryParameters2D.create(probe-Vector2(0,120),probe,1)
		var hit := get_world_2d().direct_space_state.intersect_ray(ray)
		if axis*facing>0 and not Input.is_action_pressed("crouch") and not Input.is_action_pressed("down") \
				and hit and hit.normal.y < -0.8 and position.y - hit.position.y >= 50 and hit.position.y + grip_height < water_y:
			ledge = hit.position
			position.y = ledge.y + grip_height
			velocity = Vector2.ZERO
			_action(&"edge_grab")
		else:
			sprite.play(&"wall_slide")
	else:
		sprite.play(&"jump" if velocity.y < -145 else (&"up_to_fall" if velocity.y < 145 else &"fall"))

func _climb(delta: float, axis: float, jump: bool, up: bool, low: bool) -> void:
	var down := Input.is_action_pressed("down")
	if action == &"ladder_grab":
		var vertical := int(down)-int(up)
		if jump or low or axis:
			_action(&"")
			detached = 0.3
			velocity.y = -jump_speed if jump else 0.0
			grace = 0
			return
		position.y += vertical * delta * ladder_speed
		sprite.frame = int(absf(position.y-ladder.position.y)/9)%8
		if position.y <= ladder.position.y or position.y >= ladder.position.y+ladder.height:
			var top := position.y <= ladder.position.y
			position.y = ladder.position.y if top else ladder.position.y+ladder.height
			if top:
				position.x += 58
			_action(&"")
			detached = 0.25
		return
	if jump and axis*facing < 0:
		_action(&"")
		velocity = Vector2(-facing*walk_speed,-jump_speed*0.53)
		push_time = 0.21
		detached = 0.35
		grace = 0
		sprinting = false
		sprite.play(&"wall_off")
	elif jump or up:
		global_position = ledge + Vector2(facing*21,-1)
		velocity = Vector2.ZERO
		_action(&"")
	elif low or down or axis*facing < 0:
		detached = 0.35 if axis*facing < 0 else 0.1
		_action(&"")
		if axis*facing < 0:
			push_time = 0.18
			velocity.x = -facing * walk_speed
			sprite.play(&"wall_off")
	elif action == &"edge_grab" and _pose(delta):
		_action(&"edge_idle")
		sprite.play()

func _input(event: InputEvent) -> void:
	# Keep clicks that arrive while a hit pauses the physics ticks.
	if not get_tree().paused and action == &"attack" and event.is_action_pressed("attack"):
		combo.queue_next()

func try_parry(direction: int) -> bool:
	if action != &"parry" or deflected or facing == direction or hp == 0:
		return false
	if elapsed < parry_start or elapsed > parry_end:
		return false
	deflected = true
	impact.emit(global_position + Vector2(30 * facing, -82), facing)
	return true

func take_hit(direction: int, finisher: bool = false, source: StringName = &"sword") -> void:
	if hp == 0 or immunity > 0 or action in [&"slide",&"drown"]:
		return
	if source == &"sword" and try_parry(direction):
		return
	death_cause = &"backstab" if source == &"sword" and facing == direction else source
	heavy_stagger = finisher
	super.take_hit(direction,finisher)
	_action(&"death" if hp == 0 else &"hurt")

func submerge(level: float) -> void:
	if action == &"drown" or hp == 0:
		return
	death_cause = &"water"
	heavy_stagger = false
	water_y = level
	hp -= 1
	stun = 0
	immunity = 0
	sprite.modulate.a = 1
	velocity = Vector2.ZERO
	_action(&"drown")
	if hp == 0:
		died.emit()

func respawn(point: Vector2) -> void:
	_action(&"")
	heavy_stagger = false
	deflected = false
	combo.recovery = 0.0
	sneak_phase = 0.0
	sprinting = false
	brake_time = 0
	push_time = 0
	detached = 0
	global_position = point
	velocity = Vector2.ZERO
	grace = 0
	buffered = 0
	death_time = 0
	stun = 0
	immunity = 0
	sprite.modulate.a = 1
	sprite.play(&"idle")
	reset_physics_interpolation()
