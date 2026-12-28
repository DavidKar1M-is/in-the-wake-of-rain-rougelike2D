extends CharacterBody2D

@export var speed := 420.0
@export var acceleration := 3100.0
@export var braking := 3900.0
@export var gravity := 1950.0
@export var jump_speed := 880.0
@export var coyote_time := 0.11
@export var jump_buffer := 0.14
@export var use_original_knight := false

@onready var sprite: AnimatedSprite2D = $Sprite
var grace := 0.0
var buffered := 0.0

func _ready() -> void:
	if use_original_knight:
		_load_knight()

func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("left", "right")
	var rate := acceleration if axis else braking
	velocity.x = move_toward(velocity.x, axis * speed, rate * delta)
	if axis:
		sprite.flip_h = axis < 0

	buffered = jump_buffer if Input.is_action_just_pressed("jump") else maxf(0, buffered - delta)
	grace = coyote_time if is_on_floor() else maxf(0, grace - delta)
	if buffered > 0 and grace > 0:
		velocity.y = -jump_speed
		buffered = 0
		grace = 0
	if not Input.is_action_pressed("jump") and velocity.y < -380:
		velocity.y = -380
	velocity.y = minf(velocity.y + gravity * delta, 1180)
	move_and_slide()
	if is_on_floor():
		sprite.play(&"run" if absf(velocity.x) > 12 else &"idle")
	else:
		sprite.play(&"jump" if velocity.y < 0 else &"fall")

func respawn(point: Vector2) -> void:
	global_position = point
	velocity = Vector2.ZERO
	grace = 0
	buffered = 0
	reset_physics_interpolation()

func _load_knight() -> void:
	const PATH := "res://assets/pixramen-valley-asset-pack-v2/dark-knight/spritesheets/1x/dark-knight-%s.png"
	var frames := SpriteFrames.new()
	for state in ["idle", "run", "jump", "fall"]:
		var path := PATH % ("falling" if state == "fall" else state)
		if not ResourceLoader.exists(path):
			push_warning("Missing optional Pixramen sheet: " + path)
			return
		var sheet := load(path) as Texture2D
		frames.add_animation(state)
		frames.set_animation_speed(state, 4 if state == "idle" else 14)
		frames.set_animation_loop(state, state != "jump")
		for i in range(sheet.get_width() / 64):
			var frame := AtlasTexture.new()
			frame.atlas = sheet
			frame.region = Rect2(i * 64, 0, 64, 64)
			frames.add_frame(state, frame)
	sprite.sprite_frames = frames
	sprite.scale = Vector2(5, 5)
	sprite.position = Vector2(0, -155)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
