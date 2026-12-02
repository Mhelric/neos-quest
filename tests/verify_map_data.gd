extends SceneTree
## The map maker's data layer (scripts/tools/map_maker/map_data.gd) and the Dawnhearth
## field v2 draft (data/maps/dawnhearth_field_v2.gd): region copy, paste and clear, prefab
## round trips, the engine's placement rules, the warnings (raised water, waterfalls), id
## migration, and a build of the whole draft with the real terrain engine.
## Headless is fine; nothing is rendered here.

const DRAFT: String = "res://data/maps/dawnhearth_field_v2.gd"
const TMP: String = "user://map_data_test/"
var passed: int = 0
var failed: int = 0
var Data
var Catalog
var Builder


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("PASS ", label)
	else:
		failed += 1
		print("FAIL ", label)


func set_art(kind: String) -> void:
	var script: GDScript = load("res://scripts/levels/overworld_terrain.gd")
	script.set("art", kind)


## A blank map with `rows` painted into one grid, starting at row 0.
func grid(width: int, rows: Array, grid_name: String = "heights", height: int = 0) -> RefCounted:
	var map: RefCounted = Data.blank(width, maxi(height, rows.size()))
	for y: int in rows.size():
		for x: int in width:
			map.put(grid_name, Vector2i(x, y), String(rows[y])[x])
	return map


func warning_texts(map: RefCounted) -> Array:
	return map.shape_warnings().map(func(w: Dictionary) -> String: return String(w["text"]))


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Data = load("res://scripts/tools/map_maker/map_data.gd")
	Catalog = load("res://scripts/tools/map_maker/map_catalog.gd")
	Builder = load("res://scripts/tools/map_maker/map_builder.gd")
	DirAccess.make_dir_recursive_absolute(TMP)

	# ---- regions: crop, paste, clear
	var map: RefCounted = Data.blank(30, 20)
	map.put("heights", Vector2i(5, 5), "1")
	map.put("surfaces", Vector2i(6, 5), "d")
	map.put("surfaces", Vector2i(7, 6), "~")
	map.put("features", Vector2i(8, 6), "W")
	map.decals[Vector2i(6, 6)] = "daisy"
	map.stamps[Vector3i(5, 6, 1)] = {"sheet": "res://assets/tilesets/overworld_16px/overworld_ground_v3_16px.png", "atlas": Vector2i(1, 2)}
	map.objects.append({"id": "tree_oak", "pos": Vector2(100, 120), "extra": {}})
	map.objects.append({"id": "chest", "pos": Vector2(120, 130), "extra": {"flag": "a", "sols": 7}})
	map.objects.append({"id": "tree_pine", "pos": Vector2(400, 300), "extra": {}})
	var clip: RefCounted = map.crop(Rect2i(4, 4, 6, 5))
	check(clip.size() == Vector2i(6, 5) and clip.char_at("heights", Vector2i(1, 1)) == "1"
			and clip.char_at("surfaces", Vector2i(2, 1)) == "d" and clip.char_at("features", Vector2i(4, 2)) == "W"
			and clip.decals.get(Vector2i(2, 2), "") == "daisy" and clip.stamps.has(Vector3i(1, 2, 1)),
			"crop moves the cells of a rectangle to the top-left")
	check(clip.objects.size() == 2 and clip.objects[0]["pos"] == Vector2(100, 120) - Vector2(64, 64)
			and clip.objects[1]["extra"] == {"flag": "a", "sols": 7},
			"crop keeps the objects standing in it, moved with it (and their extra data)")
	clip.objects[1]["extra"]["sols"] = 99
	check(map.objects[1]["extra"]["sols"] == 7, "a cropped copy is independent of the original")
	check(map.objects_in(Rect2(Vector2(80, 100), Vector2(60, 60))).size() == 2 and map.objects_in(Rect2(0, 0, 10, 10)).is_empty(),
			"objects_in finds objects by foot position")

	var target: RefCounted = Data.blank(30, 20)
	target.put("heights", Vector2i(12, 12), "2")        # the clip's blank corner would sit here
	target.put("surfaces", Vector2i(17, 16), "c")       # and its blank opposite corner here
	target.objects.append({"id": "rock_big", "pos": Vector2(210, 210), "extra": {}})
	var covered: Rect2i = target.paste(clip, Vector2i(12, 12))
	check(covered == Rect2i(12, 12, 6, 5), "paste returns the tiles it covered")
	check(target.char_at("heights", Vector2i(12, 12)) == "2" and target.char_at("surfaces", Vector2i(17, 16)) == "c",
			"a transparent paste leaves the land under the clip's blank grass alone")
	check(target.char_at("heights", Vector2i(13, 13)) == "1" and target.char_at("surfaces", Vector2i(14, 13)) == "d"
			and target.char_at("features", Vector2i(16, 14)) == "W" and target.decals.has(Vector2i(14, 14))
			and target.stamps.has(Vector3i(13, 14, 1)),
			"...and writes the clip's own cells on top")
	check(target.objects.size() == 3 and target.objects[1]["pos"] == Vector2(100, 120) - Vector2(64, 64) + Vector2(192, 192),
			"pasted objects keep their place inside the clip")
	var replaced: RefCounted = Data.blank(30, 20)
	replaced.put("heights", Vector2i(12, 12), "2")
	replaced.objects.append({"id": "rock_big", "pos": Vector2(210, 210), "extra": {}})
	replaced.paste(clip, Vector2i(12, 12), {"transparent": false})
	check(replaced.char_at("heights", Vector2i(12, 12)) == "0" and replaced.objects.size() == 2,
			"an opaque paste replaces the whole rectangle, objects included")
	var only_land: RefCounted = Data.blank(30, 20)
	only_land.paste(clip, Vector2i(2, 2), {"objects": false, "stamps": false, "decals": false})
	check(only_land.objects.is_empty() and only_land.stamps.is_empty() and only_land.decals.is_empty()
			and only_land.char_at("heights", Vector2i(3, 3)) == "1", "paste options leave layers out")
	target.clear_region(Rect2i(12, 12, 6, 5))
	check(target.char_at("heights", Vector2i(13, 13)) == "0" and target.decals.is_empty() and target.stamps.is_empty()
			and target.objects.is_empty(), "clear_region resets tiles and removes what stood on them")
	var path: String = TMP + "prefab.gd"
	check(clip.save(path) == OK and Data.load_file(path) != null, "a cropped map saves as a prefab and loads again")
	var again: RefCounted = Data.load_file(path)
	check(again.heights == clip.heights and again.surfaces == clip.surfaces and again.features == clip.features
			and again.decals == clip.decals and again.objects == clip.objects and again.stamps == clip.stamps,
			"the prefab round trip is exact")

	# ---- bridges follow the art
	var bridges: RefCounted = Data.blank(20, 12)
	for c: Vector2i in [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2),
			Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3)]:
		bridges.put("features", c, "B")                       # 4 x 3
	for c: Vector2i in [Vector2i(8, 1), Vector2i(9, 1), Vector2i(10, 1), Vector2i(8, 2), Vector2i(9, 2), Vector2i(10, 2),
			Vector2i(8, 3), Vector2i(9, 3), Vector2i(10, 3), Vector2i(8, 4), Vector2i(9, 4), Vector2i(10, 4)]:
		bridges.put("features", c, "B")                       # 3 x 4
	for c: Vector2i in [Vector2i(14, 1), Vector2i(15, 1), Vector2i(16, 1), Vector2i(17, 1), Vector2i(18, 1), Vector2i(14, 2),
			Vector2i(15, 2), Vector2i(16, 2), Vector2i(17, 2), Vector2i(18, 2)]:
		bridges.put("features", c, "B")                       # 5 x 2 (classic)
	var oks: Array = bridges.bridge_blocks().map(func(b: Dictionary) -> bool: return b["ok"])
	check(oks == [true, true, false], "v3 art builds the 4x3 and 3x4 bridges, not the old 5x2 %s" % [oks])
	set_art("v2")
	oks = bridges.bridge_blocks().map(func(b: Dictionary) -> bool: return b["ok"])
	check(oks == [false, true, true], "classic art builds 5x2 and 3x4 instead %s" % [oks])
	set_art("v3")

	# ---- the engine's rules before the engine sees them
	var flat: RefCounted = Data.blank(20, 12)
	flat.put("features", Vector2i(3, 3), "S")
	flat.put("features", Vector2i(8, 3), "W")
	flat.put("features", Vector2i(8, 6), "G")
	check(flat.engine_features()["problems"].size() == 3, "stairs on flat ground, a 1-wide fall and a cave without a cliff are problems")
	var cliff: RefCounted = grid(20, ["11111111111111111111", "11111111111111111111", "11111111111111111111"], "heights", 12)
	cliff.put("features", Vector2i(4, 2), "S")
	cliff.put("features", Vector2i(5, 2), "S")
	cliff.put("features", Vector2i(10, 2), "W")
	cliff.put("features", Vector2i(11, 2), "W")
	cliff.put("features", Vector2i(16, 2), "X")
	check(cliff.engine_features()["problems"].is_empty(), "stairs, a 2-wide fall and a cracked wall on a plain cliff all fit")

	# ---- raised water and waterfalls
	var pond: RefCounted = grid(20, ["11111111111111111111", "11111111111111111111", "11111111111111111111", "11111111111111111111",
			"11111111111111111111", "11111111111111111111"], "heights", 14)
	pond.put("surfaces", Vector2i(5, 2), "~")
	pond.put("surfaces", Vector2i(6, 2), "~")
	pond.put("surfaces", Vector2i(5, 3), "~")
	pond.put("surfaces", Vector2i(6, 3), "~")
	check(warning_texts(pond).is_empty(), "water in the middle of a terrace is fine (no 'isn't drawn' warning)")
	var edge: RefCounted = grid(20, ["11111111111111111111", "11111111111111111111", "11111111111111111111"], "heights", 14)
	edge.put("surfaces", Vector2i(5, 2), "~")
	edge.put("surfaces", Vector2i(6, 2), "~")
	check(warning_texts(edge).any(func(t: String) -> bool: return t.contains("cliff edge")), "water on the cliff's lip is warned about")
	var dry: RefCounted = grid(20, ["11111111111111111111", "11111111111111111111", "11111111111111111111"], "heights", 14)
	dry.put("features", Vector2i(8, 2), "W")
	dry.put("features", Vector2i(9, 2), "W")
	check(warning_texts(dry).any(func(t: String) -> bool: return t.contains("no water above")),
			"a waterfall with no stream behind it is warned about")
	dry.put("surfaces", Vector2i(8, 1), "~")
	dry.put("surfaces", Vector2i(9, 1), "~")
	check(not warning_texts(dry).any(func(t: String) -> bool: return t.contains("no water above") or t.contains("cliff edge")),
			"with a stream above it the waterfall is fine, and its own lip isn't flagged")

	# ---- old object ids load as today's
	var legacy: RefCounted = Data.from_constants({"HEIGHTS": PackedStringArray(["000"] + []), "SURFACES": PackedStringArray(["..."]),
			"FEATURES": PackedStringArray(["..."]), "MAP_MAKER": 1,
			"OBJECTS": [["fence_picket", Vector2(8, 14), {}], ["fence_rail", Vector2(24, 14), {}], ["tree_oak", Vector2(8, 40), {}]]})
	check(legacy != null and legacy.objects.map(func(o: Dictionary) -> String: return o["id"]) == ["fence", "fence", "tree_oak"],
			"old fence ids load as the new fence")

	# ---- the Dawnhearth draft
	var draft: RefCounted = Data.load_file(DRAFT)
	check(draft != null and draft.size() == Vector2i(68, 44), "the field v2 draft loads at 68 x 44")
	if draft == null:
		print("RESULT %d passed, %d failed" % [passed, failed])
		print("DONE")
		quit(1)
		return
	var info: Dictionary = draft.engine_features()
	check(info["problems"].is_empty(), "every feature of the draft can be built %s" % [info["problems"]])
	check(info["caves"].size() == 1, "the draft has its one cave mouth (drawn by the tool)")
	var texts: Array = warning_texts(draft)
	check(texts.is_empty(), "the draft has no shape warnings %s" % [texts.slice(0, 3)])
	var missing: Array = []
	var olds: int = 0
	var crops: int = 0
	var starts: int = 0
	var flags: Dictionary = {}
	for o: Dictionary in draft.objects:
		if Catalog.entry(String(o["id"])).is_empty():
			missing.append(o["id"])
		if String(o["id"]) in ["fence_picket", "fence_rail"]:
			olds += 1
		if String(o["id"]).begins_with("crop_"):
			crops += 1
		if o["id"] == "neo_start":
			starts += 1
		if o["id"] == "chest":
			flags[String(o["extra"].get("flag", ""))] = true
		if not Rect2(Vector2.ZERO, Vector2(draft.size() * 16) + Vector2(1, 1)).has_point(o["pos"]):
			missing.append("outside:" + String(o["id"]))
	check(missing.is_empty(), "every object id of the draft is in the catalog %s" % [missing.slice(0, 6)])
	check(olds == 0 and crops >= 40 and starts == 1 and flags.size() == 4,
			"no old fences, %d crops, one start, four chests with their own flags" % crops)
	check(draft.objects.any(func(o: Dictionary) -> bool: return o["id"] == "garden_gate")
			and draft.objects.any(func(o: Dictionary) -> bool: return o["id"] == "woods_gate")
			and draft.objects.filter(func(o: Dictionary) -> bool: return o["id"] == "fence").size() >= 30,
			"the garden has its gate and fence, and the east road its woods gate")
	var stream: int = 0
	for y: int in range(0, 4):
		stream += 1 if draft.char_at("surfaces", Vector2i(19, y)) == "~" and draft.char_at("heights", Vector2i(19, y)) == "2" else 0
	check(stream >= 3 and draft.char_at("features", Vector2i(19, 3)) == "W", "a stream runs on the level-2 spur into the waterfall's lip")
	var forest: int = 0
	var soil: int = 0
	for y: int in draft.size().y:
		forest += String(draft.heights[y]).count("T")
		soil += String(draft.surfaces[y]).count("t")
	check(forest > 400 and soil >= 50, "thick forest borders (%d forest cells) and a tilled garden (%d soil cells)" % [forest, soil])
	var blocks: Array = draft.bridge_blocks()
	check(blocks.size() == 2 and blocks.all(func(b: Dictionary) -> bool: return b["ok"])
			and blocks.map(func(b: Dictionary) -> Vector2i: return b["block"]).has(Vector2i(4, 3)),
			"the lane crosses the stream on a 4x3 bridge, the islet on a 3x4")

	# ---- the real engine builds it
	var world := Node2D.new()
	root.add_child(world)
	var terrain = Builder.terrain(world, draft, info)
	check(terrain.errors.is_empty() and terrain.falls.size() == 1 and terrain.falls[0]["rows"] == 4
			and terrain.bridges.size() == 2 and terrain._forest_nodes.size() > 100,
			"the draft builds: one 4-row fall, two bridges, %d planted trees %s" % [terrain._forest_nodes.size(), terrain.errors])
	check(terrain.ground.get_cell_source_id(Vector2i(19, 2)) == 2 and terrain.height_at(Vector2(19 * 16 + 8, 2 * 16 + 8)) == -1,
			"the stream up on the wall is water")
	check(terrain.ground.get_cell_source_id(Vector2i(6, 23)) == 4, "the garden bed is tilled soil")
	world.queue_free()

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
