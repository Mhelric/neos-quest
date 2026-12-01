extends SceneTree
## OverworldTerrain (task C4) and the perfect screen (task C5): waterfall runs,
## layers, animated tiles, stairs, ledge hop, crown fade and pond life.
## Screenshots are saved at 4x in tests/shots/terrain_*.png.

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var p
var level


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("PASS ", label)
	else:
		failed += 1
		print("FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func ev(action: StringName, pressed: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)


func walk(action: StringName, n: int) -> void:
	ev(action, true)
	await frames(n)
	ev(action, false)
	await frames(6)


func put(pos: Vector2, face: Vector2 = Vector2.DOWN, height: int = 0) -> void:
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.ground_height = height
	p.face(face)
	p._change_state(p.State.IDLE)
	p.get_node("Camera2D").reset_smoothing()
	await frames(12)


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.resize(img.get_width() * 4, img.get_height() * 4, Image.INTERPOLATE_NEAREST)
	img.save_png(OUT + "terrain_" + name + ".png")


## A tiny map with a W run of `width` cells over a 2- or 4-row face. The push_error
## lines printed for bad widths are expected.
func fall_case(width: int, rows: int) -> Node:
	var h: PackedStringArray = []
	var s: PackedStringArray = []
	var f: PackedStringArray = []
	for y in 8:
		h.append(("2" if rows == 4 else "1").repeat(8) if y == 0 else "0".repeat(8))
		s.append("~".repeat(8) if y == rows + 1 else ".".repeat(8))
		f.append("." + "W".repeat(width) + ".".repeat(7 - width) if y == 0 else ".".repeat(8))
	var t = load("res://scripts/levels/overworld_terrain.gd").new()
	root.add_child(t)
	t.build(h, s, f)
	return t


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var gs: Node = root.get_node("GameState")
	gs.new_game()

	# --- Waterfall runs ---
	for c: Array in [[2, 2, "cliff_waterfall", 32, 32], [3, 2, "cliff_waterfall_3w", 48, 32],
			[2, 4, "cliff_waterfall_tall", 32, 64], [3, 4, "cliff_waterfall_3w_tall", 48, 64]]:
		var t: Node = fall_case(c[0], c[1])
		var fall: Node = t.get_node_or_null("Waterfall")
		var frame: Vector2 = fall.sprite_frames.get_frame_texture(&"default", 0).get_size() if fall else Vector2.ZERO
		var splash: Node = t.get_node_or_null("WaterfallSplash")
		var splash_w: float = splash.sprite_frames.get_frame_texture(&"default", 0).get_width() if splash else 0.0
		check(t.errors.is_empty() and t.falls.size() == 1 and t.falls[0]["name"] == c[2]
				and frame == Vector2(c[3], c[4]) and splash_w == c[3] and t.get_node_or_null("WaterfallApron") != null,
				"%d wide over %d rows picks %s with a matching splash and apron (%s %s)" % [c[0], c[1], c[2], frame, t.errors])
		t.free()
	print("INFO the next push_error lines are expected (bad waterfall widths)")
	for width: int in [1, 4]:
		var t: Node = fall_case(width, 2)
		check(t.falls.is_empty() and t.errors.size() == 1 and t.get_node_or_null("Waterfall") == null,
				"a waterfall run of %d is an error with no fall" % width)
		t.free()

	# --- Bridges: both sizes, rails overhead, water open under the deck ---
	for kind: Array in [[5, 2, 1], [3, 4, 2]]:
		var h: PackedStringArray = []
		var w: PackedStringArray = []
		var f: PackedStringArray = []
		for y in 8:
			h.append("0".repeat(8))
			w.append("~".repeat(8))
			var deck: bool = y >= 2 and y < 2 + int(kind[1])
			f.append("." + "B".repeat(kind[0]) + ".".repeat(7 - int(kind[0])) if deck else ".".repeat(8))
		var t: Node = load("res://scripts/levels/overworld_terrain.gd").new()
		root.add_child(t)
		t.build(h, w, f)
		var overhead: int = t.canopy_overlay.get_child_count()
		var mid := Vector2(16.0 + kind[0] * 8.0, 32.0 + kind[1] * 8.0)
		var blocked: int = 0
		for shape: CollisionShape2D in t.get_node("SolidBody").get_children():
			if Rect2(shape.position - shape.shape.size / 2.0, shape.shape.size).has_point(mid):
				blocked += 1
		check(t.errors.is_empty() and t.bridges.size() == 1 and overhead == kind[2] and blocked == 0
				and t.height_at(mid) == 0 and t.get_node_or_null("BridgeDeck") != null,
				"a %dx%d bridge: walkable deck, %d rail strips on the canopy layer %s" % [kind[0], kind[1], overhead, t.errors])
		t.free()

	# --- The perfect screen ---
	change_scene_to_file("res://scenes/levels/perfect_screen.tscn")
	await scene_changed
	await frames(10)
	level = current_scene
	p = level.get_node("Player")
	var t = level.terrain
	check(t.errors.is_empty(), "the screen's maps build cleanly %s" % [t.errors])
	var zs: Array = ["Ground", "GroundDetail", "Cliffs", "CanopyBase", "CanopyOverlay"].map(
			func(n: String) -> int: return t.get_node(n).z_index)
	check(zs == [-10, -10, -9, -8, 5], "tile layers and z order %s" % [zs])
	check(not t.detail.get_used_cells().is_empty() and not t.canopy_overlay.get_used_cells().is_empty(),
			"decals, cast shadows and overhead leaves are painted")
	var water: TileSetAtlasSource = t.ground.tile_set.get_source(2)
	var flowers: TileSetAtlasSource = t.ground.tile_set.get_source(0)
	check(water.get_tile_animation_frames_count(Vector2i(0, 4)) == 4
			and is_equal_approx(water.get_tile_animation_frame_duration(Vector2i(0, 4), 0), 1.0 / 6.0)
			and is_equal_approx(flowers.get_tile_animation_frame_duration(Vector2i(0, 1), 0), 1.0 / 3.0),
			"water (6 fps) and flowers (3 fps) animate from animated_tiles.json")
	var life: Node = level.get_node("WaterLife")
	var clear: Rect2 = t.falls[0]["clear"]
	var pads: int = 0
	var intruders: int = 0
	for i in 240:
		await physics_frame
		for s: Node in life.get_children():
			if s is AnimatedSprite2D and s.modulate.a > 0.1 and clear.grow(-1.0).has_point(s.position):
				intruders += 1
	for s: Node in life.get_children():
		if s is AnimatedSprite2D:
			pads += 1
	check(pads >= 8 and intruders == 0, "the pond has life (%d), none of it at the waterfall (%d)" % [pads, intruders])
	await put(Vector2(184, 138))
	await shot("screen")

	# --- Stairs, height, ledge hop ---
	check(p.ground_height == 0, "Neo starts on the meadow")
	await put(Vector2(232, 98), Vector2.UP)
	await walk(&"move_up", 90)
	check(p.global_position.y < 48.0 and p.ground_height == 1,
			"he climbs the front stairs onto the east terrace (%s, height %d)" % [p.global_position, p.ground_height])
	await shot("terrace")
	await put(Vector2(278, 40), Vector2.DOWN, 1)
	await walk(&"move_down", 40)
	check(p.global_position.y < 48.0, "the terrace's front edge holds him (y %.1f)" % p.global_position.y)
	ev(&"interact", true)
	await frames(2)
	ev(&"interact", false)
	await frames(60)
	check(p.global_position.y > 80.0 and p.ground_height == 0, "[E] hops him down to the meadow (%s)" % p.global_position)

	# --- The hook chest stays out of reach ---
	await put(Vector2(136, 80), Vector2.UP)
	await walk(&"move_up", 60)
	check(p.global_position.y > 62.0, "the cliff below the chest is solid (y %.1f)" % p.global_position.y)
	await put(Vector2(176, 24), Vector2.LEFT)
	await walk(&"move_left", 40)
	check(p.global_position.x > 159.0, "the chest terrace's east rim holds from the gap (x %.1f)" % p.global_position.x)
	check(not level.get_node("HookChest").is_open, "the chest is still shut")

	# --- Pond, cracked wall, crown fade ---
	await put(Vector2(150, 104), Vector2.LEFT)
	await walk(&"move_left", 90)
	check(p.global_position.x > 118.0, "the pond blocks Neo (x %.1f)" % p.global_position.x)
	await shot("pond")
	check(level.get_node_or_null("CrackedHint") != null and t.get_node_or_null("CrackedWall") != null,
			"the cracked wall secret is in place")
	var oak: Node = null
	for n: Node in level.get_children():
		if String(n.name).begins_with("Tree") and n.kind == "oak":
			oak = n
	await put(oak.position + Vector2(0, -10))
	await frames(20)
	check(is_equal_approx(oak.crown.modulate.a, 0.6) and oak.crown.z_index == 5,
			"the oak crown fades to 60 %% over Neo (%.2f)" % oak.crown.modulate.a)
	await shot("crown")
	await put(Vector2(184, 150))
	await frames(20)
	check(is_equal_approx(oak.crown.modulate.a, 1.0), "and returns when he steps away")

	# --- Ambient life ---
	var ambient: Node = level.get_node("Ambient")
	check(ambient.has_art() and ambient.butterflies.size() == 2 and ambient.birds.size() == 2,
			"ambient life spawns 2 butterflies and 2 birds")
	var bird: Dictionary = ambient.birds[0]
	bird["state"] = "ground"
	bird["node"].position = bird["spot"]
	bird["node"].visible = true
	await put(bird["spot"] + Vector2(70, 40))
	await frames(10)
	check(bird["state"] == "ground", "a bird stays while Neo is far (%s)" % bird["state"])
	await put(bird["spot"] + Vector2(24, 8))
	await frames(4)
	check(bird["state"] in ["takeoff", "fly"], "it takes off when he gets close (%s)" % bird["state"])
	await shot("bird")
	await frames(40)
	check(bird["node"].position.distance_to(bird["spot"]) > 25.0 and bird["node"].position.y < bird["spot"].y,
			"and flies up and away (%s)" % bird["node"].position)
	await frames(200)
	await put(Vector2(300, 60), Vector2.DOWN)
	bird["timer"] = 0.0
	await frames(10)
	check(bird["state"] == "ground" and bird["node"].visible, "it comes back once he's away (%s)" % bird["state"])
	ambient._drop_leaf(Vector2(266, 96))
	var leaf: Node2D = ambient.leaves[-1]["node"]
	var leaf_y: float = leaf.position.y
	await frames(60)
	check(leaf.position.y > leaf_y + 6.0, "leaves fall from the oak")
	await frames(180)
	check(not is_instance_valid(leaf), "and fade away")
	await put(Vector2(184, 138))
	await frames(60)
	await shot("ambient")

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
