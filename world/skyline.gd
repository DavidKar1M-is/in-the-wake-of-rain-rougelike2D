class_name CanalSkyline
extends RefCounted

# Upper outlines on the three 1280 x 219 proofs of the original valley paintings.
# Keep the tower tips with the mountains, and the painted moon outside the mask.
const RIDGES := [
	[0,95, 47,104, 78,92, 111,107, 135,97, 173,111, 215,103, 244,111, 279,97,
	301,106, 347,100, 380,85, 410,75, 430,84, 444,78, 497,93, 527,82,
	561,65, 594,79, 618,72, 649,84, 676,85, 696,69, 703,45, 710,68, 720,68,
	742,72, 764,78, 806,87, 838,84, 874,94, 926,75, 968,95, 1003,98,
	1030,95, 1066,81, 1113,90, 1164,56, 1210,89, 1252,80, 1280,96],
	[0,96, 30,106, 45,102, 74,110, 121,97, 144,106, 178,91, 214,102,
	246,98, 265,102, 295,95, 311,100, 334,92, 366,105, 391,97, 436,112,
	470,102, 500,113, 535,98, 563,107, 588,103, 623,89, 666,69, 704,89,
	721,82, 745,87, 777,63, 818,88, 860,85, 901,95, 950,102, 992,99,
	1023,89, 1061,94, 1096,104, 1144,93, 1188,83, 1221,64, 1264,86, 1280,90],
	[0,90, 29,81, 68,60, 99,44, 116,52, 133,44, 159,60, 182,61, 211,79,
	240,70, 273,59, 296,67, 343,41, 388,59, 423,69, 490,69, 522,97,
	557,102, 601,96, 676,119, 723,105, 772,80, 816,95, 867,76, 903,88,
	932,64, 941,48, 955,69, 977,57, 990,35, 1000,56, 1036,46, 1062,45,
	1087,73, 1116,86, 1150,98, 1165,90, 1216,104, 1280,90]
]
const SOURCE_WIDTH := 3620.0
const SOURCE_HEIGHT := 620.0
const PROOF_SCALE := SOURCE_WIDTH / 1280.0
const BANK_Y := 445.0
const FADE := 37.0

static func outline(index: int) -> Gradient:
	var points: Array = RIDGES[index]
	var curve := Gradient.new()
	curve.remove_point(1)
	curve.set_color(0, Color(points[1]*PROOF_SCALE/SOURCE_HEIGHT,0,0))
	for i in range(2,points.size(),2):
		curve.add_point(points[i]/1280.0, Color(points[i+1]*PROOF_SCALE/SOURCE_HEIGHT,0,0))
	return curve

static func material_for(curve: Gradient, palette: ShaderMaterial) -> ShaderMaterial:
	var material := palette.duplicate() as ShaderMaterial
	var line := GradientTexture1D.new()
	line.width = 1280
	line.use_hdr = true
	line.gradient = curve
	material.set_shader_parameter("is_valley",true)
	material.set_shader_parameter("ridge",line)
	material.set_shader_parameter("bank_y",BANK_Y)
	material.set_shader_parameter("edge_fade",FADE)
	return material
