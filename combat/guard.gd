extends "res://combat/fighter.gd"

enum Mode { PATROL, CHASE, ATTACK, RETURN, DEAD }
@export var patrol_radius := 65.0
@export var detection := 155.0
@export var leash := 300.0
@onready var home := global_position
@onready var player := get_tree().get_first_node_in_group("hero")
var mode := Mode.PATROL
var patrol_dir := -1
var elapsed := 0.0
var cooldown := 0.0

func _physics_process(delta: float) -> void:
	tick_status(delta)
	cooldown = maxf(0, cooldown - delta)
	if mode == Mode.DEAD or stun > 0:
		recover_motion(delta)
		return
	var distance: Vector2 = player.global_position - global_position
	var lost: bool = player.hp == 0 or absf(player.global_position.x - home.x) > leash or absf(distance.y) > 155
	if mode == Mode.PATROL and not lost and absf(distance.x) < detection and absf(distance.y) < 85:
		mode = Mode.CHASE
	if mode == Mode.CHASE and lost:
		mode = Mode.RETURN
	velocity.x = 0
	match mode:
		Mode.PATROL:
			if (position.x - home.x) * patrol_dir >= patrol_radius:
				patrol_dir *= -1
			walk(patrol_dir, 52)
		Mode.CHASE:
			face(distance.x)
			if absf(distance.x) < 81 and absf(distance.y) < 55:
				sprite.play("idle")
				if cooldown <= 0:
					mode = Mode.ATTACK
					elapsed = 0
					struck.clear()
			else:
				walk(distance.x, 153)
		Mode.RETURN:
			if absf(position.x - home.x) < 4:
				mode = Mode.PATROL
			else:
				walk(home.x - position.x, 110)
		Mode.ATTACK:
			elapsed += delta
			var frame := int(elapsed * 16)
			if frame >= 14:
				mode = Mode.RETURN if lost else Mode.CHASE
				cooldown = 0.55
			else:
				sprite.animation = &"attack"
				sprite.pause()
				sprite.frame = frame
				if frame in [7,8,9]:
					strike(&"hero",93,76,49)
	velocity.y += 1950 * delta
	move_and_slide()

func walk(direction: float, pace: float) -> void:
	face(direction)
	var foot := global_position + Vector2(facing * 30, -8)
	var probe := PhysicsRayQueryParameters2D.create(foot, foot + Vector2.DOWN * 28, 1)
	if get_world_2d().direct_space_state.intersect_ray(probe).is_empty() or (position.x - home.x) * facing > leash:
		patrol_dir = -facing
		sprite.play("idle")
		return
	velocity.x = pace * facing
	sprite.play("walk")

func take_hit(direction: int) -> void:
	if immunity > 0 or hp == 0:
		return
	super.take_hit(direction)
	queue_redraw()
	if hp == 0:
		mode = Mode.DEAD
		sprite.play("dead")
		var fade := create_tween()
		fade.tween_interval(0.55)
		fade.tween_property(self, "modulate:a", 0.0, 0.5)
		fade.tween_callback(queue_free)
	else:
		mode = Mode.CHASE
		sprite.play("hurt")
		cooldown = 0.32
	# Keep knockback within the walkable ledge.
	var foot := global_position + Vector2(direction * 54, -12)
	var probe := PhysicsRayQueryParameters2D.create(foot, foot + Vector2.DOWN * 32, 1)
	if get_world_2d().direct_space_state.intersect_ray(probe).is_empty():
		velocity.x = 0

func _draw() -> void:
	if hp > 0 and hp < max_hp:
		draw_rect(Rect2(-25,-133,50,5),Color("171622"))
		draw_rect(Rect2(-24,-132,48.0*hp/max_hp,3),Color("ff7259"))
