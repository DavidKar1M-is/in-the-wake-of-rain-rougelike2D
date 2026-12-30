extends AudioStreamPlayer

signal step(clip: StringName, contact: int)
const SAMPLES: Array[AudioStream] = [
	preload("res://audio/wet_step_1.wav"), preload("res://audio/wet_step_2.wav"),
	preload("res://audio/wet_step_3.wav"), preload("res://audio/wet_step_4.wav")
]
@export var run_db := -5.0
@export var walk_db := -10.0
@export var sneak_db := -16.0
@onready var player: NeilPlayer = get_parent()
var last_frame := -1
var last_clip: StringName
var sample_number := 0

func _physics_process(_delta: float) -> void:
	var clip := player.sprite.animation
	var frame := player.sprite.frame
	if last_clip == clip and last_frame == frame:
		return
	last_frame = frame
	last_clip = clip
	if not player.is_on_floor() or absf(player.velocity.x) < 6 or not player.is_physics_processing():
		return
	var low := clip == &"sneak"
	if low:
		if frame not in [0, 4]:
			return
	elif clip != &"run" or frame not in [1, 5]:
		return
	var fast := absf(player.velocity.x) > player.walk_speed + 20
	volume_db = sneak_db if low else (run_db if fast else walk_db)
	pitch_scale = (0.93 if low else (1.07 if fast else 1.0)) + (0.024 if frame >= 4 else -0.024)
	stream = SAMPLES[sample_number]
	sample_number = (sample_number + 1) % SAMPLES.size()
	play()
	step.emit(clip, frame)
