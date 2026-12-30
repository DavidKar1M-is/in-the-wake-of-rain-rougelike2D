class_name CanalGuard
extends "res://combat/fighter.gd"

enum Mode { PATROL, CHASE, ATTACK, RETURN, DEAD }
@export var patrol_radius := 65.0
@export var detection := 245.0
@export var sight_distance := 670.0
@export var pursuit_speed := 210.0
@export var patrol_speed := 36.4
@export var return_speed := 112.0
@export var launch_speed := 231.0
@export var crossing_speed := 266.0
@export var jump_height := 172.0
@export var practice_boundary := 1280.0
@export var lost_delay := 0.85
var flight_gravity := 1950.0
@onready var home := global_position
@onready var player: NeilPlayer = get_tree().get_first_node_in_group("hero")
@onready var floor_map: TileMapLayer = get_node("../Terraces")
var mode := Mode.PATROL
var patrol_dir := -1
var elapsed := 0.0
var cooldown := 0.0
var unseen := 0.0
var last_seen := Vector2.ZERO
var combo := 0
var swing := 0
var landing_x := 0.0
var jumping := false

func _visible_target(offset: Vector2) -> bool:
	if player.position.x < practice_boundary or player.hp == 0 or player.action == &"drown" or offset.length() > sight_distance:
		return false
	var eyes := global_position - Vector2(0,95)
	var head: Vector2 = player.global_position - Vector2(0,91)
	var ray := PhysicsRayQueryParameters2D.create(eyes,head,1)
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func _physics_process(delta: float) -> void:
	tick_status(delta)
	cooldown = maxf(0, cooldown - delta)
	if mode == Mode.DEAD or stun > 0:
		recover_motion(delta)
		return
	var offset: Vector2 = player.global_position - global_position
	var seen := _visible_target(offset)
	if seen:
		last_seen = player.global_position
		unseen = 0
		if mode in [Mode.PATROL,Mode.RETURN] and offset.length() <= detection:
			mode = Mode.CHASE
	else:
		unseen += delta
		if mode in [Mode.ATTACK,Mode.CHASE] and (unseen >= lost_delay or player.hp == 0 or player.position.x < practice_boundary):
			mode = Mode.RETURN
	if jumping and is_on_floor() and velocity.y >= 0:
		jumping = false
		flight_gravity = 1950
	if jumping:
		velocity.x = clampf((landing_x-position.x)*12,-crossing_speed,crossing_speed)
		sprite.play(&"walk")
	elif not is_on_floor():
		velocity.x = move_toward(velocity.x,0,delta*600)
	else:
		velocity.x = 0
		match mode:
			Mode.PATROL:
				if (position.x - home.x) * patrol_dir >= patrol_radius:
					patrol_dir *= -1
				_walk(position.x + patrol_dir*64,patrol_speed)
			Mode.CHASE:
				face(offset.x)
				if seen and absf(offset.x) < 85 and absf(offset.y) < 62:
					sprite.play("idle")
					if cooldown <= 0:
						mode = Mode.ATTACK
						elapsed = 0
						swing = -1
				else:
					_walk(last_seen.x,pursuit_speed)
			Mode.RETURN:
				if absf(position.x-home.x) <= 5:
					mode = Mode.PATROL
				else:
					_walk(home.x,return_speed)
			Mode.ATTACK:
				_attack(delta,offset)
	velocity.y += flight_gravity * delta
	move_and_slide()
	position.x = maxf(practice_boundary+26,position.x)
	if position.y > 620 and mode != Mode.DEAD:
		global_position = home
		jumping = false
		velocity = Vector2.ZERO
		mode = Mode.PATROL

func _attack(delta: float, offset: Vector2) -> void:
	# Armored guards branch into a separate finishing animation after strike two.
	# Track the player through the wind-up and the active contact window.
	face(offset.x)
	var frame := int(elapsed * 16)
	elapsed += delta
	if super_armor and frame >= 18 and frame < 30:
		sprite.animation = &"finisher"
		sprite.pause()
		sprite.frame = frame - 18
		if sprite.frame in [6,7,8]:
			if swing != 2:
				struck.clear()
				swing = 2
			strike(&"hero",115,112,108,true)
		return
	if frame >= 22:
		combo = 1-combo
		mode = Mode.CHASE
		cooldown = 0.5
		return
	sprite.animation = &"cleave" if combo == 0 else &"sweep"
	sprite.pause()
	sprite.frame = frame
	var hit := 0 if frame in [6,7] else (1 if frame in [14,15] else -1)
	if hit < 0:
		return
	if swing != hit:
		swing = hit
		struck.clear()
	if combo == 0 and hit == 0:
		strike(&"hero",99,115,111)
	elif combo == 1 and hit == 0:
		strike(&"hero",103,57,53)
	elif combo == 1:
		strike(&"hero",90,120,81)
	else:
		strike(&"hero",97,74,48)

func _surface(column: int) -> float:
	for row in 7:
		if floor_map.get_cell_source_id(Vector2i(column,row)) >= 0:
			return row*96.0
	return INF

func _walk(target_x: float, pace: float) -> void:
	var direction := int(signf(target_x - position.x))
	if direction == 0:
		sprite.play(&"idle")
		return
	face(direction)
	var next := floori((position.x + direction*38)/96)
	var floor_y := _surface(next)
	if not is_equal_approx(roundf(position.y),floor_y):
		if mode == Mode.PATROL:
			patrol_dir = -direction
			return
		# Find the next walkable top, even across a two-cell canal.
		for i in 2:
			if floor_y != INF:
				break
			next += direction
			floor_y = _surface(next)
		if floor_y == INF or absf(floor_y-roundf(position.y))>192:
			sprite.play(&"idle")
			return
		landing_x = next*96+48
		jumping = true
		# A shallow arc across water, just enough clearance for the taller steps.
		var rise := position.y - floor_y
		var apex := maxf(rise+16, jump_height if absf(landing_x-position.x)>110 else 55)
		var duration := maxf(0.55,absf(landing_x-position.x)/crossing_speed + 0.04)
		flight_gravity = 2.0*pow((sqrt(apex)+sqrt(apex-rise))/duration,2)
		velocity.y = -sqrt(2.0*flight_gravity*apex) - flight_gravity/120.0
		velocity.x = direction * launch_speed
		return
	velocity.x = direction*pace
	sprite.play(&"walk")

func take_hit(direction: int, finisher: bool = false) -> void:
	if immunity > 0 or hp == 0:
		return
	super.take_hit(direction,finisher)
	queue_redraw()
	if hp > 0 and super_armor:
		return
	if hp == 0:
		mode = Mode.DEAD
		sprite.play("dead")
		var fade := create_tween()
		fade.tween_interval(0.55)
		fade.tween_property(self,"modulate:a",0.0,0.5)
		fade.tween_callback(queue_free)
	else:
		mode = Mode.CHASE
		last_seen = player.position
		sprite.play("hurt")
		cooldown = 0.24
	if _surface(floori((position.x+direction*52)/96)) == INF:
		velocity.x = 0

func _draw() -> void:
	if super_armor and hp > 0:
		draw_colored_polygon(PackedVector2Array([Vector2(-7,-143),Vector2(-7,-151),Vector2(0,-148),Vector2(7,-151),Vector2(7,-143),Vector2(0,-137)]), Color("ffce72"))
	if hp > 0 and (hp < max_hp or super_armor):
		draw_rect(Rect2(-25,-133,50,5),Color("171622"))
		draw_rect(Rect2(-24,-132,48.0*hp/max_hp,3),Color("ffce72") if super_armor else Color("ff7259"))
