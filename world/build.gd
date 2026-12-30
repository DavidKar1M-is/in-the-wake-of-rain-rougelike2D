extends SceneTree

# Rebuild with --headless --script world/build.gd after editing the spans below.
func _initialize() -> void:
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(96, 96)
	tiles.add_physics_layer()
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load("res://art/terrace.svg")
	atlas.texture_region_size = tiles.tile_size
	tiles.add_source(atlas, 0)
	for x in 2:
		var at := Vector2i(x, 0)
		atlas.create_tile(at)
		var data := atlas.get_tile_data(at, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-48,-48), Vector2(48,-48), Vector2(48,48), Vector2(-48,48)]))
	var layer := TileMapLayer.new()
	layer.name = "Terraces"
	layer.tile_set = tiles
	# Start column, height row, width.
	for span in [
		[0,6,7],[7,5,2],[9,4,4],[13,5,4],[17,4,5],[22,6,8],
		[32,6,10],[42,4,5],[47,3,7],[54,4,5],[59,6,8],
		[69,5,5],[76,5,3],[81,4,10],[91,6,9],
		[102,6,6],[108,5,5],[113,3,8],[121,4,7],[128,6,5],
		[135,6,8],[143,4,5],[148,3,5],[153,5,10]
	]:
		for x in range(span[0], span[0]+span[2]):
			for y in range(span[1], 8):
				layer.set_cell(Vector2i(x,y), 0, Vector2i(0 if y == span[1] else 1,0))
	var scene := PackedScene.new()
	scene.pack(layer)
	ResourceSaver.save(scene, "res://world/terraces.tscn")
	layer.free()
	quit()
