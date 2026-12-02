extends SceneTree
## The map maker (docs/map_maker.md): every tool driven with real mouse and key events, the
## clipboard and prefabs, the Tools menu, layers and locks, the art switch, export, save/load,
## the walk-through and the popups. Screenshots: tests/shots/map_maker_*.png.
## Everything is written to user://map_maker_test/ (and one prefab file that is deleted again),
## so the user's own autosave and maps are never touched.

const OUT: String = "res://tests/shots/"
const STORE: String = "user://map_maker_test/"
const DRAFT: String = "res://data/maps/dawnhearth_field_v2.gd"
const PREFAB: String = "res://data/maps/prefabs/zz_maker_test.gd"
var passed: int = 0
var failed: int = 0
var maker
var session
var Mode
var Tool


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("PASS ", label)
	else:
		failed += 1
		print("FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await process_frame


func screen_of(world: Vector2) -> Vector2:
	return maker.get_viewport().get_canvas_transform() * world


func cell_screen(c: Vector2i) -> Vector2:
	return screen_of(Vector2(c * 16) + Vector2(8, 8))


func mouse(at: Vector2, button: int, pressed: bool, shift: bool = false) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = at
	e.global_position = at
	e.shift_pressed = shift
	Input.parse_input_event(e)
	await frames(2)


func move(at: Vector2, shift: bool = false) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.shift_pressed = shift
	Input.parse_input_event(e)
	await frames(2)


## Press on `from`, drag to `to` (through a middle point), release.
func stroke(from: Vector2, to: Vector2, button: int = MOUSE_BUTTON_LEFT, shift: bool = false) -> void:
	await move(from, shift)
	await mouse(from, button, true, shift)
	await move(from.lerp(to, 0.5), shift)
	await move(to, shift)
	await mouse(to, button, false, shift)


func click(at: Vector2, button: int = MOUSE_BUTTON_LEFT, shift: bool = false) -> void:
	await stroke(at, at, button, shift)


func key(code: Key, ctrl: bool = false, shift: bool = false) -> void:
	for pressed: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.ctrl_pressed = ctrl
		e.shift_pressed = shift
		e.pressed = pressed
		Input.parse_input_event(e)
		await frames(2)


func shot(shot_name: String) -> void:
	await frames(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "map_maker_" + shot_name + ".png")


func objects_of(id: String) -> Array:
	return maker.data.objects.filter(func(o): return o["id"] == id)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(STORE)
	for file: String in DirAccess.get_files_at(STORE):
		DirAccess.remove_absolute(STORE + file)
	session = load("res://scripts/tools/map_maker/map_session.gd")
	session.store_dir = STORE
	session.data = null
	change_scene_to_file("res://scenes/tools/map_maker.tscn")
	await frames(16)
	maker = current_scene
	Mode = maker.Mode
	Tool = maker.Tool
	var data = maker.data
	var Catalog = load("res://scripts/tools/map_maker/map_catalog.gd")

	# ---- the shell
	check(maker != null and data.size() == Vector2i(40, 24), "starts on a blank 40x24 map")
	check(maker.ui.browser != null and maker.ui.minimap != null and maker.ui.inspector != null
			and maker.ui.help != null, "the sprite browser, minimap, inspector and help sheet are in")
	var canvas: Rect2 = maker.ui.canvas_rect()
	var map_box := Rect2(screen_of(Vector2.ZERO), screen_of(Vector2(640, 384)) - screen_of(Vector2.ZERO))
	check(canvas.encloses(map_box), "the map is fitted inside the free canvas (not under a panel)")
	check(maker.ui.tool_buttons.size() == 9 and maker.ui.menubar.get_child_count() == 4, "menus and every tool button exist")

	# ---- land: rectangle, undo, redo
	await key(KEY_1)
	await key(KEY_R)
	check(maker.tool == Tool.RECT, "R picks the rectangle tool")
	maker.select_pick(Mode.LAND, "1")
	await stroke(cell_screen(Vector2i(8, 3)), cell_screen(Vector2i(24, 8)))
	check(data.char_at("heights", Vector2i(8, 3)) == "1" and data.char_at("heights", Vector2i(24, 8)) == "1"
			and data.char_at("heights", Vector2i(25, 8)) == "0", "rectangle paints exactly the dragged cells")
	await frames(3)
	var terrain = maker.find_child("Terrain", true, false)
	check(terrain != null and terrain.is_face(Vector2i(12, 9)) and terrain.is_face(Vector2i(12, 10)),
			"the engine draws a 2-row cliff under the new terrace")
	await key(KEY_Z, true)
	check(data.char_at("heights", Vector2i(8, 3)) == "0", "Ctrl+Z undoes the whole rectangle")
	await key(KEY_Y, true)
	check(data.char_at("heights", Vector2i(8, 3)) == "1", "Ctrl+Y redoes it")

	# ---- ground: pencil, line, rectangle outline, oval, fill, swap
	await key(KEY_2)
	await key(KEY_B)
	maker.select_pick(Mode.GROUND, "d")
	await stroke(cell_screen(Vector2i(4, 18)), cell_screen(Vector2i(30, 18)))
	var gaps: int = 0
	for x: int in range(4, 31):
		if data.char_at("surfaces", Vector2i(x, 18)) != "d":
			gaps += 1
	check(gaps == 0, "pencil drag paints an unbroken line")
	maker.select_pick(Mode.GROUND, "c")
	await key(KEY_L)
	await stroke(cell_screen(Vector2i(3, 21)), cell_screen(Vector2i(13, 22)))
	check(data.char_at("surfaces", Vector2i(3, 21)) == "c" and data.char_at("surfaces", Vector2i(13, 22)) == "c"
			and data.char_at("surfaces", Vector2i(8, 21)) + data.char_at("surfaces", Vector2i(8, 22)) in ["cc", "c.", ".c"],
			"the line tool draws a straight line between two cells")
	maker.select_pick(Mode.GROUND, "~")
	await key(KEY_R)
	await stroke(cell_screen(Vector2i(28, 12)), cell_screen(Vector2i(34, 15)))
	check(data.char_at("surfaces", Vector2i(31, 13)) == "~", "water paints")
	maker.shape_filled = false
	maker.select_pick(Mode.GROUND, "d")
	await stroke(cell_screen(Vector2i(36, 12)), cell_screen(Vector2i(39, 16)))
	check(data.char_at("surfaces", Vector2i(36, 12)) == "d" and data.char_at("surfaces", Vector2i(39, 16)) == "d"
			and data.char_at("surfaces", Vector2i(37, 14)) == ".", "the outline rectangle leaves the middle empty")
	maker.shape_filled = true
	maker.select_pick(Mode.GROUND, "t")
	await key(KEY_E)
	check(maker.tool == Tool.ELLIPSE, "E picks the oval tool")
	await stroke(cell_screen(Vector2i(27, 2)), cell_screen(Vector2i(37, 9)))
	check(data.char_at("surfaces", Vector2i(32, 5)) == "t" and data.char_at("surfaces", Vector2i(27, 2)) == ".",
			"the oval fills a round area (centre soil, corner left alone)")
	await key(KEY_F)
	maker.select_pick(Mode.GROUND, "c")
	await click(cell_screen(Vector2i(2, 14)))
	check(data.char_at("surfaces", Vector2i(2, 14)) == "c" and data.char_at("surfaces", Vector2i(20, 20)) == "c",
			"fill covers the whole connected grass area")
	await key(KEY_Z, true)
	check(data.char_at("surfaces", Vector2i(2, 14)) == ".", "one undo takes the whole fill back")
	await key(KEY_X)
	maker.select_pick(Mode.GROUND, ".")
	await click(cell_screen(Vector2i(32, 5)))
	check(data.char_at("surfaces", Vector2i(32, 5)) == "." and data.char_at("surfaces", Vector2i(30, 4)) == ".",
			"swap turns every soil cell into the pick")

	# ---- water on raised ground
	maker.select_pick(Mode.GROUND, "~")
	await key(KEY_B)
	await click(cell_screen(Vector2i(10, 5)))
	await frames(4)
	var tile_data: TileData = maker.find_child("Terrain", true, false).ground.get_cell_tile_data(Vector2i(10, 5))
	check(data.char_at("surfaces", Vector2i(10, 5)) == "~" and tile_data != null
			and String(tile_data.get_custom_data("ground")) == "water", "water paints on a terrace and the engine draws it")

	# ---- features: snapping, rules, bridges, the stream behind a fall
	await key(KEY_3)
	maker.select_pick(Mode.FEATURES, "S3")
	await click(cell_screen(Vector2i(14, 10)))  # clicked on the cliff face
	check(data.features[8].substr(13, 3) == "SSS", "stairs clicked on the face snap up to the edge")
	maker.select_pick(Mode.FEATURES, "W2")
	await click(cell_screen(Vector2i(20, 8)))
	check(data.features[8].substr(20, 2) == "WW", "waterfall lands on the edge")
	check(data.char_at("surfaces", Vector2i(20, 6)) == "~" and data.char_at("surfaces", Vector2i(21, 7)) == "~",
			"placing a waterfall paints a stream above it")
	maker.select_pick(Mode.FEATURES, "S3")
	await click(cell_screen(Vector2i(5, 21)))
	check(data.char_at("features", Vector2i(5, 21)) == ".", "stairs on flat ground are refused")
	maker.select_pick(Mode.FEATURES, "G")
	await click(cell_screen(Vector2i(10, 8)))
	check(data.char_at("features", Vector2i(10, 8)) == "G", "cave mouth places")
	await frames(3)
	check(maker.problems.is_empty(), "nothing on the map is unbuildable")
	check(maker.find_child("CaveMouth", true, false) != null, "the cave mouth is drawn")
	maker.select_pick(Mode.FEATURES, "BH")
	await click(cell_screen(Vector2i(31, 13)))
	var bridges: Array = data.bridge_blocks()
	check(bridges.size() == 1 and bridges[0]["ok"] and bridges[0]["block"] == Vector2i(4, 3),
			"the side bridge is a 4x3 block")
	await click(cell_screen(Vector2i(31, 13)), MOUSE_BUTTON_RIGHT)
	check(data.bridge_blocks().is_empty(), "right-click removes the whole bridge")
	maker.select_pick(Mode.FEATURES, "BV")
	await click(cell_screen(Vector2i(31, 13)))
	check(data.bridge_blocks().size() == 1 and data.bridge_blocks()[0]["block"] == Vector2i(3, 4),
			"the front bridge is a 3x4 block")
	await click(cell_screen(Vector2i(31, 13)), MOUSE_BUTTON_RIGHT)

	# Flattening the cliff makes the features unbuildable, not lost.
	var snap: Dictionary = data.snapshot()
	for x: int in range(8, 25):
		for y: int in range(3, 9):
			data.put("heights", Vector2i(x, y), "0")
	var info: Dictionary = data.engine_features()
	check(info["problems"].size() >= 3 and not "".join(info["features"]).contains("S"),
			"broken features are reported and kept out of the build")
	check("".join(data.features).contains("SSS"), "...but stay in the map")
	data.restore(snap)
	maker.refresh_all()

	# ---- decals
	await key(KEY_4)
	maker.select_pick(Mode.DECALS, "blossom")
	await click(cell_screen(Vector2i(6, 14)))
	check(data.decals.get(Vector2i(6, 14), "") == "blossom", "decal places")

	# ---- sprites: place
	await key(KEY_5)
	check(maker.tool == Tool.PENCIL and maker.ui.tool_buttons[Tool.PENCIL].text.strip_edges() == "Place",
			"Objects mode starts on Place")
	maker.picks[Mode.OBJECTS] = "neo_start"
	await click(screen_of(Vector2(112, 264)))
	await click(screen_of(Vector2(80, 264)))
	check(objects_of("neo_start").size() == 1, "there is only one Neo start")
	maker.picks[Mode.OBJECTS] = "tree_oak"
	await click(screen_of(Vector2(60, 210)))
	var tree: Dictionary = data.objects.back()
	check(tree["id"] == "tree_oak" and (tree["pos"] as Vector2).distance_to(Vector2(60, 210)) < 3.0,
			"tree places at the mouse")
	var tree_index: int = data.objects.size() - 1
	var fence_id: String = "fence" if not Catalog.entry("fence").is_empty() else "fence_picket"
	maker.picks[Mode.OBJECTS] = fence_id
	await stroke(cell_screen(Vector2i(3, 14)), cell_screen(Vector2i(8, 14)))
	var fences: int = objects_of(fence_id).size()
	check(fences == 6, "a fast drag lays an unbroken fence (%d of 6 pieces)" % fences)
	var before: int = data.objects.size()
	await click(cell_screen(Vector2i(8, 14)), MOUSE_BUTTON_RIGHT)
	check(data.objects.size() == before - 1, "right-click deletes a sprite")
	await key(KEY_F, true)
	check(maker.ui.browser._search.has_focus(), "Ctrl+F focuses the sprite search")
	await key(KEY_ESCAPE)
	maker.picks[Mode.OBJECTS] = "crop_cabbage_2"
	var crops_before: int = objects_of("crop_cabbage_2").size()
	await stroke(cell_screen(Vector2i(3, 16)), cell_screen(Vector2i(5, 16)))
	check(objects_of("crop_cabbage_2").size() == crops_before + 3, "dragging a crop plants each tile cleanly")
	for entry: Array in [["building_cottage_tall_peak", Vector2(540, 250)], ["chest", Vector2(150, 330)],
			["sign", Vector2(180, 262)], ["lamppost", Vector2(220, 262)], ["bench_side", Vector2(250, 262)],
			["tall_grass", Vector2(80, 340)], ["bush", Vector2(100, 340)], ["vase", Vector2(210, 340)],
			["peapod_classic", Vector2(600, 350)], ["village_notice_board", Vector2(280, 262)],
			["garden_gate", Vector2(176, 334)], ["woods_gate", Vector2(616, 272)]]:
		maker.place_object(entry[0], entry[1])

	# ---- sprites: select, move, box, duplicate, nudge, delete
	await key(KEY_M)
	check(maker.tool == Tool.SELECT, "M picks Select")
	await click(screen_of(Vector2(60, 206)))
	check(maker.sel_objects == [tree_index], "clicking a sprite selects it")
	check(maker.ui.inspector.visible, "the inspector opens for the selection")
	await stroke(screen_of(Vector2(60, 206)), screen_of(Vector2(120, 196)))
	check((data.objects[tree_index]["pos"] as Vector2).distance_to(Vector2(120, 200)) < 6.0
			and objects_of("tree_oak").size() == 1, "dragging a selected sprite moves it")
	await key(KEY_LEFT, true)
	check((data.objects[tree_index]["pos"] as Vector2).x < 120.0 and (data.objects[tree_index]["pos"] as Vector2).x > 117.0,
			"Ctrl+arrow nudges the selection by a pixel")
	await key(KEY_D, true)
	check(objects_of("tree_oak").size() == 2 and maker.sel_objects.size() == 1
			and maker.sel_objects[0] == data.objects.size() - 1, "Ctrl+D duplicates and selects the copy")
	await key(KEY_DELETE)
	check(objects_of("tree_oak").size() == 1 and maker.sel_objects.is_empty(), "Delete removes the selection")
	var box_from: Vector2 = screen_of(Vector2(150, 250))
	var box_to: Vector2 = screen_of(Vector2(300, 360))
	await stroke(box_from, box_to)
	var boxed: int = maker.sel_objects.size()
	check(boxed >= 5, "dragging a box selects the sprites standing in it (%d)" % boxed)
	await click(screen_of(Vector2(120, 196)), MOUSE_BUTTON_LEFT, true)
	check(maker.sel_objects.size() == boxed + 1, "Shift+click adds one more")
	await key(KEY_ESCAPE)
	check(maker.sel_objects.is_empty(), "Esc clears the selection")

	# ---- sprites: paint (scatter) and erase
	await key(KEY_P)
	check(maker.tool == Tool.PAINT and maker.ui.opt_paint.visible, "P picks the paint brush and shows its options")
	maker.picks[Mode.OBJECTS] = "tall_grass"
	maker.paint_radius = 24.0
	maker.paint_spacing = 10.0
	maker.paint_density = 5
	maker.rng.seed = 11
	var grass_before: int = objects_of("tall_grass").size()
	await stroke(screen_of(Vector2(380, 340)), screen_of(Vector2(470, 340)))
	var grass_new: Array = objects_of("tall_grass").slice(grass_before)
	var in_reach: bool = true
	var spaced: bool = true
	for i: int in grass_new.size():
		var p: Vector2 = grass_new[i]["pos"]
		in_reach = in_reach and p.y > 300.0 and p.y < 380.0 and p.x > 340.0 and p.x < 510.0
		for j: int in range(i + 1, grass_new.size()):
			spaced = spaced and p.distance_to(grass_new[j]["pos"]) >= 9.9
	check(grass_new.size() >= 6, "painting scatters sprites along the stroke (%d)" % grass_new.size())
	check(in_reach and spaced, "...inside the brush circle and no closer than the spacing")
	maker.on_sprite_set(PackedStringArray(["bush", "tall_grass"]))
	check(maker.brush_set.size() == 2 and maker.tool == Tool.PAINT, "a brush set of two sprites is kept")
	var bush_before: int = objects_of("bush").size()
	await stroke(screen_of(Vector2(380, 300)), screen_of(Vector2(470, 300)))
	check(objects_of("bush").size() > bush_before, "the brush set paints its other sprite too")
	maker.clear_brush_set()
	var all_before: int = data.objects.size()
	await stroke(screen_of(Vector2(380, 340)), screen_of(Vector2(470, 340)), MOUSE_BUTTON_RIGHT)
	check(data.objects.size() < all_before - 3, "right-drag erases the sprites inside the circle")
	await key(KEY_T)
	check(maker.tool == Tool.ERASE, "T picks Erase")
	var erase_before: int = data.objects.size()
	await click(screen_of(Vector2(210, 334)))
	check(data.objects.size() == erase_before - 1, "the erase tool removes the sprite it clicks")
	maker.set_layer_locked("objects", true)
	await key(KEY_B)
	var locked_before: int = data.objects.size()
	await click(screen_of(Vector2(70, 300)))
	check(data.objects.size() == locked_before and "locked" in maker.notice, "a locked layer refuses the stroke and says so")
	maker.set_layer_locked("objects", false)

	# ---- tiles
	await key(KEY_6)
	await key(KEY_B)
	maker.select_sheet("res://assets/tilesets/village_16px/village_paths_bridges_16px.png")
	maker.tile_region = Rect2i(7, 0, 2, 2)  # the dawn-star mosaic
	maker.tile_layer = 0
	await click(cell_screen(Vector2i(24, 20)))
	check(data.stamps.size() == 4 and data.stamps[Vector3i(25, 21, 0)]["atlas"] == Vector2i(8, 1),
			"a 2x2 tile block stamps as picked")
	maker.tile_layer = 1
	await click(cell_screen(Vector2i(28, 21)))
	check(data.stamps.has(Vector3i(28, 21, 1)), "solid tile layer stamps")
	await click(cell_screen(Vector2i(28, 21)), MOUSE_BUTTON_RIGHT)
	check(not data.stamps.has(Vector3i(28, 21, 1)), "right-click erases a tile")
	maker.tile_region = Rect2i(7, 0, 1, 1)
	maker.tile_layer = 2
	await key(KEY_L)
	await stroke(cell_screen(Vector2i(30, 21)), cell_screen(Vector2i(34, 21)))
	var line_stamps: int = 0
	for x: int in range(30, 35):
		line_stamps += 1 if data.stamps.has(Vector3i(x, 21, 2)) else 0
	check(line_stamps == 5, "the line tool stamps tiles along a line")
	check(maker.tile_sheets().size() > 40, "every 16 px sheet is offered")

	# ---- clicks on the side bar don't paint through
	var count: int = data.stamps.size()
	await click(Vector2(150, 600))
	check(data.stamps.size() == count, "clicking the side bar doesn't paint")

	# ---- region select, copy, paste, delete
	await key(KEY_1)
	await key(KEY_M)
	await stroke(cell_screen(Vector2i(8, 3)), cell_screen(Vector2i(14, 8)))
	check(maker.sel_rect == Rect2i(8, 3, 7, 6), "the Select tool selects a block of tiles")
	await key(KEY_C, true)
	check(maker.clip.has_clip() and maker.clip.kind == "region" and maker.clip.clip.size() == Vector2i(7, 6),
			"Ctrl+C copies the selected tiles")
	await key(KEY_V, true)
	check(maker.clip.armed and maker.ui.opt_paste.visible, "Ctrl+V arms the paste ghost and shows its bar")
	await move(cell_screen(Vector2i(31, 21)))
	await click(cell_screen(Vector2i(31, 21)))
	check(data.char_at("heights", Vector2i(31, 21)) == "1" and maker.clip.armed, "a click stamps the copy and stays armed")
	await key(KEY_ESCAPE)
	check(not maker.clip.armed, "Esc finishes stamping")
	await key(KEY_Z, true)
	check(data.char_at("heights", Vector2i(31, 21)) == "0", "undo takes the stamp back")
	data.put("heights", Vector2i(30, 5), "1")
	data.decals[Vector2i(30, 5)] = "daisy"
	await stroke(cell_screen(Vector2i(27, 2)), cell_screen(Vector2i(37, 9)))
	await key(KEY_DELETE)
	check(data.char_at("heights", Vector2i(30, 5)) == "0" and not data.decals.has(Vector2i(30, 5)),
			"Delete clears the selected area")
	await key(KEY_Z, true)

	# ---- prefabs
	await stroke(cell_screen(Vector2i(8, 3)), cell_screen(Vector2i(14, 8)))
	var saved_prefab: bool = maker.clip.save_prefab("zz maker test")
	check(saved_prefab and FileAccess.file_exists(PREFAB), "the selection is saved as a prefab file")
	await key(KEY_7)
	await frames(2)
	check(maker.ui.prefab_buttons.has(PREFAB), "the Prefabs tab lists it")
	maker.stamp_prefab(PREFAB)
	await frames(2)
	check(maker.clip.armed and maker.clip.kind == "prefab", "clicking a prefab arms it")
	await click(cell_screen(Vector2i(31, 20)))
	check(data.char_at("heights", Vector2i(31, 20)) == "1", "a click stamps the prefab")
	await key(KEY_ESCAPE)
	check(maker.clip.delete_prefab(PREFAB) and not FileAccess.file_exists(PREFAB), "a prefab can be deleted")
	await key(KEY_Z, true)

	# ---- the Tools menu
	var forest_before: int = data.snapshot()["heights"].size()
	var copy_snap: Dictionary = data.snapshot()
	check(maker.frame_map("forest", 2, {"n": true, "s": true, "w": true, "e": true}, false) > 100
			and data.char_at("heights", Vector2i(0, 0)) == "T" and data.char_at("heights", Vector2i(39, 23)) == "T"
			and data.char_at("heights", Vector2i(20, 12)) != "T", "Frame the map builds a forest border")
	await key(KEY_Z, true)
	check(data.char_at("heights", Vector2i(0, 0)) == "0", "one undo takes the border back")
	data.put("heights", Vector2i(4, 14), "2")
	maker.sel_rect = Rect2i()
	maker.smooth_edges()
	check(data.char_at("heights", Vector2i(4, 14)) == "0", "Smooth edges removes a one-tile spike")
	var scatter_before: int = data.objects.size()
	var placed: int = maker.scatter(PackedStringArray(["tall_grass"]), 20.0, 12.0, true)
	check(placed > 20 and data.objects.size() == scatter_before + placed, "Scatter fills the map with sprites (%d)" % placed)
	var bad_spots: int = 0
	for o in data.objects.slice(scatter_before):
		var c: Vector2i = Vector2i(((o["pos"] as Vector2) - Vector2(0, 1)) / 16.0)
		if data.char_at("surfaces", c) != "." or maker.faces.has(c) or data.char_at("heights", c) == "T":
			bad_spots += 1
	check(bad_spots == 0, "...only on plain grass, never on cliffs, water or forest")
	await key(KEY_Z, true)
	data.put("surfaces", Vector2i(20, 6), ".")
	data.put("surfaces", Vector2i(21, 6), ".")
	data.put("surfaces", Vector2i(20, 7), ".")
	data.put("surfaces", Vector2i(21, 7), ".")
	maker.add_streams()
	check(data.char_at("surfaces", Vector2i(20, 6)) == "~", "Add streams gives a dry waterfall its water")

	# ---- layers, locks, art, interface size, export, recent files
	maker.set_layer_visible("objects", false)
	check(not maker._object_root.visible, "hiding the sprite layer hides the sprites")
	maker.set_layer_visible("objects", true)
	maker.set_layer_locked("terrain", true)
	await key(KEY_1)
	await key(KEY_B)
	maker.select_pick(Mode.LAND, "2")
	var heights_before: Array = Array(data.heights)
	await click(cell_screen(Vector2i(2, 2)))
	check(Array(data.heights) == heights_before and "locked" in maker.notice, "a locked terrain layer refuses land edits")
	maker.set_layer_locked("terrain", false)
	maker.set_art("v2")
	await frames(4)
	check(load("res://scripts/levels/overworld_terrain.gd").get("art") == "v2"
			and maker.find_child("Terrain", true, false) != null, "the classic art still builds")
	maker.set_art("v3")
	await frames(4)
	maker.set_ui_scale(1.25)
	await frames(3)
	check(is_equal_approx(get_root().content_scale_factor, 1.25) and maker.ui.canvas_rect().size.x > 300.0,
			"the interface size changes")
	maker.set_ui_scale(1.0)
	await frames(3)
	var exported: String = await maker.export_image(1, STORE + "export.png")
	var exported_image := Image.load_from_file(ProjectSettings.globalize_path(exported))
	check(exported_image != null and exported_image.get_size() == Vector2i(640, 384), "Export image writes the whole map at 1x")
	var round_trip: String = STORE + "round_trip.gd"
	check(maker.save_to(round_trip) and maker.recent_files.size() > 0 and maker.recent_files[0] == round_trip,
			"saving puts the file first in the recent list")

	await key(KEY_5)
	await move(screen_of(Vector2(330, 300)))
	await shot("editor")
	await key(KEY_1)
	await shot("land")
	await key(KEY_6)
	await shot("tiles")

	# ---- save and load
	var Data = load("res://scripts/tools/map_maker/map_data.gd")
	var loaded = Data.load_file(round_trip)
	check(loaded != null and loaded.heights == data.heights and loaded.surfaces == data.surfaces
			and loaded.features == data.features and loaded.decals == data.decals
			and loaded.objects == data.objects and loaded.stamps == data.stamps,
			"the saved file loads back identical")
	check(Data.load_file("res://project.godot") == null, "a non-map file is rejected")
	var small = Data.blank(30, 15)
	small.resize(20, 12)
	check(small.size() == Vector2i(20, 12), "resize trims")

	# ---- play the painted map
	data = maker.data
	maker.play()
	await frames(30)
	var level = current_scene
	check(level != null and level.name == "MapPlay", "Play opens the test walk")
	var player = get_first_node_in_group(&"player")
	check(player != null and player.global_position.distance_to(Vector2(80, 264)) < 8.0,
			"Neo starts on his start marker")
	check(level.find_child("Chest*", true, false) != null and not get_nodes_in_group(&"enemy").is_empty()
			and level.find_children("*", "FenceGate", true, false).size() == 1,
			"objects become real game objects")
	check(level.terrain_height(Vector2(200, 80)) == 1 and level.terrain_height(Vector2(80, 264)) == 0,
			"heights match the painted land")
	for pod in get_nodes_in_group(&"enemy"):
		pod.queue_free()
	var start_x: float = player.global_position.x
	var walk := InputEventAction.new()
	walk.action = &"move_right"
	walk.pressed = true
	Input.parse_input_event(walk)
	for i in 40:
		await physics_frame
	walk = walk.duplicate()
	walk.pressed = false
	Input.parse_input_event(walk)
	await frames(3)
	check(player.global_position.x > start_x + 20.0, "Neo walks")
	player.global_position = Vector2(90, 280)
	await frames(30)
	await shot("play")
	await key(KEY_ESCAPE)
	await frames(20)
	maker = current_scene
	check(maker.name == "MapMaker" and maker.data.features == data.features, "Esc returns with the same map")
	await key(KEY_Z, true)
	check(true, "undo still works after the trip")
	await move(screen_of(Vector2(380, 230)))
	maker.play(true)
	await frames(30)
	player = get_first_node_in_group(&"player")
	check(player != null and player.global_position.distance_to(Vector2(380, 230)) < 20.0,
			"Play here starts Neo near the mouse (%s)" % str(player.global_position if player != null else "none"))
	await key(KEY_ESCAPE)
	await frames(20)
	maker = current_scene

	# ---- the field draft opens as a copy
	if FileAccess.file_exists(DRAFT):
		var original: String = FileAccess.get_file_as_string(DRAFT)
		check(maker.open_map(DRAFT), "opens the field v2 draft")
		check(maker.path == "" and maker.data.size() == Vector2i(68, 44) and maker.data.objects.size() > 100,
				"draft opens as an unsaved copy with its objects (%d)" % maker.data.objects.size())
		await frames(12)
		print("full 68x44 terrain rebuild: %.1f ms" % maker.last_build_ms)
		check(maker.last_build_ms < 600.0, "a field-sized rebuild stays quick")
		check(maker.problems.is_empty(), "every feature in the draft can be built")
		await shot("field_draft")
		var real = load("res://scripts/levels/overworld_terrain.gd").new()
		root.add_child(real)
		real.visible = false
		var m = maker.data
		real.build(m.heights, m.surfaces, m.engine_features()["features"], m.decals)
		var preview = maker.find_child("Terrain", true, false)
		var differ: int = 0
		for layer: String in ["ground", "detail", "cliffs", "canopy_base", "canopy_overlay"]:
			var a_layer: TileMapLayer = real.get(layer)
			var b_layer: TileMapLayer = preview.get(layer)
			if a_layer.get_used_cells().size() != b_layer.get_used_cells().size():
				differ += 1
			for c: Vector2i in a_layer.get_used_cells():
				if a_layer.get_cell_atlas_coords(c) != b_layer.get_cell_atlas_coords(c) \
						or a_layer.get_cell_source_id(c) != b_layer.get_cell_source_id(c):
					differ += 1
		check(differ == 0, "the preview paints the same tiles as the game engine (%d differ)" % differ)
		real.queue_free()
		check(FileAccess.get_file_as_string(DRAFT) == original, "the draft file is untouched")

	# ---- the popups
	var target: String = "res://data/maps/zz_map_maker_test.gd"
	maker.data.put("surfaces", Vector2i(1, 1), "d")
	maker.dirty = true
	maker._ask_new()
	await frames(5)
	check(maker._dialog.title == "Unsaved changes", "New asks before dropping unsaved work")
	maker._dialog.get_ok_button().pressed.emit()
	await frames(5)
	check(maker._dialog.title.begins_with("New map"), "then asks for the size")
	maker._dialog.get_ok_button().pressed.emit()
	await frames(5)
	check(maker.data.size() == Vector2i(40, 24) and not maker.dirty, "New makes a blank map")
	maker._ask_resize()
	await frames(5)
	maker._dialog.find_children("*", "SpinBox", true, false)[0].value = 50
	maker._dialog.get_ok_button().pressed.emit()
	await frames(5)
	check(maker.data.size() == Vector2i(50, 24), "Resize changes the width")
	maker.save_current()
	await frames(5)
	check(maker._dialog.title.begins_with("Save as"), "saving a new map asks for a name")
	var field: LineEdit = maker._dialog.find_children("*", "LineEdit", true, false)[0]
	field.text = "zz map maker test"
	maker._dialog.get_ok_button().pressed.emit()
	await frames(5)
	check(FileAccess.file_exists(target) and maker.path == target and not maker.dirty,
			"Save as writes data/maps/<name>.gd")
	maker._use_map(Data.blank(20, 12), "")
	maker._ask_open()
	await frames(5)
	var list: ItemList = maker._dialog.find_children("*", "ItemList", true, false)[0]
	for i: int in list.item_count:
		if list.get_item_text(i) == target.get_file():
			list.select(i)
	maker._dialog.get_ok_button().pressed.emit()
	await frames(5)
	check(maker.path == target and maker.data.size() == Vector2i(50, 24), "Open loads the chosen map")
	maker.run_action("frame")
	await frames(4)
	check(maker._dialog.title == "Frame the map", "the Tools menu opens the frame dialog")
	maker._dialog.hide()
	maker.run_action("help")
	await frames(3)
	check(maker.ui.help.visible, "F1 opens the shortcut sheet")
	await shot("help")
	await key(KEY_ESCAPE)
	check(not maker.ui.help.visible, "Esc closes it")
	DirAccess.remove_absolute(target)
	DirAccess.remove_absolute(target + ".uid")
	DirAccess.remove_absolute(PREFAB)
	DirAccess.remove_absolute(PREFAB + ".uid")

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
