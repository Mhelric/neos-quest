extends SceneTree
## OverworldTerrain (task C4) and the perfect screen (task C5): waterfall runs,
## layers, animated tiles, stairs, ledge hop, crown fade and pond life. The default
## art is v3 (bright grass, carved stairs, planted forest, matched bridges, raised
## water, tilled soil); a few checks run on the classic v2 art too.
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


## "v3" (default) or "v2" for every terrain built after this call.
func set_art(kind: String) -> void:
	var script: GDScript = load("res://scripts/levels/overworld_terrain.gd")
	script.set("art", kind)


## A terrain from the three grids.
func make(heights: Array, surfaces: Array, features: Array, still_forest: bool = false) -> Node:
	var t = load("res://scripts/levels/overworld_terrain.gd").new()
	t.static_forest = still_forest
	root.add_child(t)
	t.build(PackedStringArray(heights), PackedStringArray(surfaces), PackedStringArray(features))
	return t


## Does any shape of the body cover this point?
func covered(body: Node, point: Vector2) -> bool:
	for shape: CollisionShape2D in body.get_children():
		if Rect2(shape.position - shape.shape.size / 2.0, shape.shape.size).has_point(point):
			return true
	return false


## A terrain from heights alone (surfaces optional, no features).
func case_map(heights: Array, surfaces: Array = []) -> Node:
	var blank: Array = heights.map(func(row: String) -> String: return ".".repeat(row.length()))
	var t = load("res://scripts/levels/overworld_terrain.gd").new()
	root.add_child(t)
	t.build(PackedStringArray(heights), PackedStringArray(surfaces if surfaces else blank), PackedStringArray(blank))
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

	# --- v3 bridges: front 3x4 and side 4x3, the same deck width, rails overhead ---
	var decks: Array = []
	for kind: Array in [[4, 3, 1], [3, 4, 2]]:
		var h: PackedStringArray = []
		var w: PackedStringArray = []
		var f: PackedStringArray = []
		for y in 9:
			h.append("0".repeat(9))
			w.append("~".repeat(9))
			var deck: bool = y >= 2 and y < 2 + int(kind[1])
			f.append("." + "B".repeat(kind[0]) + ".".repeat(8 - int(kind[0])) if deck else ".".repeat(9))
		var t: Node = load("res://scripts/levels/overworld_terrain.gd").new()
		root.add_child(t)
		t.build(h, w, f)
		var overhead: int = t.canopy_overlay.get_child_count()
		var mid := Vector2(16.0 + kind[0] * 8.0, 32.0 + kind[1] * 8.0)
		var rails: Array = t.get_node("BridgeRails").get_children().map(
				func(s: CollisionShape2D) -> Rect2: return Rect2(s.position - s.shape.size / 2.0, s.shape.size))
		# The free gap between the two rail bands, across the walking direction.
		var gap: float = 0.0
		if rails.size() == 2:
			rails.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.x + a.position.y < b.position.x + b.position.y)
			gap = (rails[1].position.x - rails[0].end.x) if kind[0] == 3 else (rails[1].position.y - rails[0].end.y)
		decks.append(gap)
		check(t.errors.is_empty() and t.bridges.size() == 1 and overhead == kind[2]
				and not covered(t.get_node("SolidBody"), mid) and t.height_at(mid) == 0
				and t.get_node_or_null("BridgeDeck") != null,
				"a %dx%d bridge: walkable deck, %d rail strips on the canopy layer %s" % [kind[0], kind[1], overhead, t.errors])
		t.free()
	check(decks.size() == 2 and decks[0] > 28.0 and is_equal_approx(decks[0], decks[1]),
			"the side and front bridges leave the same deck width %s" % [decks])
	var bad: Node = make(["000", "000", "000"], ["~~~", "~~~", "~~~"], ["BBB", "BB.", "..."])
	check(bad.errors.size() >= 1, "a bridge block that isn't 3x4 or 4x3 is an error")
	bad.free()

	# --- Classic (v2) art still builds its 5x2 and 3x4 bridges ---
	set_art("v2")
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
				"classic art: a %dx%d bridge: walkable deck, %d rail strips on the canopy layer %s" % [kind[0], kind[1], overhead, t.errors])
		t.free()
	var classic: Node = make(["000", "000"], ["...", "..."], ["...", "..."])
	check(String(classic.ground.tile_set.get_source(0).texture.resource_path).ends_with("overworld_ground_v2_16px.png"),
			"the art switch picks the classic ground sheet")
	classic.free()
	var wall_v2: Node = case_map(["00000", "0TTT0", "0TTT0", "0TTT0", "00000"])
	check(not wall_v2.canopy_overlay.get_used_cells().is_empty() and wall_v2._forest_nodes.is_empty(),
			"classic art keeps the tiled canopy wall with its overhead leaves")
	wall_v2.free()
	set_art("v3")

	# --- Inner rim corners: each nook faces the diagonal that drops ---
	var ring: Node = case_map(["0000000", "0111110", "0111110", "0110110", "0111110", "0111110", "0000000"])
	var nooks: Array = [Vector2i(2, 2), Vector2i(4, 2), Vector2i(2, 4), Vector2i(4, 4)].map(
			func(c: Vector2i) -> Vector2i: return ring.cliffs.get_cell_atlas_coords(c))
	# NW of the hole drops to the SE (3, 0), NE to the SW, SW to the NE, SE to the NW.
	check(nooks == [Vector2i(3, 0), Vector2i(4, 0), Vector2i(3, 1), Vector2i(4, 1)],
			"inner rim corners point at the lower ground %s" % [nooks])
	ring.free()

	# --- 4-row faces and the shadow a tier-2 face drops on a terrace ---
	var tall: Node = case_map(["22222", "00000", "00000", "00000", "00000", "00000"])
	var wall: Array = range(1, 5).map(func(y: int) -> int: return tall.cliffs.get_cell_atlas_coords(Vector2i(2, y)).y)
	check(wall == [3, 3, 3, 4], "a 4-row wall has one lip, plain rock and one base (sheet rows %s)" % [wall])
	tall.free()
	var step: Node = case_map(["22222", "11111", "11111", "11111", "11111", "00000"])
	var under: Array = range(5).map(func(x: int) -> int: return step.terrace_shadows.get_cell_atlas_coords(Vector2i(x, 3)).x)
	check(under == [0, 1, 1, 1, 2], "a tier-2 face shades the terrace under it %s" % [under])
	step.free()

	# --- Plateau tops show their paths, cobble and decals ---
	var top: Node = case_map(["000000", "011110", "011110", "011110", "000000", "000000", "000000"],
			["......", "......", "..c...", "......", "......", "......", "......"])
	check(top.cliffs.get_cell_source_id(Vector2i(2, 2)) == -1
			and top.ground.get_cell_atlas_coords(Vector2i(2, 2)).y == 5,
			"nothing covers cobble on a plateau")
	top.free()

	# --- Raised water: a pond on a terrace is water, solid, and its fall's lip flows ---
	var terrace: Node = make(["11111111", "11111111", "11111111", "11111111", "00000000", "00000000", "00000000", "00000000"],
			["........", ".~~.....", ".~~.....", "........", "........", "........", "........", "........"],
			[".".repeat(8), ".".repeat(8), ".".repeat(8), ".".repeat(8), ".".repeat(8), ".".repeat(8), ".".repeat(8), ".".repeat(8)])
	var pond := Vector2i(1, 1)
	check(terrace.ground.get_cell_source_id(pond) == 2 and terrace.ground.get_cell_atlas_coords(pond).y == 4
			and terrace.height_at(Vector2(24, 24)) == -1 and covered(terrace.get_node("SolidBody"), Vector2(24, 24)),
			"water on a terrace is painted, off limits and solid")
	check(terrace.height_at(Vector2(8, 8)) == 1, "the terrace around it is still walkable")
	terrace.free()
	var spout: Node = fall_case(2, 2)
	check(spout.ground.get_cell_source_id(Vector2i(1, 0)) == 2 and spout.cliffs.get_cell_source_id(Vector2i(1, 0)) == -1
			and spout.height_at(Vector2(24, 8)) == -1,
			"the lip of a waterfall is flowing water, with no rim over it")
	spout.free()
	var high: Node = make(["22222222", "22222222", "22222222", "22222222", "00000000", "00000000", "00000000", "00000000", "00000000", "00000000"],
			["..~~....", "..~~....", "..~~....", "..~~....", "........", "........", "........", "........", "..~~....", "........"],
			["........", "........", "........", "..WW....", "........", "........", "........", "........", "........", "........"])
	check(high.errors.is_empty() and high.falls.size() == 1 and high.falls[0]["rows"] == 4
			and high.ground.get_cell_source_id(Vector2i(2, 1)) == 2,
			"a stream on the level-2 wall feeds a 4-row fall %s" % [high.errors])
	high.free()

	# --- Tilled soil is a paintable surface like dirt ---
	var plot: Node = make(["000", "000", "000"], ["...", ".t.", "..."], ["...", "...", "..."])
	check(plot.ground.get_cell_source_id(Vector2i(1, 1)) == 4 and plot.ground.get_cell_atlas_coords(Vector2i(1, 1)) == Vector2i(7, 1)
			and plot.ground.get_cell_tile_data(Vector2i(1, 1)).get_custom_data("ground") == "dirt"
			and plot.ground.get_cell_source_id(Vector2i(0, 0)) == 4,
			"a soil cell paints the full soil tile and rounded edges around it")
	plot.free()

	# --- The forest: trees planted on a dark floor, trunks on the south edge ---
	var rows: Array = []
	var blank: Array = []
	for y in 9:
		rows.append("0".repeat(10) if y < 3 else "T".repeat(10))
		blank.append(".".repeat(10))
	var forest: Node = make(rows, blank, blank)
	var feet: Array = forest._forest_nodes.map(func(n: Node2D) -> float: return n.position.y)
	check(forest._forest_nodes.size() >= 12 and forest._forest_nodes[0] is AnimatedSprite2D
			and feet.max() >= 9 * 16 - 12.0 and feet.min() > 3 * 16,
			"forest cells get animated trees with trunks on the south edge (%d)" % forest._forest_nodes.size())
	check(forest.canopy_base.get_cell_source_id(Vector2i(3, 5)) == 3 and forest.canopy_overlay.get_used_cells().is_empty(),
			"under them lies the dark floor, with no overhead tiles")
	forest.free()
	var still: Node = make(rows, blank, blank, true)
	check(still._forest_nodes.size() > 0 and still._forest_nodes[0] is Sprite2D, "the editor preview plants still pictures")
	still.free()

	# --- Carved stairs: left, middle, right pieces for 3 wide; both ends for 2; one for 1 ---
	var flights: Node = make(["1111111", "1111111", "0000000", "0000000", "0000000", "0000000"], [".......", ".......", ".......", ".......", ".......", "......."],
			[".......", "...SSS.", ".......", ".......", ".......", "......."])
	var lip_row: Array = [3, 4, 5].map(func(x: int) -> Vector2i: return flights.cliffs.get_cell_atlas_coords(Vector2i(x, 1)))
	var low_row: Array = [3, 4, 5].map(func(x: int) -> Vector2i: return flights.cliffs.get_cell_atlas_coords(Vector2i(x, 3)))
	check(lip_row == [Vector2i(5, 0), Vector2i(6, 0), Vector2i(7, 0)] and low_row == [Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2)]
			and flights._stair_cells.size() == 9 and flights.height_at(Vector2(72, 40)) == -1,
			"a 3-wide flight uses the left, middle and right stair tiles %s %s" % [lip_row, low_row])
	flights.free()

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
	check(not t.detail.get_used_cells().is_empty() and not t._forest_nodes.is_empty(),
			"decals, cast shadows and the planted forest are there")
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
	check(p.global_position.y >= 22.0, "the top of the screen stops him while he's fully in view (y %.1f)" % p.global_position.y)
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
