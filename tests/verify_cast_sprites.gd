extends SceneTree
## Universal Cast & Character Sprite Sheet Verifier.
## Loads every data/*_animations.json via SpriteSheetLoader.build_directional()
## and verifies every animation builds with zero missing sheets and exact frame counts.

var passed: int = 0
var failed: int = 0


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("PASS ", label)
	else:
		failed += 1
		print("FAIL ", label)


func _initialize() -> void:
	call_deferred(&"run")


func run() -> void:
	var dir := DirAccess.open("res://data")
	check(dir != null, "open res://data directory")
	if dir == null:
		print("RESULT %d passed, %d failed" % [passed, failed])
		quit(1)
		return

	var files: PackedStringArray = []
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.ends_with("_animations.json"):
			files.append(fname)
		fname = dir.get_next()
	dir.list_dir_end()
	files.sort()

	check(files.size() >= 6, "found at least 6 animation manifest JSONs (got %d)" % files.size())

	for f: String in files:
		var path := "res://data/%s" % f
		var cfg: Dictionary = SpriteSheetLoader.load_json(path)
		check(not cfg.is_empty(), "%s parsed cleanly" % f)
		var frames: SpriteFrames = SpriteSheetLoader.build_directional(path)
		check(frames != null, "%s SpriteFrames built" % f)
		var default_dirs: Array = cfg.get("directions", ["down", "up", "right"])
		var anims: Array = cfg.get("animations", [])
		for a: Dictionary in anims:
			var aname: String = a["name"]
			var expected_cols: int = (a["frames"] as Array).size() if a.has("frames") else int(a["cols"])
			var dirs: Array = a.get("directions", default_dirs)
			var all_ok: bool = true
			for d: String in dirs:
				var full := StringName("%s_%s" % [aname, d])
				if not frames.has_animation(full) or frames.get_frame_count(full) != expected_cols:
					all_ok = false
					print("  MISSING/MISMATCH: %s -> %s (expected %d)" % [f, full, expected_cols])
			check(all_ok, "%s: %s (%d dirs x %df)" % [f, aname, dirs.size(), expected_cols])

	print("RESULT %d passed, %d failed" % [passed, failed])
	quit(failed)
