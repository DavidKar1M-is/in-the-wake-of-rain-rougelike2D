extends AnimatedSprite2D

# Contact is measured at the sole (not the sword tip or the sheet boundary).
const RUN_PIVOTS := [355, 368, 369, 365, 361, 368, 366, 364]
const BLADE_PIVOTS := [444, 446, 447, 448, 449, 447, 443, 444]
const MOVE_PIVOTS := [355, 353, 348, 353, 353, 346, 355, 356, 356, 351, 353, 348, 353, 347, 353, 354]
@export var sole_overlap := 2.0
@export var breath_pixels := 3.2
var breath_time := 0.0
var sole_x := 0.0
var base_y := 0.0
var grounded_pose := false

func _physics_process(_delta: float) -> void:
	_match_ground()

func _match_ground() -> void:
	var body := get_parent() as CharacterBody2D
	position.y = base_y
	if not grounded_pose or not body.is_on_floor() or not is_inside_tree():
		return
	# The contact boot may be well outside the narrow movement collider.
	var foot := body.global_position + Vector2(-sole_x if flip_h else sole_x, 0)
	var ray := PhysicsRayQueryParameters2D.create(foot - Vector2(0, 7), foot + Vector2(0, 7), 1)
	var result := get_world_2d().direct_space_state.intersect_ray(ray)
	if not result.is_empty():
		position.y += result.position.y - foot.y


func _ready() -> void:
	frame_changed.connect(_align)
	animation_changed.connect(_align)
	_align()

func _process(delta: float) -> void:
	if not material:
		return
	if animation == &"idle":
		breath_time += delta * speed_scale
	else:
		breath_time = 0.0
	material.set_shader_parameter("breath", sin(breath_time * 3.0) * breath_pixels)
	material.set_shader_parameter("blink", animation == &"idle" and frame == 4)

func _align() -> void:
	if not sprite_frames or frame >= sprite_frames.get_frame_count(animation):
		return
	var item := sprite_frames.get_frame_texture(animation, frame) as AtlasTexture
	if not item:
		return
	var pivot := 369.0
	sole_x = -6.0
	var ratio := 0.36
	var origin := item.region.position
	match item.atlas.resource_path.get_file():
		# Ground contact passes from boot to forearm to shoulder and back to boot.
		"roll_tuck.png":
			# Each fourth pose shares this sheet at higher resolution.
			pivot = 650
			sole_x = 12
			ratio = 0.151
		"roll_fast.png":
			pivot = 450
			sole_x = [-24, 9, -54, 14, 0, -6, -10, -23][frame]
			ratio = 0.289
		"roll_heavy.png":
			pivot = 450
			sole_x = [-34, 9, 18, 6, 4, -3, -6, -28][frame]
			ratio = 0.294
		"roll_shoulder.png":
			pivot = 450
			sole_x = [-24, 4, 26, -4, 4, -8, 3, -27][frame]
			ratio = 0.281
		"neil_blade.png":
			var index := roundi(origin.x / 444) + (4 if origin.y > 0 else 0)
			pivot = BLADE_PIVOTS[index]
			sole_x = [-8, -22, -26, -27, -27, -23, -24, -12][index]
			ratio = 0.325
		"neil_low.png":
			pivot = 420
			var index := roundi(origin.x / 444) + (4 if origin.y > 0 else 0)
			sole_x = [12, -14, 5, 4, -14, -11, 10, 9][index]
			ratio = 0.247
		"neil_moves.png":
			var index := roundi(origin.x / 315) + 4 * roundi(origin.y / 315)
			pivot = MOVE_PIVOTS[index]
			sole_x = [-20, -18, 6, 5, -3, 11, -10, -5, 7, -23, -26, -16, -11, -16, -44, 23][index]
			ratio = 0.365
		"neil.png":
			if animation == &"run":
				pivot = RUN_PIVOTS[frame]
				sole_x = [-46, -7, -10, -44, -43, -7, -10, -47][frame]
			elif animation == &"dash" and origin.y > 0:
				pivot = RUN_PIVOTS[roundi(origin.x / 362)]
				sole_x = [-46, -7, -10, -44][roundi(origin.x / 362)]
	scale = Vector2.ONE * ratio
	base_y = (item.get_height() * 0.5 - pivot) * ratio
	grounded_pose = false
	if animation not in [&"edge_idle", &"edge_grab", &"wall_off", &"jump", &"fall", &"up_to_fall", &"wall_slide", &"ladder_grab", &"drown"]:
		grounded_pose = true
		base_y += sole_overlap
	_match_ground()
