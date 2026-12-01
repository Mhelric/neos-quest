class_name TileAnimations
extends RefCounted
## Runtime tile animation from data/animated_tiles.json (RT-WLD-06). Single
## tiles become animated TileSet tiles; multi-tile blocks (waterfalls, splashes,
## foam aprons) become looping SpriteFrames.

const PATH: String = "res://data/animated_tiles.json"

static var _entries: Array = []


static func entries() -> Array:
	if _entries.is_empty():
		_entries = SpriteSheetLoader.load_json(PATH).get("tiles", [])
	return _entries


static func entry(entry_name: String) -> Dictionary:
	for e: Dictionary in entries():
		if String(e.get("name", "")) == entry_name:
			return e
	return {}


## A TileSetAtlasSource for `texture` with every cell created. Cells listed in
## the table for `atlas_key` are animated; frames run left to right.
static func make_source(texture: Texture2D, atlas_key: String) -> TileSetAtlasSource:
	var src := TileSetAtlasSource.new()
	src.texture = texture
	src.texture_region_size = Vector2i(16, 16)
	var taken: Dictionary = {}
	for e: Dictionary in entries():
		var block: Array = e.get("block", [1, 1])
		if String(e.get("atlas", "")) != atlas_key or int(block[0]) != 1 or int(block[1]) != 1:
			continue
		var start := Vector2i(int(e["start"][0]), int(e["start"][1]))
		var count: int = int(e["frames"])
		src.create_tile(start)
		src.set_tile_animation_columns(start, count)
		src.set_tile_animation_frames_count(start, count)
		for i: int in count:
			src.set_tile_animation_frame_duration(start, i, 1.0 / float(e["fps"]))
			taken[start + Vector2i(i, 0)] = true
	var grid: Vector2i = Vector2i(texture.get_size()) / 16
	for y: int in grid.y:
		for x: int in grid.x:
			var c := Vector2i(x, y)
			if not taken.has(c):
				src.create_tile(c)
	return src


## Looping frames (animation &"default") for a block entry.
static func block_frames(entry_name: String) -> SpriteFrames:
	var e: Dictionary = entry(entry_name)
	if e.is_empty():
		push_error("TileAnimations: no entry '%s'" % entry_name)
		return null
	var tex: Texture2D = load(String(e["sheet"])) as Texture2D
	var size := Vector2(int(e["block"][0]) * 16, int(e["block"][1]) * 16)
	var origin := Vector2(int(e["start"][0]) * 16, int(e["start"][1]) * 16)
	var sf := SpriteFrames.new()
	sf.set_animation_speed(&"default", float(e["fps"]))
	sf.set_animation_loop(&"default", bool(e.get("loop", true)))
	for i: int in int(e["frames"]):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(origin + Vector2(i * size.x, 0), size)
		sf.add_frame(&"default", at)
	return sf
