extends SceneTree
## Animation JSON v2 (docs/reboot_plan.md section 12.4): SpriteSheetLoader
## reads per-frame "durations" and "events", stays backward compatible with
## JSON that has neither, and every shipped animation JSON still loads.
## Headless: tests/run_tests.sh verify_anim_events headless

const SAMPLE: String = "res://tests/fixtures/anim_events_sample.json"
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
	run.call_deferred()


func run() -> void:
	var sf: SpriteFrames = SpriteSheetLoader.build_directional(SAMPLE)

	# --- Durations ---
	var want: Array[float] = [1.0, 0.75, 0.75, 1.5, 2.5]
	var ok: bool = sf.get_frame_count(&"swing_down") == 5
	for i in want.size():
		ok = ok and is_equal_approx(sf.get_frame_duration(&"swing_down", i), want[i])
	check(ok, "swing_down frames carry the JSON durations")
	check(is_equal_approx(sf.get_frame_duration(&"swing_right", 4), 2.5), "durations apply to every direction row")
	check(is_equal_approx(SpriteSheetLoader.animation_length(sf, &"swing_up"), 6.5 / 25.0),
			"animation_length sums durations (%.3f s)" % SpriteSheetLoader.animation_length(sf, &"swing_up"))
	check(sf.get_frame_count(&"parry_down") == 2 and is_equal_approx(sf.get_frame_duration(&"parry_down", 0), 2.0)
			and is_equal_approx(sf.get_frame_duration(&"parry_down", 1), 1.0),
			"a short durations list pads with 1.0 (and works with picked frames)")

	# --- Events ---
	check(SpriteSheetLoader.frame_events(sf, &"swing_down", 2) == PackedStringArray(["hit_on"]), "frame 2 has hit_on")
	check(SpriteSheetLoader.frame_events(sf, &"swing_right", 3) == PackedStringArray(["hit_off", "speed:1.5"]),
			"frame 3 has hit_off + speed:1.5 (right row too)")
	check(SpriteSheetLoader.frame_events(sf, &"swing_down", 0).is_empty(), "frames without events return nothing")
	check(SpriteSheetLoader.frame_events(sf, &"parry_up", 1) == PackedStringArray(["footstep"]),
			"a single string event is accepted")
	check(SpriteSheetLoader.has_events(sf, &"swing_down") and not SpriteSheetLoader.has_events(sf, &"walk_down"),
			"has_events tells event-driven animations apart")

	# --- Backward compatible ---
	check(sf.get_frame_count(&"walk_down") == 4 and is_equal_approx(sf.get_frame_duration(&"walk_down", 3), 1.0),
			"an animation without the new keys loads as before")
	check(is_equal_approx(SpriteSheetLoader.animation_length(sf, &"walk_down"), 0.5), "plain walk lasts 4 / 8 fps")

	# --- Every shipped animation JSON still loads ---
	for path: String in ["res://data/neo_r0_animations.json", "res://data/neo_animations.json"]:
		var frames: SpriteFrames = SpriteSheetLoader.build_directional(path)
		check(frames != null and frames.get_animation_names().size() > 0, "%s loads (%d animations)" % [path, frames.get_animation_names().size()])
	var r0: SpriteFrames = SpriteSheetLoader.build_directional("res://data/neo_r0_animations.json")
	check(SpriteSheetLoader.frame_events(r0, &"roll_down", 1).has("iframes_on"), "Neo's 16 px roll has its i-frame event")

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
