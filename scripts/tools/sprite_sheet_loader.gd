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
##
## Optional per-animation keys (docs/reboot_plan.md section 12.4):
## - "durations": per-frame multipliers of 1/fps, e.g. [1.0, 0.75, 0.75, 1.5, 2.5].
##   Missing entries default to 1.0. Passed straight to `SpriteFrames.add_frame`.
## - "events": {"<frame>": ["hit_on", "iframes_on", "speed:1.5", "footstep", ...]}.
##   Frame numbers count within the animation (after "frames" picks columns).
##   Read them with `SpriteSheetLoader.frame_events(frames, anim, frame)`.

const DEFAULT_DIRECTIONS: PackedStringArray = ["down", "up", "right"]
## `SpriteFrames` metadata key: {anim_name: {frame: PackedStringArray}}.
const EVENTS_META: StringName = &"frame_events"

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
		var durations: Array = anim.get("durations", [])
		var events: Dictionary = anim.get("events", {})
		var anim_dirs: PackedStringArray = PackedStringArray(anim.get("directions", directions))
		for row: int in anim_dirs.size():
			var anim_name := StringName("%s_%s" % [anim["name"], anim_dirs[row]])
			add_grid_animation(frames, anim_name, texture, cell, int(anim["cols"]), row,
				float(anim.get("fps", 10.0)), bool(anim.get("loop", true)), indices, durations)
			set_animation_events(frames, anim_name, events)
	_cache[config_path] = frames
	return frames


## Adds one animation taken from a single row of a grid sheet.
## `frame_indices` picks specific columns; empty means all `cols` in order.
## `durations` holds per-frame multipliers (missing entries are 1.0).
static func add_grid_animation(frames: SpriteFrames, anim_name: StringName, texture: Texture2D,
		cell: Vector2i, cols: int, row: int = 0, fps: float = 10.0, loop: bool = true,
		frame_indices: Array = [], durations: Array = []) -> void:
	if frames.has_animation(anim_name):
		frames.remove_animation(anim_name)
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)
	var columns: Array = frame_indices if not frame_indices.is_empty() else range(cols)
	for i: int in columns.size():
		var col: int = int(columns[i])
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(col * cell.x, row * cell.y, cell.x, cell.y)
		var duration: float = float(durations[i]) if i < durations.size() else 1.0
		frames.add_frame(anim_name, atlas, maxf(duration, 0.01))


## Stores the JSON "events" table for one animation on the `SpriteFrames`.
## Keys are frame numbers (as strings or ints), values a list of flags.
static func set_animation_events(frames: SpriteFrames, anim_name: StringName, events: Dictionary) -> void:
	var table: Dictionary = frames.get_meta(EVENTS_META, {})
	if events.is_empty():
		table.erase(anim_name)
	else:
		var by_frame: Dictionary = {}
		for key: Variant in events:
			var list: Variant = events[key]
			by_frame[int(str(key))] = PackedStringArray(list if list is Array else [list])
		table[anim_name] = by_frame
	frames.set_meta(EVENTS_META, table)


## Flags on one frame of an animation (empty when there are none).
static func frame_events(frames: SpriteFrames, anim_name: StringName, frame: int) -> PackedStringArray:
	if frames == null:
		return PackedStringArray()
	var table: Dictionary = frames.get_meta(EVENTS_META, {})
	var by_frame: Dictionary = table.get(anim_name, {})
	return by_frame.get(frame, PackedStringArray())


## True when the animation has any frame events.
static func has_events(frames: SpriteFrames, anim_name: StringName) -> bool:
	if frames == null:
		return false
	var table: Dictionary = frames.get_meta(EVENTS_META, {})
	return table.has(anim_name)


## Playing time of an animation in seconds, counting per-frame durations.
static func animation_length(frames: SpriteFrames, anim_name: StringName) -> float:
	if frames == null or not frames.has_animation(anim_name):
		return 0.0
	var fps: float = frames.get_animation_speed(anim_name)
	if fps <= 0.0:
		return 0.0
	var units: float = 0.0
	for i: int in frames.get_frame_count(anim_name):
		units += frames.get_frame_duration(anim_name, i)
	return units / fps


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
