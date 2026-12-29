extends Node2D

@onready var player := $Player
@onready var camera: Camera2D = $Camera2D
@onready var panorama: Sprite2D = $Sky/Panorama
@onready var start: Vector2 = player.position
@onready var checkpoint := start
@onready var width: float = $Terraces.get_used_rect().end.x * 96

var shake := 0.0
var freeze := 0.0

func _ready() -> void:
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
	if player.position.y > 728:
		var remaining: int = player.hp
		player.respawn(checkpoint)
		player.hp = remaining
		player.immunity = 1.0
		camera.position = _target()
		camera.reset_smoothing()
	elif player.is_on_floor():
		# Return to the center of a solid tile, away from its edges.
		var cell: Vector2i = $Terraces.local_to_map(player.position + Vector2.DOWN * 4)
		if $Terraces.get_cell_source_id(cell) != -1:
			checkpoint = $Terraces.map_to_local(cell) - Vector2(0, 48)
	camera.position = _target()

func _target() -> Vector2:
	return Vector2(clampf(player.position.x, 640, width - 640),
		clampf(player.position.y * 0.32 + 176, 244, 360))

func _process(delta: float) -> void:
	shake = maxf(0,shake - delta * 36)
	camera.offset = Vector2.from_angle(randf() * TAU) * shake
	panorama.position.y = 360 - camera.get_screen_center_position().y - 130
	var progress := (camera.get_screen_center_position().x - 640) / (width - 1280)
	panorama.position.x = -(panorama.texture.get_width() * panorama.scale.x - 1280) * clampf(progress, 0, 1)


func _set_frozen(active: bool) -> void:
	for fighter in get_tree().get_nodes_in_group("guards") + [player]:
		fighter.set_physics_process(not active)
		fighter.sprite.speed_scale = 0 if active else 1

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
