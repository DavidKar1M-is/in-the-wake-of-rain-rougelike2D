extends Node2D

@export_file("*.tscn") var destination := "res://world/canal.tscn"
@export_range(8,48) var threshold := 22
@export var fade_seconds := 0.34
@onready var player: NeilPlayer = get_tree().get_first_node_in_group("hero")
@onready var fade: ColorRect = $Transition/Fade

func _physics_process(_delta: float) -> void:
	var distance := player.global_position-global_position
	if player.hp > 0 and player.is_on_floor() and absf(distance.x) <= threshold and absf(distance.y)<16:
		set_physics_process(false)
		player.set_physics_process(false)
		(player.get_node("Footsteps") as AudioStreamPlayer).stop()
		var tween := create_tween()
		tween.tween_property(fade,"color:a",1.0,fade_seconds)
		await tween.finished
		_cross(get_tree(),destination,player.hp)

# Static continuation survives removal of the entrance scene.
static func _cross(tree: SceneTree, path: String, remaining: int) -> void:
	var result := tree.change_scene_to_file(path)
	if result != OK:
		push_error("Could not load " + path)
		tree.reload_current_scene()
		return
	await tree.scene_changed
	var neil: NeilPlayer = tree.current_scene.get_node("Neil")
	neil.hp = mini(remaining,neil.max_hp)
