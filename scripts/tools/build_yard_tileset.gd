extends SceneTree
## Builds resources/tilesets/arthurs_yard.tres from arthurs_yard_tileset_32x32.png
## (layout in docs/phase1_assets_manifest.md section 3). Run it again after the
## tileset art changes:
##
##   godot --headless --path . -s res://scripts/tools/build_yard_tileset.gd
##
## Every tile gets a `ground` custom data value (footstep dust); the water
## tile (0,3) is a 4-frame animation at 4 FPS.

const TEXTURE: String = "res://assets/tilesets/arthurs_yard_tileset_32x32.png"
const OUT: String = "res://resources/tilesets/arthurs_yard.tres"


func _initialize() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(32, 32)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "ground")
	ts.set_custom_data_layer_type(0, TYPE_STRING)

	var src := TileSetAtlasSource.new()
	src.texture = load(TEXTURE) as Texture2D
	src.texture_region_size = Vector2i(32, 32)
	ts.add_source(src, 0)

	# Meadow grass 3x3, dirt island 3x3, cliff plateau 3x3, lotus pond 3x3.
	for y: int in 3:
		for x: int in 12:
			var ground: String = "grass"
			if x >= 3 and x <= 5:
				ground = "dirt"
			elif x >= 6 and x <= 8:
				ground = "grass"  # plateau top (the cliff itself is blocked)
			elif x >= 9:
				ground = "grass"  # pond rim (the water itself is blocked)
			_add(src, Vector2i(x, y), ground)
	# Animated water (cols 0-3 of row 3 are its frames).
	src.create_tile(Vector2i(0, 3))
	src.set_tile_animation_columns(Vector2i(0, 3), 4)
	src.set_tile_animation_frames_count(Vector2i(0, 3), 4)
	for f: int in 4:
		src.set_tile_animation_frame_duration(Vector2i(0, 3), f, 0.25)
	src.get_tile_data(Vector2i(0, 3), 0).set_custom_data("ground", "water")
	# Roads, connectors and the plain dirt filler.
	for x: int in range(4, 9):
		_add(src, Vector2i(x, 3), "dirt")

	var err: Error = ResourceSaver.save(ts, OUT)
	print("saved ", OUT, " -> ", error_string(err))
	quit(0 if err == OK else 1)


func _add(src: TileSetAtlasSource, coords: Vector2i, ground: String) -> void:
	src.create_tile(coords)
	src.get_tile_data(coords, 0).set_custom_data("ground", ground)
