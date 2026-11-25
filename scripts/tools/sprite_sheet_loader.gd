class_name SpriteSheetLoader
extends RefCounted
## Builds `SpriteFrames` from the standard grid sheets described in
## `docs/phase1_assets_manifest.md`, so no animation data lives in `.tscn`.
##
## Directional sheets have 3 rows: 0 = down, 1 = up, 2 = right. Left is the
## right row drawn with `flip_h`. Each animation becomes `<name>_<dir>`,
## e.g. `walk_down`, `walk_up`, `walk_right`.
##
## Config JSON format (see `data/neo_animations.json`):
## {
##   "cell_size": [64, 64],
##   "directions": ["down", "up", "right"],
##   "animations": [
##     {"name": "walk", "sheet": "res://...png", "cols": 8, "fps": 10, "loop": true},
##     {"name": "block", "sheet": "res://...png", "cols": 2, "frames": [0], "fps": 1, "loop": true}
##   ]
## }

const DEFAULT_DIRECTIONS: PackedStringArray = ["down", "up", "right"]

static var _cache: Dictionary[String, SpriteFrames] = {}


## Loads (and caches) a directional `SpriteFrames` from a JSON config.
static func build_directional(config_path: String) -> SpriteFrames:
	if _cache.has(config_path):
		return _cache[config_path]
	var config: Dictionary = load_json(config_path)
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var cell: Vector2i = _vec2i(config.get("cell_size", [64, 64]))
	var directions: PackedStringArray = PackedStringArray(config.get("directions", DEFAULT_DIRECTIONS))
	for anim: Dictionary in config.get("animations", []):
		var texture: Texture2D = load(anim["sheet"]) as Texture2D
		if texture == null:
			push_error("SpriteSheetLoader: missing sheet %s" % anim["sheet"])
			continue
		var indices: Array = anim.get("frames", [])
		var anim_dirs: PackedStringArray = PackedStringArray(anim.get("directions", directions))
		for row: int in anim_dirs.size():
			add_grid_animation(frames, StringName("%s_%s" % [anim["name"], anim_dirs[row]]), texture,
				cell, int(anim["cols"]), row, float(anim.get("fps", 10.0)), bool(anim.get("loop", true)), indices)
	_cache[config_path] = frames
	return frames


## Adds one animation taken from a single row of a grid sheet.
## `frame_indices` picks specific columns; empty means all `cols` in order.
static func add_grid_animation(frames: SpriteFrames, anim_name: StringName, texture: Texture2D,
		cell: Vector2i, cols: int, row: int = 0, fps: float = 10.0, loop: bool = true,
		frame_indices: Array = []) -> void:
	if frames.has_animation(anim_name):
		frames.remove_animation(anim_name)
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)
	var columns: Array = frame_indices if not frame_indices.is_empty() else range(cols)
	for c: Variant in columns:
		var col: int = int(c)
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(col * cell.x, row * cell.y, cell.x, cell.y)
		frames.add_frame(anim_name, atlas)


static func load_json(path: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("SpriteSheetLoader: cannot read %s" % path)
		return {}
	var data: Variant = JSON.parse_string(text)
	if data is Dictionary:
		return data
	push_error("SpriteSheetLoader: %s is not a JSON object" % path)
	return {}


static func _vec2i(value: Variant) -> Vector2i:
	var arr: Array = value
	return Vector2i(int(arr[0]), int(arr[1]))
