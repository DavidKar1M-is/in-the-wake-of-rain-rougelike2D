class_name NeilRig
extends Node2D

@export_range(0.0, 8.0) var scarf_swing := 4.5
@export_range(0.0, 4.0) var breath_height := 1.8
@export_group("Standalone roll preview")
@export_enum("roll_fast","roll_heavy","roll_shoulder") var preview_clip: String = "roll_fast"
@export_range(0,19,1) var preview_frame := 0
@export_range(0,60,1) var preview_fps := 12
@onready var hips: Sprite2D = $Pelvis
@onready var chest: Sprite2D = $Pelvis/Torso
@onready var head: Sprite2D = $Pelvis/Torso/Head
@onready var scarf: Sprite2D = $Pelvis/Torso/Scarf
@onready var coat: Sprite2D = $Pelvis/Coat
@onready var lining: Sprite2D = $Pelvis/CoatBack
@onready var thigh: Sprite2D = $Pelvis/NearThigh
@onready var shin: Sprite2D = $Pelvis/NearThigh/NearShin
@onready var boot: Sprite2D = $Pelvis/NearThigh/NearShin/NearBoot
@onready var back_thigh: Sprite2D = $Pelvis/FarThigh
@onready var back_shin: Sprite2D = $Pelvis/FarThigh/FarShin
@onready var back_boot: Sprite2D = $Pelvis/FarThigh/FarShin/FarBoot
@onready var arm: Sprite2D = $Pelvis/Torso/NearArm
@onready var elbow: Sprite2D = $Pelvis/Torso/NearArm/NearForearm
@onready var hand: Sprite2D = $Pelvis/Torso/NearArm/NearForearm/NearHand
@onready var back_arm: Sprite2D = $Pelvis/Torso/FarArm
@onready var back_elbow: Sprite2D = $Pelvis/Torso/FarArm/FarForearm
@onready var back_hand: Sprite2D = $Pelvis/Torso/FarArm/FarForearm/FarHand
@onready var sword: Node2D = $Pelvis/Torso/NearArm/NearForearm/NearHand/Sword
@onready var player := get_parent() as NeilPlayer
var rest: Dictionary[Sprite2D, Transform2D] = {}
var time := 0.0
var pose_index := 0

func _ready() -> void:
	for part: Node in find_children("*","Sprite2D",true,false):
		var piece := part as Sprite2D
		rest[piece] = piece.transform
	if get_tree().current_scene == self:
		var view := get_viewport_rect().size
		position = Vector2(view.x*0.5, view.y*0.82)
		scale = Vector2.ONE*view.y/320.0
		queue_redraw()

func _draw() -> void:
	if get_tree().current_scene == self:
		draw_line(Vector2(-225,0),Vector2(225,0),Color("94bdc6"),1.0,true)

func _physics_process(delta: float) -> void:
	if get_tree().current_scene == self:
		time += delta
		pose(preview_clip,(preview_frame+floori(time*preview_fps))%20)
		return
	if not player or not player.is_physics_processing():
		return
	var clock := player.sprite
	var clip := clock.animation
	time += delta
	scale.x = absf(scale.x) * (-1 if clock.flip_h else 1)
	modulate = Color.WHITE.lerp(Color(3,2.7,2.3),smoothstep(0.08,0.17,player.flash_time))
	modulate.a = clock.modulate.a
	var index := clock.frame
	if clip in NeilPlayer.ROLL_CLIPS:
		index = clampi(roundi(player.elapsed * 60) - 1,0,19)
	pose(clip,index,clock.frame_progress)

# Absolute angles measured from down. Compensate for each limb's painted rest angle.
func legs(a: float, b: float, c: float, d: float) -> void:
	thigh.rotation_degrees = a-19
	shin.rotation_degrees = b-6-thigh.rotation_degrees
	boot.rotation_degrees = 6-b+maxf(0,b-22)*0.7
	back_thigh.rotation_degrees = c+3
	back_shin.rotation_degrees = d+1-back_thigh.rotation_degrees
	back_boot.rotation_degrees = -1-d+maxf(0,d-22)*0.7

func arms(a: float, b: float, c: float, d: float) -> void:
	arm.rotation_degrees = a-21-chest.rotation_degrees
	elbow.rotation_degrees = b+6-arm.rotation_degrees-chest.rotation_degrees
	back_arm.rotation_degrees = c+9-chest.rotation_degrees
	back_elbow.rotation_degrees = d+15-back_arm.rotation_degrees-chest.rotation_degrees

func point(joint: Node2D, offset := Vector2.ZERO) -> Vector2:
	return to_local(joint.to_global(offset))

func ground(rolling := false) -> void:
	var floor_y := maxf(point(boot,Vector2(0,16)).y,point(back_boot,Vector2(0,14)).y)
	if rolling:
		for joint: Sprite2D in [boot,back_boot,arm,back_arm,elbow,back_elbow,hand,back_hand,shin,back_shin,hips]:
			floor_y = maxf(floor_y,point(joint).y+10)
		floor_y = maxf(floor_y,point(head,Vector2(0,-16)).y+17)
	hips.position.y += 1.0-floor_y

func pose(clip: StringName, index: int, fraction := 0.0) -> void:
	pose_index = index
	for piece: Sprite2D in rest:
		piece.transform = rest[piece]
	sword.hide()
	var sway := sin(time*5.0)
	scarf.rotation_degrees = sway*scarf_swing
	coat.rotation_degrees = sin(time*3.0)*1.8
	var phase := (index+fraction-1.0)*TAU/8
	match clip:
		&"roll_heavy", &"roll_fast", &"roll_shoulder":
			NeilRoll.apply(self,clip,index)
		&"idle":
			chest.position.y += sin(time*3)*breath_height
			head.rotation_degrees = sway*1.2
			arm.rotation_degrees = sway*2
		&"run", &"sneak", &"crouch":
			var low := clip != &"run"
			var weight := 1.0 if not player or player.sprinting else 0.68
			var step := cos(phase)*(19.0 if low else 38.0*weight)
			var lift := sin(phase)*(26.0 if low else 55.0*weight)
			var bend := 1.0 if low else 0.0
			if clip == &"crouch":
				bend = [0.3,0.7,1.0,1.0,0.6,0.2][mini(index,5)]
				step = 0
				lift = 0
			chest.rotation_degrees = 53*bend if low else 18*weight
			head.rotation_degrees = -0.72*chest.rotation_degrees
			legs(-step-9-51*bend+minf(0,lift), -step+13+50*bend-minf(0,lift),
				step-10-68*bend-maxf(0,lift),step+10+32*bend+maxf(0,lift))
			arms(20+step*1.2,-40+step*1.35-27*bend,15-step,-44-step*1.4-33*bend)
			coat.rotation_degrees += 30*weight
			lining.rotation_degrees = 53*weight
			coat.scale.y = 1.0-0.22*bend
			lining.scale.y = coat.scale.y
			scarf.rotation_degrees -= chest.rotation_degrees-20
			ground()
		&"jump", &"up_to_fall", &"fall", &"wall_off":
			var drop := clip == &"fall"
			chest.rotation_degrees = -14 if clip == &"wall_off" else 15
			legs(16,64,-39,7) if drop else legs(24,78,-83,18)
			arms(64,30,-70,-99) if drop else arms(62,21,-60,-124)
			coat.rotation_degrees = 52 if drop else 24
			lining.rotation_degrees = coat.rotation_degrees
			scarf.rotation_degrees += 23 if drop else -16
			hips.position.y += 9 + sin(phase)*5
		&"brake", &"dash":
			var push := -1.0 if clip == &"brake" else 1.0
			chest.rotation_degrees = push*(42-2*index)
			head.rotation_degrees = -chest.rotation_degrees*0.65
			legs(44,58,-67,-12)
			arms(69*push,44*push,-33,-73)
			coat.rotation_degrees = 35*push
			lining.rotation_degrees = 53*push
			ground()
		&"edge_grab", &"edge_idle", &"ladder_grab", &"wall_slide":
			var climb := clip == &"ladder_grab"
			var reach := (cos(phase)*39 if climb else sin(phase)*4)
			legs(-48-reach,27+reach*0.3,-30+reach,16)
			arms(-47+reach,-125+reach,-38-reach,-135-reach)
			head.rotation_degrees = -18
			coat.rotation_degrees = -8
			if clip in [&"edge_grab",&"edge_idle"]:
				hips.position.y += -85/scale.y - point(hand).y
				hips.position.x += 24/absf(scale.x) - point(hand).x
		&"attack", &"dash_attack", &"parry", &"recovery":
			_blade(clip,index)
		&"hurt", &"death", &"get_up", &"drown":
			var weight := smoothstep(0,8,index+fraction)
			if clip == &"get_up":
				weight = 1.0-smoothstep(0,5,index)
			hips.rotation_degrees = -88*weight
			chest.rotation_degrees = -24+27*weight
			head.rotation_degrees = -18+30*weight
			legs(13,45,-43,-4)
			arms(25,-34,-38,-100)
			if clip == &"drown":
				hips.rotation_degrees = -18+10*sway
				arms(-95+22*sway,-150,-144,-175+32*sway)
			else:
				ground(true)

func _blade(clip: StringName, frame: int) -> void:
	var angle: float
	if clip == &"parry":
		angle = [-35,-58,-78,-84,-86,-84,-80,-69,-50,-31][frame]
	elif clip == &"dash_attack":
		angle = [-142,-118,-59,-17,-3,0,3,11,28,39][frame]
	elif clip == &"recovery":
		angle = [-111,-125,-145,-166,-187][frame]
	else:
		angle = [-132,-116,-78,-22,17,35,41,22,-13,-70,-111,-123][frame]
	var extension := clampf(1-absf(angle)/118,0,1)
	chest.rotation_degrees = 8+18*extension
	head.rotation_degrees = -chest.rotation_degrees*0.7
	legs(26,54,-55,5)
	arms(-27-54*extension,angle*0.55-80,-22-40*extension,angle*0.55-92)
	sword.show()
	sword.z_as_relative = false
	sword.z_index = 0 if angle < -85 else 1
	sword.rotation_degrees = angle - (arm.rotation_degrees+elbow.rotation_degrees+chest.rotation_degrees)
	# Two-link inverse kinematics keeps the second glove on the pommel.
	var grip := point(sword,Vector2(-14,0))-point(back_arm)
	var upper := back_elbow.position.length()
	var lower := back_hand.position.length()+7.0
	var distance := clampf(grip.length(),absf(upper-lower)+0.01,upper+lower-0.01)
	var opening := acos(clampf((upper*upper+distance*distance-lower*lower)/(2*upper*distance),-1,1))
	back_arm.rotation = grip.angle()+opening-back_elbow.position.angle()-chest.rotation
	back_elbow.rotation = (point(sword,Vector2(-14,0))-point(back_elbow)).angle()-back_hand.position.angle()-back_arm.rotation-chest.rotation
	ground()
