extends CharacterBody2D

signal impact(point: Vector2, direction: int)
signal died

@export var max_hp := 5
@onready var hp := max_hp
@onready var sprite: AnimatedSprite2D = $Sprite
var facing := 1
var stun := 0.0
var immunity := 0.0
var struck := {}
var hitbox := Rect2()

func _ready() -> void:
	sprite.material = ShaderMaterial.new()
	sprite.material.shader = preload("res://combat/flash.gdshader")

func tick_status(delta: float) -> void:
	stun = maxf(stun - delta, 0)
	immunity = maxf(immunity - delta, 0)
	sprite.material.set_shader_parameter("flash", smoothstep(0.08, 0.17, stun))
	hitbox = Rect2()

func face(direction: float) -> void:
	if direction:
		facing = int(signf(direction))
		sprite.flip_h = facing < 0

func strike(group: StringName, reach: float, top: float, height: float) -> void:
	hitbox = Rect2(global_position + Vector2(0 if facing > 0 else -reach, -top), Vector2(reach, height))
	for target in get_tree().get_nodes_in_group(group):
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
			target.take_hit(facing)

func take_hit(direction: int) -> void:
	if hp <= 0 or immunity > 0:
		return
	hp -= 1
	stun = 0.2
	immunity = 0.34 if is_in_group("hero") else 0.24
	velocity = Vector2(direction * 275, -205)
	hitbox = Rect2()
	sprite.material.set_shader_parameter("flash", 1.0)
	impact.emit(global_position + Vector2(0,-56), direction)
	if hp == 0:
		died.emit()

func recover_motion(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, 1150 * delta)
	velocity.y = minf(velocity.y + 1950 * delta, 1180)
	move_and_slide()
