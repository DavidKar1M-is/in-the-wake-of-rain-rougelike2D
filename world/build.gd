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
	for span in [[0,6,6],[8,5,3],[13,4,2],[17,5,3],[22,6,2],[26,5,2],[30,4,2],[34,5,5]]:
		for x in range(span[0], span[0]+span[2]):
			for y in range(span[1], 8):
				layer.set_cell(Vector2i(x,y), 0, Vector2i(0 if y == span[1] else 1,0))
	var scene := PackedScene.new()
	scene.pack(layer)
	ResourceSaver.save(scene, "res://world/terraces.tscn")
	layer.free()
	quit()
