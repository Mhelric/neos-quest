extends SceneTree
## Builds resources/tilesets/r0_overworld.tres from the R0 vibe-test
## placeholder atlas assets/r0_placeholder/overworld_16.png (16 px tiles).
## Layout (made by art_raw/scripts/build_r0_placeholders.py):
##
##   row 0       grass variants (4 = yellow flowers, 5 = white flowers)
##   rows 1-2    dirt corner tiles, index = TL | TR<<1 | BL<<2 | BR<<3
##   rows 3-4    water corner tiles, same indexing
##   row 5       open water, 4 animation frames (cols 0-3)
##   rows 6-8    cliff plateau top (3x3), rows 9-10 cliff face (2 rows x 3)
##
##   godot --headless --path . -s res://scripts/tools/build_r0_tileset.gd

const TEXTURE: String = "res://assets/r0_placeholder/overworld_16.png"
const OUT: String = "res://resources/tilesets/r0_overworld.tres"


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

	for x: int in 8:
		_add(src, Vector2i(x, 0), "grass")
	for i: int in 16:
		var corners: int = _bits(i)
		_add(src, Vector2i(i % 8, 1 + i / 8), "dirt" if corners >= 2 else "grass")
		_add(src, Vector2i(i % 8, 3 + i / 8), "water" if corners >= 3 else "grass")
	src.create_tile(Vector2i(0, 5))
	src.set_tile_animation_columns(Vector2i(0, 5), 4)
	src.set_tile_animation_frames_count(Vector2i(0, 5), 4)
	for f: int in 4:
		src.set_tile_animation_frame_duration(Vector2i(0, 5), f, 0.3)
	src.get_tile_data(Vector2i(0, 5), 0).set_custom_data("ground", "water")
	for r: int in 3:
		for c: int in 3:
			_add(src, Vector2i(c, 6 + r), "grass")
	for r: int in 2:
		for c: int in 3:
			_add(src, Vector2i(c, 9 + r), "stone")

	var err: Error = ResourceSaver.save(ts, OUT)
	print("saved ", OUT, " -> ", error_string(err))
	quit(0 if err == OK else 1)


func _add(src: TileSetAtlasSource, coords: Vector2i, ground: String) -> void:
	src.create_tile(coords)
	src.get_tile_data(coords, 0).set_custom_data("ground", ground)


func _bits(i: int) -> int:
	return (i & 1) + ((i >> 1) & 1) + ((i >> 2) & 1) + ((i >> 3) & 1)
