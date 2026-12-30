extends CharacterBody2D

signal impact(point: Vector2, direction: int)
signal died
signal finishing_blow

@export var max_hp := 5
@onready var hp := max_hp
@onready var sprite: AnimatedSprite2D = $Sprite
var facing := 1
var stun := 0.0
var flash_time := 0.0
@export var super_armor := false
var immunity := 0.0
var struck := {}
var hitbox := Rect2()

func _ready() -> void:
	sprite.material = ShaderMaterial.new()
	sprite.material.shader = preload("res://combat/flash.gdshader")
	sprite.material.set_shader_parameter("white_scarf",is_in_group("hero"))

func tick_status(delta: float) -> void:
	stun = maxf(stun - delta, 0)
	flash_time = maxf(flash_time - delta, 0)
	immunity = maxf(immunity - delta, 0)
	sprite.material.set_shader_parameter("flash", smoothstep(0.08, 0.17, flash_time))
	hitbox = Rect2()

func face(direction: float) -> void:
	if direction:
		facing = int(signf(direction))
		sprite.flip_h = facing < 0

func strike(group: StringName, reach: float, top: float, height: float, finisher: bool = false) -> void:
	hitbox = Rect2(global_position + Vector2(0 if facing > 0 else -reach, -top), Vector2(reach, height))
	var targets := get_tree().get_nodes_in_group(group)
	if group == &"guards":
		targets.append_array(get_tree().get_nodes_in_group("practice"))
	for target in targets:
		if target.hp <= 0 or struck.has(target) or (target.global_position.x - global_position.x) * facing < 0:
			continue
		var body: CollisionShape2D = target.get_node("Body")
		var bounds: Rect2 = body.shape.get_rect()
		bounds.position += body.global_position
		if hitbox.intersects(bounds):
			var source := global_position - Vector2(0,top-height/2)
			var query := PhysicsRayQueryParameters2D.create(source, bounds.get_center(), 1)
			if not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
				continue
			struck[target] = true
			if target is NeilPlayer and target.try_parry(facing):
				on_parried()
				return
			target.take_hit(facing, finisher)

func on_parried() -> void:
	pass

func vulnerable() -> bool:
	return false

func take_hit(direction: int, finisher: bool = false) -> void:
	if hp <= 0 or immunity > 0:
		return
	var exposed := vulnerable()
	hp = maxi(0, hp - (2 if exposed else 1))
	flash_time = 0.2
	if (not super_armor and not exposed) or hp == 0:
		stun = 0.2
		velocity = Vector2(direction * (390 if finisher else 275), -205)
		hitbox = Rect2()
	immunity = 0.34 if is_in_group("hero") else (0.0 if exposed else 0.24)
	sprite.material.set_shader_parameter("flash", 1.0)
	impact.emit(global_position + Vector2(0,-56), direction)
	if finisher:
		finishing_blow.emit()
	if hp == 0:
		died.emit()

func recover_motion(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, 1150 * delta)
	velocity.y = minf(velocity.y + 1950 * delta, 1180)
	move_and_slide()
