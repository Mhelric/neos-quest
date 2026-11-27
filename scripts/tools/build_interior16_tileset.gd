extends SceneTree
## Builds resources/tilesets/interior_16.tres from the 16 px Dawnhearth
## interior atlas assets/tilesets/interior_16px/interior_tileset_16px.png
## (12 x 4 tiles, regions in assets/tilesets/interior_16px/manifest.json):
##
##   cols 0-2, rows 0-2   honey-oak floor (3x3 repeat)        ground = wood
##   cols 3-8, rows 0-1   north wall bays: plain, braced, window (2x2 each)
##   cols 3-5 / 6-8, row 2  chimney shaft / roof connector
##   cols 9-11, rows 0-2  cobblestone hearth pad (3x3)        ground = stone
##   row 3                cutaway borders NW N NE W E SW S SE, door jambs L R,
##                        void, hearth fill (11, 3)
##
##   godot --headless --path . -s res://scripts/tools/build_interior16_tileset.gd

const TEXTURE: String = "res://assets/tilesets/interior_16px/interior_tileset_16px.png"
const OUT: String = "res://resources/tilesets/interior_16.tres"


func _initialize() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "ground")
	ts.set_custom_data_layer_type(0, TYPE_STRING)

	var src := TileSetAtlasSource.new()
	src.texture = load(TEXTURE) as Texture2D
	src.texture_region_size = Vector2i(16, 16)
	ts.add_source(src, 0)

	for y: int in 4:
		for x: int in 12:
			var coords := Vector2i(x, y)
			src.create_tile(coords)
			var ground: String = ""
			if x <= 2 and y <= 2:
				ground = "wood"
			elif (x >= 9 and y <= 2) or coords == Vector2i(11, 3):
				ground = "stone"
			src.get_tile_data(coords, 0).set_custom_data("ground", ground)

	var err: Error = ResourceSaver.save(ts, OUT)
	print("saved ", OUT, " -> ", error_string(err))
	quit(0 if err == OK else 1)
