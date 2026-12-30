class_name NeilRoll
extends RefCounted

# One distinct pose per physics tick at 60 Hz. All clips last exactly 1/3 s.
# Rotation around the hips, in degrees. A slower exit gives the heavy roll its weight.
const FAST := [0, 4, 10, 18, 32, 55, 83, 113, 144, 176, 208, 240, 272, 299, 320, 336, 347, 354, 358, 360]
const HEAVY := [0, 2, 7, 16, 34, 61, 94, 129, 165, 201, 236, 268, 295, 315, 330, 340, 347, 353, 357, 360]
const SHOULDER := [0, 3, 8, 16, 29, 46, 68, 94, 123, 154, 186, 219, 250, 279, 305, 326, 341, 351, 357, 360]

static func apply(rig: NeilRig, clip: StringName, index: int) -> void:
	var heavy := clip == &"roll_heavy"
	var shoulder := clip == &"roll_shoulder"
	var angles: Array = HEAVY if heavy else (SHOULDER if shoulder else FAST)
	var t := float(index)
	var gather := smoothstep(0.0, 6.0, t)
	var open := smoothstep(12.0, 19.0 if heavy else 17.5, t)
	var tuck := gather * (1.0 - open)
	var chin := smoothstep(1.0, 7.0, t) * (1.0 - smoothstep(12.0, 18.0, t))
	var push := sin(PI * smoothstep(0.0, 7.0, t))
	var land := sin(PI * smoothstep(12.0, 19.0, t))
	var reach := sin(PI * smoothstep(1.0, 10.0, t))
	rig.hips.rotation_degrees = angles[index]
	rig.chest.rotation_degrees = (60.0 if shoulder else 53.0) * tuck + 27.0 * push + 22.0 * land
	rig.head.rotation_degrees = 62.0 * chin
	rig.head.position += Vector2(7.0, 15.0) * chin
	rig.legs(19 - 139*tuck - 34*push - 40*land, 6 + 13*tuck + 46*push + (70 if heavy else 42)*land,
			-3 - 96*tuck - 51*push - 56*land, -1 + 39*tuck + 26*push + 28*land)
	rig.arms(21 - 74*tuck - (58 if shoulder else 90)*reach - 42*land, -6 - 117*tuck - 24*reach - 53*land,
			-9 - 13*tuck - (78 if shoulder else 45)*reach + 28*land, -15 - 89*tuck - 22*reach - 40*land)
	rig.coat.rotation_degrees = -37*tuck + 15*push
	rig.lining.rotation_degrees = -13*tuck
	rig.coat.scale.y = 1.0 - 0.58*tuck - 0.22*(land+push)
	rig.lining.scale.y = rig.coat.scale.y
	rig.coat.scale.x = 1.0 - 0.68*tuck
	rig.lining.scale.x = 1.0 - 0.52*tuck
	rig.scarf.rotation_degrees = -34*tuck + 14*land
	rig.scarf.scale.x = 1.0 - 0.50*tuck
	rig.ground(true)
	# Keep loose cloth trailing behind the back when the hips touch down.
	var contact := smoothstep(8.0,12.0,t) * (1.0-smoothstep(14.0,17.0,t))
	rig.coat.rotation_degrees += 83*contact
	rig.lining.rotation_degrees += 110*contact
	rig.scarf.rotation_degrees += 74*contact
	rig.scarf.scale.x *= 1.0 - 0.30*contact
	for cloth: Sprite2D in [rig.coat,rig.lining,rig.scarf]:
		var anchor := rig.point(cloth)
		var hem := 0.0
		for corner: Vector2 in [cloth.offset,cloth.offset+Vector2(0,cloth.texture.get_height()),
				cloth.offset+cloth.texture.get_size(),cloth.offset+Vector2(cloth.texture.get_width(),0)]:
			hem = maxf(hem,rig.point(cloth,corner).y-anchor.y)
		if hem>0.0 and anchor.y+hem>2.0:
			cloth.scale *= clampf((2.0-anchor.y)/hem,0.07,1.0)
	# Centre the compact pose on the movement collider as contact shifts to the back.
	rig.hips.position.x -= (Vector2(19, -19).rotated(rig.hips.rotation)).x * tuck
