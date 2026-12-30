extends Node2D

@onready var player: NeilPlayer = $Neil
@onready var camera: Camera2D = $Camera2D
@onready var panorama: Sprite2D = $Sky/Panorama
@onready var start: Vector2 = player.position
@onready var checkpoint := start
@onready var width: float = $Terraces.get_used_rect().end.x * 96

@export var finisher_shake_duration := 0.3
var shake_remaining := 0.0
var shake := 0.0
var freeze := 0.0

func _ready() -> void:
	player.finishing_blow.connect(_heavy_impact)
	$PracticeDummy.impact.connect(_impact)
	for fighter in get_tree().get_nodes_in_group("guards") + [player]:
		fighter.impact.connect(_impact)

func _physics_process(delta: float) -> void:
	if freeze > 0:
		freeze -= delta
		if freeze <= 0:
			_set_frozen(false)
	if player.hp == 0 and player.death_time >= 1.5:
		get_tree().reload_current_scene()
		return
	player.position.x = clampf(player.position.x, 20, width - 20)
	var restart := Input.is_action_just_pressed("restart")
	if restart:
		get_tree().reload_current_scene()
		return
	if player.hp == 0:
		return
	if player.action == &"drown":
		if player.elapsed >= 0.83:
			player.respawn(checkpoint)
			player.immunity = 0.8
			camera.position = _target()
			camera.reset_smoothing()
		return
	if player.position.y >= $Water.position.y:
		player.submerge($Water.position.y)
		_splash()
	elif player.is_on_floor():
		var cell: Vector2i = $Terraces.local_to_map(player.position + Vector2.DOWN * 4)
		if $Terraces.get_cell_source_id(cell) != -1:
			checkpoint = $Terraces.map_to_local(cell) - Vector2(0,48)
	camera.position = _target()

func _splash() -> void:
	var spray := CPUParticles2D.new()
	spray.position = Vector2(player.position.x,$Water.position.y)
	spray.amount = 42
	spray.one_shot = true
	spray.explosiveness = 0.95
	spray.direction = Vector2.UP
	spray.spread = 64
	spray.initial_velocity_min = 75
	spray.initial_velocity_max = 365
	spray.gravity = Vector2(0,850)
	spray.lifetime = 0.85
	spray.color = Color("bbffff")
	spray.scale_amount_min = 1
	spray.scale_amount_max = 5
	spray.z_index = 4
	add_child(spray)
	spray.finished.connect(spray.queue_free)
	spray.emitting = true

func _target() -> Vector2:
	return Vector2(clampf(player.position.x, 640, width - 640),
		clampf(player.position.y * 0.32 + 176, 244, 360))

func _process(delta: float) -> void:
	shake_remaining = maxf(0,shake_remaining-delta)
	shake = maxf(0,shake - delta * 36)
	if shake_remaining > 0:
		shake = maxf(shake,5.0*shake_remaining/maxf(finisher_shake_duration,0.001))
	camera.offset = Vector2.from_angle(randf() * TAU) * shake
	panorama.position.y = 360 - camera.get_screen_center_position().y - 155
	var progress := (camera.get_screen_center_position().x - 640) / (width - 1280)
	panorama.position.x = -(panorama.texture.get_width() * 5 * panorama.scale.x - 1280) * clampf(progress, 0, 1)


func _set_frozen(active: bool) -> void:
	for fighter in get_tree().get_nodes_in_group("guards") + [player]:
		fighter.set_physics_process(not active)
		fighter.sprite.speed_scale = 0 if active else 1

func _heavy_impact() -> void:
	shake_remaining = finisher_shake_duration

func _impact(point: Vector2, direction: int) -> void:
	shake = 4.5
	freeze = 0.062
	_set_frozen(true)
	var sparks := CPUParticles2D.new()
	sparks.one_shot = true
	sparks.amount = 20
	sparks.lifetime = 0.32
	sparks.explosiveness = 1
	sparks.direction = Vector2(direction,-0.55)
	sparks.spread = 85
	sparks.initial_velocity_min = 85
	sparks.initial_velocity_max = 385
	sparks.gravity = Vector2(0,630)
	sparks.scale_amount_min = 2
	sparks.scale_amount_max = 5
	sparks.color_ramp = Gradient.new()
	sparks.color_ramp.colors = PackedColorArray([Color("fff9c0"), Color("ff7a2800")])
	sparks.position = point
	sparks.z_index = 2
	add_child(sparks)
	sparks.finished.connect(sparks.queue_free)
	sparks.emitting = true
