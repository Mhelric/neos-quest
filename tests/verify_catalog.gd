extends SceneTree
## The map maker's sprite catalog and object builder (docs/map_maker_v2_contract.md, F2).
## Checks the catalog API and the contract ids, every entry (sheet, region, frames, pivot,
## schema), that every sprite sheet in the project has an entry (so a new sheet shows up
## after slice_sheets.gd), the slicer's file, the fence, the gates, the planted crops, and
## builds the whole catalog both as editor pictures and as real play nodes.
## Screenshot: tests/shots/catalog_all.png (every sprite at 1x), when run with a window.
## The scripts are load()ed at run time: when this script compiles the autoloads (Dialogue,
## GameState) don't exist yet, and the builder's classes use them.

const OUT: String = "res://tests/shots/"
const KINDS: Array[String] = ["prop", "decor", "crop", "grass", "bush", "breakable", "chest", "sign",
		"bench", "fence", "garden_gate", "woods_gate", "building", "peapod", "spawn"]
const FIELD_TYPES: Array[String] = ["int", "string", "text", "bool", "choice"]
var passed: int = 0
var failed: int = 0
var Catalog
var Builder
var MapData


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


## True when `n` is (or extends) the script class `class_label`.
func is_class_named(n: Object, class_label: String) -> bool:
	var s: Script = n.get_script()
	while s != null:
		if s.get_global_name() == StringName(class_label):
			return true
		s = s.get_base_script()
	return false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	Catalog = load("res://scripts/tools/map_maker/map_catalog.gd")
	Builder = load("res://scripts/tools/map_maker/map_builder.gd")
	MapData = load("res://scripts/tools/map_maker/map_data.gd")
	var all: Dictionary = Catalog.entries()
	print("catalog: %d entries in %d groups" % [all.size(), Catalog.groups().size()])
	_api(all)
	_every_entry(all)
	_coverage(all)
	_slicer()
	_fence_and_gates()
	await _pictures(all)
	await _play(all)
	await _contact_sheet(all)
	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)


# ------------------------------------------------------------------------ API

func _api(all: Dictionary) -> void:
	check(all.size() > 250, "the catalog is big: %d entries" % all.size())
	for id: String in ["fence", "garden_gate", "woods_gate", "tall_grass", "chest", "sign", "lamppost",
			"neo_start", "bench_front", "bench_back", "bench_side", "peapod_classic", "peapod_acorn",
			"tree_oak", "tree_pine", "building_arthurs_house", "building_village_inn"]:
		check(all.has(id), "contract id %s exists" % id)
	var crops: int = 0
	for crop: String in ["cabbage", "carrot", "wheat", "turnip"]:
		for stage: int in 3:
			crops += 1 if all.has("crop_%s_%d" % [crop, stage]) else 0
	check(crops == 12, "all 12 crop sprites exist")
	check(not all.has("fence_picket") and not all.has("fence_rail") and not all.has("veggie_cabbage"),
			"the old fences and crop beds are gone from the palette")
	check(Catalog.migrate_id("fence_picket") == "fence" and Catalog.migrate_id("fence_rail") == "fence"
			and Catalog.migrate_id("tree_oak") == "tree_oak", "migrate_id maps old ids and leaves the others")
	check(Catalog.entry("fence_rail")["id"] == "fence" and Catalog.entry("veggie_carrot")["id"] == "crop_carrot_2",
			"entry() finds the replacement of an old id")
	check(Catalog.entry("no_such_thing").is_empty(), "an unknown id gives an empty entry")

	var groups: Array[String] = Catalog.groups()
	var seen: Dictionary = {}
	for e: Dictionary in all.values():
		seen[String(e["group"])] = true
	check(groups.size() == seen.size() and groups.size() >= 18, "groups() lists every group once (%d)" % groups.size())
	check(groups[0] == "Start" and groups.find("Buildings") < groups.find("Characters"), "groups come in the display order")
	check(groups.has(Catalog.LEGACY_GROUP) and groups.find(Catalog.LEGACY_GROUP) > groups.find("Effects"),
			"the legacy 64 px group comes last")
	for g: String in groups:
		if Catalog.ids_in(g).is_empty():
			check(false, "group %s has entries" % g)

	check(Catalog.search("fence").has("fence") and Catalog.search("crop cabbage").size() == 3,
			"search finds the fence and the three cabbages")
	check(Catalog.search("TREE").has("tree_oak") and Catalog.search("tree oak").size() >= 1, "search ignores case")
	check(Catalog.search("lily").size() >= 1 and Catalog.search("butterfly").size() >= 2, "search finds the water and ambient strips")
	check(Catalog.search("zzzzqq").is_empty(), "search finds nothing for nonsense")
	check(Catalog.search("peapod").size() >= 8, "search peapod finds the enemies and their sheets (%d)" % Catalog.search("peapod").size())
	check(Catalog.search("farm").has("crop_carrot_1") and Catalog.search("farm").has("fence"), "group tags are searched")
	check(Catalog.frame_textures(Catalog.entry("tree_oak")).size() == 4 and Catalog.frame_textures(Catalog.entry("sign")).size() == 1,
			"frame_textures gives one texture per frame")
	var woods: Dictionary = Catalog.entry("woods_gate")
	var hit: Rect2 = Catalog.bounds(woods, Vector2(100, 100))
	check(hit.has_point(Vector2(100, 130)) and hit.has_point(Vector2(100, 70)) and not hit.has_point(Vector2(140, 100)),
			"a gate is picked by its hit box, not its first frame")
	var bounds: Rect2 = Catalog.bounds(Catalog.entry("tree_oak"), Vector2(64, 64))
	check(bounds.position == Vector2(48, 24) and bounds.size == Vector2(32, 40), "bounds() is the sprite box around the foot")
	check((Catalog.entry("chest")["schema"] as Array).size() == 2 and (Catalog.entry("sign")["schema"] as Array).size() == 1
			and (Catalog.entry("building_arthurs_house")["schema"] as Array).size() == 1
			and (Catalog.entry("tree_oak")["schema"] as Array).is_empty(), "schemas: chest, sign and buildings have fields")


# ------------------------------------------------------------------ entries

func _every_entry(all: Dictionary) -> void:
	var bad: PackedStringArray = PackedStringArray()
	var kinds_seen: Dictionary = {}
	for id: String in all:
		var e: Dictionary = all[id]
		kinds_seen[e["kind"]] = true
		for key: String in ["id", "group", "label", "kind", "sheet", "region", "pivot", "frames", "fps", "base",
				"base_y", "material", "tags", "solid", "schema"]:
			if not e.has(key):
				bad.append("%s lacks %s" % [id, key])
		if e["id"] != id or String(e["label"]).strip_edges() == "":
			bad.append("%s has a bad id or label" % id)
		if not KINDS.has(String(e["kind"])):
			bad.append("%s has the unknown kind %s" % [id, e["kind"]])
		if not ResourceLoader.exists(String(e["sheet"])):
			bad.append("%s: the sheet is missing" % id)
			continue
		var tex: Texture2D = load(e["sheet"]) as Texture2D
		var r: Rect2 = e["region"]
		var span := Rect2(r.position, Vector2(r.size.x * maxi(int(e["frames"]), 1), r.size.y))
		if r.size.x < 1.0 or r.size.y < 1.0 or r.position.x < 0.0 or r.position.y < 0.0 \
				or span.end.x > tex.get_width() + 0.01 or span.end.y > tex.get_height() + 0.01:
			bad.append("%s: region %s x %d frames doesn't fit the %s sheet" % [id, r, e["frames"], tex.get_size()])
		var pivot: Vector2 = e["pivot"]
		if pivot.x < 0.0 or pivot.x > r.size.x or pivot.y < 0.0 or pivot.y > r.size.y + 0.01:
			bad.append("%s: the pivot %s is outside the sprite" % [id, pivot])
		if e.has("atlas") and not ResourceLoader.exists(String(e["atlas"])):
			bad.append("%s: the atlas is missing" % id)
		if (e["base"] as Vector2).x < 0.0 or (e["base"] as Vector2).y < 0.0 or float(e["fps"]) <= 0.0:
			bad.append("%s: a negative size or no speed" % id)
		if bool(e["solid"]) != ((e["base"] as Vector2).x > 0.0 and (e["base"] as Vector2).y > 0.0):
			bad.append("%s: solid doesn't match the base" % id)
		for f: Variant in e["schema"]:
			var field: Dictionary = f
			if not (field.has("key") and field.has("label") and FIELD_TYPES.has(String(field.get("type", "")))
					and field.has("default")):
				bad.append("%s: a bad schema field %s" % [id, field])
		if (e["tags"] as PackedStringArray).is_empty():
			bad.append("%s has no tags" % id)
	for line: String in bad:
		print("  ", line)
	check(bad.is_empty(), "every entry is complete and fits its sheet (%d problems)" % bad.size())
	check(kinds_seen.size() >= 11, "the catalog uses %d kinds" % kinds_seen.size())
	var ids: Array = all.keys()
	var unique: Dictionary = {}
	for id: Variant in ids:
		unique[String(id).to_lower()] = true
	check(unique.size() == ids.size(), "ids are unique even ignoring case")


## Every sprite sheet of the project is shown by some entry (or is deliberately skipped).
func _coverage(all: Dictionary) -> void:
	var shown: Dictionary = {}
	for e: Dictionary in all.values():
		shown[String(e["sheet"])] = true
		if e.has("atlas"):
			shown[String(e["atlas"])] = true
	var missing: PackedStringArray = PackedStringArray()
	var expected: Array[String] = Catalog.expected_sheets()
	for sheet: String in expected:
		if not shown.has(sheet):
			missing.append(sheet)
	for sheet: String in missing:
		print("  no entry shows ", sheet, "  (run slice_sheets.gd, or add it to Catalog.SKIP with a reason)")
	check(missing.is_empty() and expected.size() > 100, "every sprite sheet has an entry (%d sheets, %d missing)" % [expected.size(), missing.size()])
	var legacy: int = 0
	for e: Dictionary in all.values():
		legacy += 1 if e["group"] == Catalog.LEGACY_GROUP else 0
	check(legacy >= 30, "the old 64 px art is listed too (%d sprites)" % legacy)
	var named: int = 0
	for e: Dictionary in all.values():
		if e["group"] == Catalog.LEGACY_GROUP and not String(e["label"]).contains(" Props ") and not String(e["label"]).begins_with("Arthurs "):
			named += 1
	check(named >= 40 and Catalog.search("training dummy").size() == 1 and Catalog.search("blacksmith forge").size() >= 1,
			"the old props have their real names (%d named)" % named)
	var cast: int = Catalog.ids_in("Characters").size()
	check(cast >= 20 and Catalog.ids_in("Enemies").size() >= 12 and Catalog.ids_in("Water life").size() >= 8
			and Catalog.ids_in("Ambient").size() >= 6 and Catalog.ids_in("Items").size() >= 8,
			"characters (%d), enemies, water life, ambient and items are all there" % cast)
	check(all.has("char_neo_walk") and all.has("char_arthur_idle") and all.has("char_ira_idle") and all.has("char_andres_idle")
			and all.has("char_ari_whisp_idle"), "Neo, Arthur, Ira, Andres and Ari are placeable")
	check((all["char_neo_walk"]["region"] as Rect2).size == Vector2(32, 32) and int(all["char_neo_walk"]["frames"]) >= 4,
			"a character shows its walk loop (first row, every frame)")
	var newest_ok: bool = not all.has("char_neo_walk_v2") and not all.has("char_neo_walk_32x32")
	check(newest_ok, "only the newest version of a character sheet is listed")


func _slicer() -> void:
	var data: Dictionary = SpriteSheetLoader.load_json(Catalog.SPRITES_JSON)
	check(data.get("version", 0) == 1 and data.get("sheets", {}).size() >= 3, "sprites.json lists the sliced sheets")
	var rects: int = 0
	var bad: int = 0
	for sheet: String in data["sheets"]:
		var tex: Texture2D = load(sheet) as Texture2D
		for s: Dictionary in data["sheets"][sheet]["sprites"]:
			rects += 1
			if s["w"] < 3 or s["h"] < 3 or s["x"] < 0 or s["y"] < 0 or s["x"] + s["w"] > tex.get_width() or s["y"] + s["h"] > tex.get_height():
				bad += 1
	check(rects >= 30 and bad == 0, "every sliced sprite fits its sheet (%d sprites, %d bad)" % [rects, bad])
	var slicer = load("res://scripts/tools/map_maker/slice_sheets.gd")
	var img: Image = Image.create(40, 20, false, Image.FORMAT_RGBA8)
	for y: int in range(2, 12):
		for x: int in range(2, 10):
			img.set_pixel(x, y, Color.WHITE)
	for y: int in range(4, 8):
		for x: int in range(11, 14):                # one empty pixel between: still part of the first sprite
			img.set_pixel(x, y, Color.WHITE)
	for y: int in range(3, 10):
		for x: int in range(25, 33):
			img.set_pixel(x, y, Color.WHITE)
	img.set_pixel(38, 18, Color.WHITE)             # a speck
	var boxes: Array[Rect2i] = slicer.slice(img)
	check(boxes.size() == 2 and boxes[0] == Rect2i(2, 2, 12, 10) and boxes[1] == Rect2i(25, 3, 8, 7),
			"the slicer joins pieces one pixel apart, splits the rest and drops specks")
	check(Catalog.sheet_is_handled(Catalog.OW + "anim_oak_tree_4f.png") and Catalog.sheet_is_handled(Catalog.PLACEHOLDER + "neo_walk_32x32.png")
			and Catalog.sheet_is_handled(Catalog.OW + "overworld_ground_v3_16px.png") and not Catalog.sheet_is_handled(Catalog.VILLAGE + "village_props_static_16px.png")
			and not Catalog.sheet_is_handled("res://assets/tilesets/arthurs_yard_props.png"),
			"strips, character grids and terrain are left to other code; props are sliced")


# ------------------------------------------------------------ fence and gates

func _fence_and_gates() -> void:
	var data: RefCounted = MapData.blank(20, 12)
	for x: int in range(2, 7):
		for y: int in [2, 5]:
			if not (y == 2 and x in [4, 5]):
				data.objects.append({"id": "fence" if x != 3 else "fence_picket", "pos": Vector2(x * 16 + 8, y * 16 + 14), "extra": {}})
	for y: int in [3, 4]:
		for x: int in [2, 6]:
			data.objects.append({"id": "fence", "pos": Vector2(x * 16 + 8, y * 16 + 14), "extra": {}})
	var cells: Dictionary = Builder.fence_cells(data, "fence")
	check(cells.size() == 12, "old and new fence ids count as one fence (%d tiles)" % cells.size())
	check(Builder.fence_cells(data, "fence_rail").size() == 12, "asking by an old id finds the same fence")
	check(Builder.fence_index(cells, Vector2i(2, 2)) == (2 | 8), "the corner piece joins south and east")
	check(Builder.fence_index(cells, Vector2i(6, 5)) == (1 | 4), "the other corner joins north and west")
	check(Builder.fence_index(cells, Vector2i(4, 5)) == (4 | 8), "a straight run joins west and east")
	check(Builder.fence_index(cells, Vector2i(2, 3)) == (1 | 2), "a side joins north and south")
	check(Builder.fence_index(cells, Vector2i(3, 2)) == 4, "the end of a run joins one side")
	check(Builder.fence_index(cells, Vector2i(10, 10)) == 0, "a lone post joins nothing")
	check(Builder.fence_region(0) == Rect2(0, 0, 16, 16) and Builder.fence_region(12) == Rect2(0, 48, 16, 16)
			and Builder.fence_region(15) == Rect2(48, 48, 16, 16), "pieces sit at (idx % 4, idx / 4) of the sheet")
	check(Builder.fence_column(cells, Vector2i(4, 5)) == 0, "the old fence_column still answers for the old tests")
	var gate: Dictionary = Catalog.entry("garden_gate")
	var woods: Dictionary = Catalog.entry("woods_gate")
	check(String(gate["sheet"]).ends_with("anim_garden_gate_v3_5f.png") and String(woods["sheet"]).ends_with("anim_woods_gate_v3_5f.png"),
			"both gates use the v3 sheets")
	check(Vector2(gate["snap_offset"]) == Vector2(16, 14) and Vector2(woods["snap_offset"]) == Vector2(8, 0)
			and bool(gate["cell"]) and bool(woods["cell"]), "gates snap to the tile grid")


# ------------------------------------------------------------------- pictures

## One object of every entry, spread on a grid.
func _everything(all: Dictionary) -> RefCounted:
	var data: RefCounted = MapData.blank(160, 120)
	var i: int = 0
	for id: String in all:
		var col: int = i % 24
		var row: int = i / 24
		data.objects.append({"id": id, "pos": Vector2(40 + col * 96, 80 + row * 96), "extra": {}})
		i += 1
	return data


func _pictures(all: Dictionary) -> void:
	var data: RefCounted = _everything(all)
	var root_node := Node2D.new()
	root_node.y_sort_enabled = true
	root.add_child(root_node)
	Builder.pictures(root_node, data)
	await frames(2)
	check(root_node.get_child_count() == all.size(), "the editor view shows one picture per entry (%d)" % root_node.get_child_count())
	var still: int = 0
	for n: Node in root_node.get_children():
		still += 1 if n is AnimatedSprite2D else 0
	check(still == 0, "pictures are still by default")
	root_node.queue_free()
	await frames(2)
	var live := Node2D.new()
	root.add_child(live)
	Builder.pictures(live, data, true)
	await frames(3)
	var looping: int = 0
	for n: Node in live.get_children():
		looping += 1 if n is AnimatedSprite2D and (n as AnimatedSprite2D).is_playing() else 0
	check(looping >= 100, "with animation on, frame strips loop (%d)" % looping)
	var lamp: Dictionary = Catalog.entry("lamppost")
	var a: AnimatedSprite2D = Builder.animated_picture(lamp, Vector2(5, 7))
	check(a.sprite_frames.get_frame_count(&"play") == 4 and a.offset == -(lamp["pivot"] as Vector2) and a.position == Vector2(5, 7),
			"a looping picture has every frame, the foot pivot and the position")
	check(Builder.sprite_frames(lamp) == Builder.sprite_frames(lamp), "frames are built once per entry")
	live.queue_free()
	await frames(2)
	# A building shows its closed door; a woods gate is the real gate node.
	var b := Node2D.new()
	root.add_child(b)
	var one: RefCounted = MapData.blank(20, 12)
	one.objects.append({"id": "building_arthurs_house", "pos": Vector2(120, 160), "extra": {}})
	one.objects.append({"id": "woods_gate", "pos": Vector2(250, 40), "extra": {}})
	Builder.pictures(b, one)
	var house: Sprite2D = b.get_child(0) as Sprite2D
	check(house != null and house.get_child_count() == 1 and house.get_child(0).name == "Door", "a building picture carries its closed door")
	var gate_node: Node = b.get_child(1)
	check(is_class_named(gate_node, "WoodsGate") and String(gate_node.sheet.resource_path).ends_with("anim_woods_gate_v3_5f.png"),
			"the editor's woods gate is the real node with the v3 sheet")
	b.queue_free()
	await frames(2)


# ----------------------------------------------------------------------- play

func _of_class(parent: Node, class_label: String) -> Array[Node]:
	var out: Array[Node] = []
	for n: Node in parent.get_children():
		if is_class_named(n, class_label):
			out.append(n)
	return out


func _play(all: Dictionary) -> void:
	var level := Node2D.new()
	level.name = "TestLevel"
	level.y_sort_enabled = true
	root.add_child(level)
	var data: RefCounted = _everything(all)
	Builder.play_objects(level, data)
	await frames(4)
	var skipped: int = 1                     # neo_start becomes the spawn marker, not an object
	check(level.get_child_count() >= all.size() - skipped, "play mode builds something for every entry (%d nodes)" % level.get_child_count())
	check(_of_class(level, "OverworldChest").size() == 1, "the chest is a real chest")
	check(_of_class(level, "Signpost").size() >= 1, "the sign is a real sign")
	check(_of_class(level, "FenceGate").size() == 1 and _of_class(level, "WoodsGate").size() == 1, "the gates are real gates")
	var fg: Node = _of_class(level, "FenceGate")[0]
	var wg: Node = _of_class(level, "WoodsGate")[0]
	check(fg.sheet.resource_path.ends_with("anim_garden_gate_v3_5f.png") and wg.sheet.resource_path.ends_with("anim_woods_gate_v3_5f.png"),
			"the gates were built with the v3 art")
	var grass: Node = null
	for n: Node in _of_class(level, "Breakable"):
		if String(n.name).begins_with("TallGrass"):
			grass = n
	check(grass != null and grass.anim_sheet.resource_path.ends_with("anim_tall_grass_v3_4f.png")
			and grass.broken_region == Rect2(16, 0, 16, 16) and grass.atlas.resource_path.ends_with("tall_grass_v3_16px.png"),
			"tall grass sways with the v3 strip and falls to the cut stubble")
	var houses: int = 0
	for n: Node in level.get_children():
		if n.name.begins_with("Building"):
			houses += 1
			var door: Node = n.get_node_or_null("Door")
			check(door != null and door.lines.size() == 1 and door.lines[0] == "The door is locked." and door.get_node_or_null("InteractZone") != null,
					"a building's door is a readable sign")
			break
	check(houses == 1, "a building was built")
	var crop: Node = level.find_child("CropCabbage1", false, false)
	check(crop != null and crop is Node2D and not (crop is StaticBody2D) and crop.get_child_count() == 1,
			"a crop is a plain picture you can walk through")
	var coin: Node = level.find_child("ItemSol", false, false)
	check(coin != null and coin.get_child(0) is AnimatedSprite2D, "a Sol coin loops")
	var crate: Node = level.find_child("Crate", false, false)
	check(crate != null and is_class_named(crate, "Breakable"), "a crate still breaks")
	var well: Node = level.find_child("VillageWell", false, false)
	check(well != null and well.base_size == Vector2(26, 8), "the well is solid")
	var kit: Node = level.find_child("BridgekitStoneArchBridgeH", false, false)
	check(kit != null and kit is Node2D and not (kit is StaticBody2D), "bridge kit pieces are walk-through pictures")
	var forge: Node = level.find_child("InteriorForgeChimneyFull", false, false)
	check(forge != null and forge.base_size == Vector2(40, 12), "interior props keep their collision")
	level.queue_free()
	await frames(2)

	# Chest and sign take their settings from the object's extra data.
	var settings := Node2D.new()
	root.add_child(settings)
	var d: RefCounted = MapData.blank(20, 12)
	d.objects.append({"id": "chest", "pos": Vector2(40, 40), "extra": {"flag": "my_chest", "sols": 77}})
	d.objects.append({"id": "chest", "pos": Vector2(80, 40), "extra": {}})
	d.objects.append({"id": "sign", "pos": Vector2(120, 40), "extra": {"lines": "First line\nSecond line"}})
	d.objects.append({"id": "sign", "pos": Vector2(160, 40), "extra": {"lines": ["One", "Two", "Three"]}})
	d.objects.append({"id": "building_village_inn", "pos": Vector2(220, 120), "extra": {"locked_note": "Closed for soup.\nBack at noon."}})
	Builder.play_objects(settings, d)
	await frames(2)
	var chests: Array[Node] = _of_class(settings, "OverworldChest")
	check(chests.size() == 2 and chests[0].flag == &"my_chest" and chests[0].sols == 77 and chests[1].sols == 20
			and String(chests[1].flag).begins_with("map_chest_"), "chest flag and Sols come from the extra data")
	var texts: Array = []
	for s: Node in _of_class(settings, "Signpost"):
		texts.append(s.lines.size())
	check(texts == [2, 3], "sign text may be one text or a list: %s" % [texts])
	var inn: Node = settings.find_child("Building", false, false)
	check(inn != null and inn.get_node("Door").lines.size() == 2, "the door note takes its lines from the building's settings")
	settings.queue_free()
	await frames(2)

	# The fence in play: every piece a solid body, a post per piece and a rail arm per join.
	var fenced := Node2D.new()
	root.add_child(fenced)
	var f: RefCounted = MapData.blank(20, 12)
	for x: int in range(2, 8):
		f.objects.append({"id": "fence", "pos": Vector2(x * 16 + 8, 3 * 16 + 14), "extra": {}})
	f.objects.append({"id": "fence", "pos": Vector2(2 * 16 + 8, 4 * 16 + 14), "extra": {}})
	f.objects.append({"id": "fence", "pos": Vector2(18 * 16 + 8, 9 * 16 + 14), "extra": {}})
	Builder.play_objects(fenced, f)
	await frames(2)
	var bodies: Array[Node] = []
	for n: Node in fenced.get_children():
		if n is StaticBody2D:
			bodies.append(n)
	check(bodies.size() == 8 and bodies[0].is_in_group(&"fence"), "every fence piece is a solid body in the fence group")
	var run_shapes: int = 0
	for i: int in 6:
		run_shapes += bodies[i].find_children("*", "CollisionShape2D", false, false).size()
	check(run_shapes == 6 + 5 + 5 + 1, "a run has a post per piece and a rail arm per join (%d shapes)" % run_shapes)
	fenced.queue_free()
	await frames(2)


# --------------------------------------------------------------- contact sheet

## Every sprite once at 1x on a green board, to look at.
func _contact_sheet(all: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var width: int = 1700
	var view := SubViewport.new()
	view.size = Vector2i(width, 2400)
	view.transparent_bg = false
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(view)
	var back := ColorRect.new()
	back.color = Color("#8fc774")
	back.size = Vector2(view.size)
	view.add_child(back)
	var x: float = 4.0
	var y: float = 4.0
	var row_h: float = 0.0
	var current_group: String = ""
	for id: String in all:
		var e: Dictionary = all[id]
		if e["group"] == Catalog.LEGACY_GROUP:
			continue
		var s: Sprite2D = Builder.picture(e, Vector2.ZERO)
		var size: Vector2 = (e["region"] as Rect2).size
		if x + size.x + 4 > width or e["group"] != current_group:
			if e["group"] != current_group:
				current_group = e["group"]
				var tag := Label.new()
				tag.text = current_group
				tag.add_theme_font_size_override("font_size", 11)
				tag.add_theme_color_override("font_color", Color.WHITE)
				tag.add_theme_color_override("font_shadow_color", Color.BLACK)
				x = 4.0
				y += row_h + 4.0
				tag.position = Vector2(4, y)
				view.add_child(tag)
				y += 16.0
			else:
				x = 4.0
				y += row_h + 4.0
			row_h = 0.0
		s.position = Vector2(x, y) + (e["pivot"] as Vector2)
		view.add_child(s)
		x += size.x + 6.0
		row_h = maxf(row_h, size.y)
	view.size = Vector2i(width, int(y + row_h + 8.0))
	back.size = Vector2(view.size)
	await frames(4)
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(OUT + "catalog_all.png")
	view.queue_free()
