extends RefCounted
## Everything the map maker can place as an object.
##
## An entry: {id, group, label, kind, sheet, region (the FIRST frame), pivot (the foot
## inside the region), frames, fps, base (collision size), base_y, material,
## tags (PackedStringArray, searched), solid (bool), schema (the inspector's fields),
## hit (optional Rect2 around the origin used for picking; default = the sprite box)}.
## Optional: cell (snaps to the tile grid), snap_offset (cell corner -> origin), scatter
## (px between copies while dragging), glow, spec, broken, atlas, flat, row, cover (a Rect2
## of the sheet this entry stands for, so the slicer leaves it alone).
## `kind` picks how play mode builds it (map_builder.gd):
##   prop (AtlasProp: collision, hit material, animated strip), decor (a picture, animated
##   when it has frames, solid when `base` is set), crop, grass, bush, breakable, chest, sign,
##   bench, fence, garden_gate, woods_gate, building, peapod, spawn.
## schema = [{key, label, type: "int"|"string"|"text"|"bool"|"choice", default, choices, min, max}],
## stored in the object's `extra` dictionary.
##
## Where the entries come from, in order: the curated lists below (behaviour, collision, names),
## every other animated strip found by name (anim_*_Nf.png), the character, enemy, item and
## effect sheets found by their cell size (name_32x32.png), and data/map_maker/sprites.json,
## written by slice_sheets.gd, which cuts every remaining static sheet into its sprites.

const OW: String = "res://assets/tilesets/overworld_16px/"
const VILLAGE: String = "res://assets/tilesets/village_16px/"
const BUILDINGS: String = "res://assets/tilesets/buildings_16px/"
const INTERIOR: String = "res://assets/tilesets/interior_16px/"
const WATER: String = "res://assets/tilesets/water_16px/"
const AMBIENT: String = "res://assets/sprites/ambient_16px/"
const PLACEHOLDER: String = "res://assets/r0_placeholder/"
const UI: String = "res://assets/ui/"
const SPRITES_JSON: String = "res://data/map_maker/sprites.json"
const LEGACY_NAMES: String = "res://data/map_maker/legacy_names.json"
const FENCE_SHEET: String = OW + "fence_v3_16px.png"
const DOOR_SHEET: String = BUILDINGS + "arthurs_house_door_16px.png"

## Folders whose sheets the catalog covers (the slicer and the coverage test scan these).
const SCAN_DIRS: Array[String] = [OW, VILLAGE, INTERIOR, WATER, BUILDINGS, AMBIENT, PLACEHOLDER]
## The frozen 64 px demo art: listed last under LEGACY_GROUP, far too big for a 16 px map.
const LEGACY_DIRS: Array[String] = ["res://assets/tilesets/", "res://assets/tilesets/buildings/",
		"res://assets/tilesets/animated/"]
const LEGACY_GROUP: String = "Legacy 64 px"

## Display order of the curated groups; the sliced "Sheet: ..." groups follow.
const GROUPS: Array[String] = ["Start", "Buildings", "Trees", "Nature", "Crops", "Fences & gates",
		"Walls & bridges", "Village props", "Interior props", "Fixtures", "Breakables & chests",
		"Characters", "Enemies", "Items", "Water life", "Ambient", "Effects", "Animated"]

## Words every entry of a group is also found by.
const GROUP_TAGS: Dictionary = {
	"Start": ["spawn", "player", "neo", "begin"],
	"Buildings": ["house", "building", "home", "cottage", "roof"],
	"Trees": ["tree", "plant", "forest", "wood", "nature"],
	"Nature": ["plant", "nature", "stone", "garden"],
	"Crops": ["crop", "farm", "vegetable", "plant", "garden", "field"],
	"Fences & gates": ["fence", "gate", "wood", "border", "farm"],
	"Walls & bridges": ["wall", "stone", "bridge", "pillar"],
	"Village props": ["village", "town", "prop", "market"],
	"Interior props": ["indoor", "inside", "furniture", "room", "house"],
	"Fixtures": ["lamp", "light", "bench", "sign", "street"],
	"Breakables & chests": ["break", "smash", "loot", "treasure", "container"],
	"Characters": ["npc", "person", "character", "people"],
	"Enemies": ["enemy", "monster", "foe", "peapod"],
	"Items": ["item", "pickup", "loot", "weapon", "collect"],
	"Water life": ["water", "pond", "lake", "river", "sea"],
	"Ambient": ["ambient", "life", "animal", "air"],
	"Effects": ["effect", "vfx", "fx", "magic"],
	"Animated": ["animated", "loop", "decor"],
}

## Sheets that are not objects: terrain tiles and autotiles (the Tiles tab covers them), parts
## of bigger things, and art the v3 art replaced. stem -> why.
const SKIP: Dictionary = {
	"overworld_ground_v2_16px": "terrain tiles", "overworld_ground_v3_16px": "terrain tiles",
	"overworld_cliffs_v2_16px": "terrain tiles", "overworld_cliffs_v3_16px": "terrain tiles",
	"overworld_canopy_v2_16px": "terrain tiles", "overworld_canopy_v3_16px": "terrain tiles",
	"overworld_soil_v3_16px": "terrain tiles", "overworld_cobble_edges_v3_16px": "terrain tiles", "overworld_meadow_16": "terrain tiles",
	"dirt_path_smooth_16px": "terrain tiles", "cliff_stairs_16px": "terrain tiles (v1 field)",
	"cliff_caves_v2_16px": "cave mouth art drawn by the terrain",
	"village_paths_bridges_16px": "terrain tiles", "interior_tileset_16px": "terrain tiles",
	"overworld_water_v2_16px": "terrain tiles", "overworld_water_v3_16px": "terrain tiles",
	"water_lively_16": "terrain tiles", "overworld_16": "terrain tiles (R0 placeholder)",
	"bridges_v3_16px": "bridges are terrain features (the Features tab)",
	"fence_v3_16px": "pieces of the auto-connecting fence",
	"fences_gates_16x16": "replaced by the v3 fence", "anim_fence_gate_open_4f": "replaced by the v3 gate",
	"anim_garden_gate_double_5f": "replaced by the v3 gate", "anim_woods_gate_side_5f": "replaced by the v3 gate",
	"veggie_patches_16px": "replaced by the planted crops",
	"anim_tall_grass_4f": "replaced by the v3 grass", "tall_grass_v3_16px": "the tall grass atlas",
	"tall_grass_cut_v3_16px": "the tall grass atlas", "anim_meadow_grass_4f": "animated ground tile",
	"anim_cliff_waterfall_v2_4f": "terrain waterfall", "anim_cliff_waterfall_3w_v2_4f": "terrain waterfall",
	"anim_cliff_waterfall_tall_v2_4f": "terrain waterfall", "anim_cliff_waterfall_3w_tall_v2_4f": "terrain waterfall",
	"anim_waterfall_apron_v2_4f": "terrain waterfall", "anim_waterfall_apron_3w_v2_4f": "terrain waterfall",
	"anim_waterfall_splash_v2_4f": "terrain waterfall", "anim_waterfall_splash_3w_v2_4f": "terrain waterfall",
	"oak_crown_v2_4f": "half of a tree", "oak_trunk_v2": "half of a tree",
	"pine_crown_v2_4f": "half of a tree", "pine_trunk_v2": "half of a tree",
	"arthurs_house_door_16px": "the door of a building (drawn with it)",
	"peapod_variants_3view_32x32": "model sheet",
	"arthurs_yard_tileset_32x32": "legacy terrain tiles", "arthurs_interior_tileset_32x32": "legacy terrain tiles",
	"arthurs_yard_fences_32x32": "legacy fence tiles (replaced by the v3 fence)",
}

## Old ids that earlier maps may still hold, mapped to what replaced them.
const MIGRATIONS: Dictionary = {
	"fence_picket": "fence", "fence_rail": "fence",
	"veggie_cabbage": "crop_cabbage_2", "veggie_carrot": "crop_carrot_2",
}

## The inspector's fields per kind (copied into entries that have none of their own).
const SCHEMAS: Dictionary = {
	"chest": [
		{"key": "flag", "label": "Flag (remembers it was opened)", "type": "string", "default": ""},
		{"key": "sols", "label": "Sols inside", "type": "int", "default": 20, "min": 0, "max": 999},
	],
	"sign": [{"key": "lines", "label": "Text (one bubble per line)", "type": "text", "default": "A blank sign."}],
	"building": [{"key": "locked_note", "label": "Note on the locked door", "type": "text", "default": "The door is locked."}],
}

## Per-animation speeds for character sheets (name word -> fps).
const CHAR_FPS: Dictionary = {
	"idle": 3.0, "walk": 8.0, "run": 12.0, "roll": 12.0, "swing": 12.0, "block": 6.0, "shield": 8.0,
	"sit": 4.0, "sleep": 3.0, "talk": 6.0, "cast": 8.0, "spit": 8.0, "stunned": 6.0, "forge": 8.0,
	"fly": 10.0, "dash": 12.0, "glow": 8.0, "scold": 8.0, "parry": 10.0, "slash": 14.0,
}

## Auto-found strips that belong to a curated group.
const STRIP_GROUPS: Dictionary = {"cliff_rope_bridge": "Walls & bridges"}

static var _entries: Dictionary = {}
## sheet -> Array[Rect2] of everything an entry already shows (so slices skip it).
static var _covered: Dictionary = {}
## The slicer sets this so it only reports sprites the catalog doesn't already have.
static var skip_sliced: bool = false


# ------------------------------------------------------------------ the API

static func entries() -> Dictionary:
	if _entries.is_empty():
		_build()
	return _entries


## The entry for `id`; an old id (fence_picket, veggie_cabbage...) finds its replacement.
static func entry(id: String) -> Dictionary:
	var all: Dictionary = entries()
	if all.has(id):
		return all[id]
	return all.get(migrate_id(id), {})


static func migrate_id(id: String) -> String:
	return String(MIGRATIONS.get(id, id))


## Display order of the groups. The catalog may add groups; never hard-code this list.
static func groups() -> Array[String]:
	entries()
	return _group_order()


## The groups the entries use: the curated ones in their order, then any others by name.
static func _group_order() -> Array[String]:
	var used: Dictionary = {}
	for e: Dictionary in _entries.values():
		used[String(e["group"])] = true
	var out: Array[String] = []
	for g: String in GROUPS:
		if used.has(g):
			out.append(g)
	var extra: Array[String] = []
	for g: String in used:
		if not out.has(g):
			extra.append(g)
	extra.sort()
	out.append_array(extra)
	return out


## Ids matching `text` (case-insensitive, every word) in id, label, group or tags.
static func search(text: String) -> Array[String]:
	var words: PackedStringArray = text.strip_edges().to_lower().split(" ", false)
	var out: Array[String] = []
	for id: String in entries():
		var e: Dictionary = entries()[id]
		var hay: String = (id + " " + String(e["label"]) + " " + String(e["group"]) + " "
				+ " ".join(e.get("tags", PackedStringArray()))).to_lower()
		var ok: bool = true
		for w: String in words:
			ok = ok and hay.contains(w)
		if ok:
			out.append(id)
	return out


## Every frame of an entry as its own texture (one for a still sprite).
static func frame_textures(e: Dictionary) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	var sheet: Texture2D = load(e["sheet"]) as Texture2D
	var region: Rect2 = e["region"]
	for i: int in maxi(int(e.get("frames", 1)), 1):
		var at := AtlasTexture.new()
		at.atlas = sheet
		at.region = Rect2(region.position + Vector2(region.size.x * i, 0), region.size)
		out.append(at)
	return out


static func ids_in(group: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in entries():
		if entries()[id]["group"] == group:
			out.append(id)
	return out


static func texture_of(e: Dictionary) -> Texture2D:
	var at := AtlasTexture.new()
	at.atlas = load(e["sheet"]) as Texture2D
	at.region = e["region"]
	return at


## The box used to pick the object at `pos` (map px): its `hit` rectangle around the
## origin when the entry has one, else the sprite box around the foot.
static func bounds(e: Dictionary, pos: Vector2) -> Rect2:
	if e.has("hit"):
		var h: Rect2 = e["hit"]
		return Rect2(pos + h.position, h.size)
	return Rect2(pos - (e["pivot"] as Vector2), (e["region"] as Rect2).size)


## Animated strips are named anim_<name>_<N>f.png, or <name>_<N>f.png in the old art folders.
static func is_strip(stem: String) -> bool:
	if stem.begins_with("anim_"):
		return true
	var re := RegEx.new()
	re.compile("_\\d+f$")
	return re.search(stem) != null


## True for a sheet the slicer must not cut: strips, character grids (only in the placeholder
## folder) and everything in SKIP. `path` is the sheet's res:// path.
static func sheet_is_handled(path: String) -> bool:
	var stem: String = path.get_file().get_basename()
	if SKIP.has(stem) or is_strip(stem):
		return true
	return path.begins_with(PLACEHOLDER) and not _grid_sheet(stem).is_empty()


## The folders the slicer and the coverage test walk: the 16 px art, then the legacy art.
static func all_dirs() -> Array[String]:
	var out: Array[String] = SCAN_DIRS.duplicate()
	out.append_array(LEGACY_DIRS)
	return out


## Every sheet the catalog should show something from (the coverage test checks these).
## Skipped sheets and older versions of a character sheet are left out.
static func expected_sheets() -> Array[String]:
	var newest: Dictionary = _newest_grid_sheets()
	var keep: Array[String] = []
	for g: Dictionary in newest.values():
		keep.append(String(g["file"]))
	var out: Array[String] = []
	for dir: String in all_dirs():
		for file: String in DirAccess.get_files_at(dir):
			if not file.ends_with(".png") or SKIP.has(file.get_basename()):
				continue
			var g: Dictionary = _grid_sheet(file.get_basename())
			if dir == PLACEHOLDER and not g.is_empty() and not keep.has(file) \
					and not String(g["name"]).begins_with("peapod_pea_"):
				continue
			out.append(dir + file)
	return out


## The sprites already shown from `sheet` (the slicer reads this to find what is missing).
static func covered_regions(sheet: String) -> Array:
	entries()
	return _covered.get(sheet, [])


# ------------------------------------------------------------------ building

static func _add(id: String, group: String, label: String, kind: String, sheet: String,
		region: Rect2, opts: Dictionary = {}) -> void:
	var e: Dictionary = {
		"id": id, "group": group, "label": label, "kind": kind, "sheet": sheet, "region": region,
		"pivot": Vector2(region.size.x / 2.0, region.size.y), "frames": 1, "fps": 4.0,
		"base": Vector2.ZERO, "base_y": 0.0, "material": &"",
		"tags": PackedStringArray(), "solid": false, "schema": [],
	}
	e.merge(opts, true)
	e["solid"] = (e["base"] as Vector2).x > 0.0 and (e["base"] as Vector2).y > 0.0
	_entries[id] = e
	var frames: int = maxi(int(e["frames"]), 1)
	_cover(sheet, Rect2(region.position, Vector2(region.size.x * frames, region.size.y)))
	if e.has("atlas"):
		_cover(String(e["atlas"]), Rect2(Vector2.ZERO, Vector2(10000, 10000)))
	if e.has("cover"):
		_cover(sheet, e["cover"])


static func _cover(sheet: String, rect: Rect2) -> void:
	if not _covered.has(sheet):
		_covered[sheet] = []
	_covered[sheet].append(rect)


## First frame of a horizontal strip whose frames fill the sheet.
static func _strip(id: String, group: String, label: String, kind: String, sheet: String,
		frames: int, opts: Dictionary = {}) -> void:
	var tex: Texture2D = load(sheet) as Texture2D
	var region := Rect2(0, 0, tex.get_width() / frames, tex.get_height())
	opts["frames"] = frames
	_add(id, group, label, kind, sheet, region, opts)


static func _rect(v: Array) -> Rect2:
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))


static func _pretty(text: String) -> String:
	return text.replace("_", " ").capitalize()


static func _build() -> void:
	_entries.clear()
	_covered.clear()
	_curated_world()
	_curated_village_and_interior()
	_curated_actors()
	_auto_strips()
	_grid_sheets()
	if not skip_sliced:
		_sliced()
	_finish()


## Buildings, trees, nature, crops, fences, fixtures, chests.
static func _curated_world() -> void:
	_add("neo_start", "Start", "Neo's start", "spawn", PLACEHOLDER + "neo_idle_v2_32x32.png",
			Rect2(0, 0, 32, 32), {"pivot": Vector2(16, 30)})

	var buildings: Dictionary = SpriteSheetLoader.load_json(BUILDINGS + "manifest.json")["buildings"]
	for key: String in buildings:
		var spec: Dictionary = buildings[key]
		var size := Vector2(float(spec["size"][0]), float(spec["size"][1]))
		_add("building_" + key, "Buildings", _pretty(key), "building", BUILDINGS + key + "_16px.png",
				Rect2(Vector2.ZERO, size),
				{"pivot": Vector2(size.x / 2.0, float(spec["foot_y"])), "spec": spec})

	for t: Array in [["oak", "anim_oak_tree_4f"], ["blossom", "anim_blossom_tree_4f"],
			["pine", "anim_pine_tree_4f"], ["oak_young", "anim_oak_young_4f"],
			["oak_branchy", "anim_oak_branchy_4f"], ["oak_bigleaf", "anim_oak_bigleaf_4f"],
			["oak_old", "anim_oak_old_4f"]]:
		var kind: String = t[0]
		_strip("tree_" + kind, "Trees", _pretty(kind), "prop", OW + String(t[1]) + ".png", 4,
				{"base": Vector2(6, 4) if kind == "pine" or kind == "oak_young" else Vector2(8, 5),
				"base_y": 1.0, "material": &"foliage", "fps": 3.0})

	# Tall grass: the v3 sway strip is the picture; the breakable swaps to the cut stubble in `atlas`.
	_strip("tall_grass", "Nature", "Tall grass", "grass", OW + "anim_tall_grass_v3_4f.png", 4,
			{"atlas": OW + "tall_grass_v3_16px.png", "broken": Rect2(16, 0, 16, 16), "scatter": 9.0,
			"fps": 4.0, "tags": PackedStringArray(["grass", "cut", "weed"])})
	var props: Dictionary = SpriteSheetLoader.load_json(PLACEHOLDER + "props.json")
	_add("bush", "Nature", "Bush", "bush", PLACEHOLDER + "props_16.png", _rect(props["bush"]),
			{"broken": _rect(props["bush_cut"]), "scatter": 14.0})
	# The rest of the R0 placeholder sheet (still drawings, named by props.json).
	for key: String in props:
		if key.begins_with("_") or key == "bush":
			continue
		var is_tree: bool = key in ["oak", "blossom", "pine"]
		_add("static_" + key, "Trees" if is_tree else "Nature", _pretty(key) + " (placeholder)", "decor",
				PLACEHOLDER + "props_16.png", _rect(props[key]),
				{"base": Vector2(8, 5) if is_tree else Vector2.ZERO, "base_y": 1.0,
				"tags": PackedStringArray(["static", "r0", "placeholder"])})
	var rocks: Dictionary = SpriteSheetLoader.load_json(OW + "manifest.json")["rocks_set"]["regions"]
	for key: String in rocks:
		_add(key, "Nature", _pretty(key), "prop", OW + "rocks_set_16px.png", _rect(rocks[key]),
				{"base": Vector2(18, 7) if key in ["rock_big", "rock_mossy"] else Vector2(11, 5),
				"base_y": 1.0, "material": &"stone"})

	# Crops: tilled soil is a surface (Ground tab); the plants stand on it, one per tile.
	var crops: Array = [["cabbage", "Cabbage"], ["carrot", "Carrot"], ["wheat", "Wheat"], ["turnip", "Turnip"]]
	var stages: Array[String] = ["seedling", "growing", "ripe"]
	for row: int in crops.size():
		for stage: int in 3:
			_add("crop_%s_%d" % [crops[row][0], stage], "Crops", "%s (%s)" % [crops[row][1], stages[stage]],
					"crop", OW + "crops_v3_16px.png", Rect2(stage * 16, row * 16, 16, 16),
					{"pivot": Vector2(8, 14), "cell": true, "snap_offset": Vector2(8, 14), "scatter": 16.0,
					"tags": PackedStringArray([String(crops[row][0]), stages[stage]])})

	# Fences: one auto-connecting fence (16 pieces by which neighbours join) and two gates.
	_add("fence", "Fences & gates", "Fence (joins up)", "fence", FENCE_SHEET, Rect2(0, 48, 16, 16),
			{"pivot": Vector2(8, 14), "cell": true, "snap_offset": Vector2(8, 14), "scatter": 16.0,
			"material": &"wood", "tags": PackedStringArray(["rail", "picket", "post"])})
	_add("garden_gate", "Fences & gates", "Garden gate (2 tiles)", "garden_gate",
			OW + "anim_garden_gate_v3_5f.png", Rect2(0, 0, 40, 48),
			{"pivot": Vector2(20, 32), "cell": true, "snap_offset": Vector2(16, 14),
			"tags": PackedStringArray(["door", "double"])})
	_add("woods_gate", "Fences & gates", "Woods gate (3 tiles tall)", "woods_gate",
			OW + "anim_woods_gate_v3_5f.png", Rect2(0, 0, 40, 56),
			{"pivot": Vector2(8, 30), "cell": true, "snap_offset": Vector2(8, 0),
			"hit": Rect2(-10, -36, 22, 88), "tags": PackedStringArray(["locked", "big", "peapod", "palisade"])})

	_strip("lamppost", "Fixtures", "Lamppost", "prop", OW + "anim_lamppost_4f.png", 4,
			{"base": Vector2(5, 3), "material": &"metal", "fps": 6.0, "glow": Vector2(4, -29)})
	_add("sign", "Fixtures", "Signpost", "sign", OW + "signpost_16x20.png", Rect2(0, 0, 16, 20))
	for i: int in 3:
		var view: String = ["front", "back", "side"][i]
		_add("bench_" + view, "Fixtures", "Bench (%s)" % view, "bench", OW + "bench_16px.png",
				Rect2(i * 32, 0, 32, 32), {"view": i, "base": Vector2(10, 6) if i == 2 else Vector2(26, 6),
				"base_y": 3.0, "material": &"wood"})

	_add("chest", "Breakables & chests", "Treasure chest", "chest", OW + "anim_chest_open_4f.png",
			Rect2(0, 0, 20, 20), {"frames": 4})
	for b: Array in [["crate", OW + "anim_box_break_4f.png", 24, &"wood", &"crate", Vector2(14, 10)],
			["barrel", INTERIOR + "anim_barrel_break_4f.png", 24, &"wood", &"crate", Vector2(14, 10)],
			["vase", OW + "anim_vase_break_4f.png", 16, &"ceramic", &"pot", Vector2(9, 5)]]:
		var cell: int = b[2]
		_add(b[0], "Breakables & chests", _pretty(b[0]), "breakable", b[1],
				Rect2(0, 0, cell, cell), {"frames": 4,
				"material": b[3], "table": b[4], "base": b[5], "base_y": 3.0 if cell == 24 else 1.0})


## Village props, stone walls, the bridge kit, and the interior pack.
static func _curated_village_and_interior() -> void:
	var village: Dictionary = SpriteSheetLoader.load_json(VILLAGE + "manifest.json")
	var rects: Dictionary = village["static_props"]["rects"]
	var walk_through: Array[String] = ["flowerbed_planter_flat"]
	for key: String in rects:
		var r: Rect2 = _rect(rects[key])
		var arch: bool = key == "stone_arch_gate"
		_add("village_" + key, "Village props", _pretty(key), "prop",
				VILLAGE + "village_props_static_16px.png", r,
				{"base": Vector2.ZERO if arch or key in walk_through else Vector2(r.size.x * 0.75, 6),
				"material": &"" if arch else &"wood"})
	for a: Array in [["village_well", "anim_village_well_4f", 4, Vector2(26, 8)],
			["clothesline", "anim_clothesline_4f", 4, Vector2.ZERO],
			["banner_post", "anim_banner_post_4f", 4, Vector2(5, 3)],
			["lantern", "anim_lantern_post_hanging_4f", 4, Vector2(5, 3)],
			["chimney_smoke", "anim_chimney_smoke_4f", 4, Vector2.ZERO]]:
		_strip(a[0], "Village props", _pretty(a[0]), "prop", VILLAGE + String(a[1]) + ".png",
				a[2], {"base": a[3], "fps": 5.0, "material": &"wood" if a[3] != Vector2.ZERO else &""})

	# Stone walls (16 x 32 pieces) and the bridge kit: pieces laid by hand, snapped to tiles.
	var walls: Dictionary = village["stone_arch_walls"]["regions"]
	for key: String in walls:
		var r: Rect2 = _rect(walls[key])
		var base := Vector2(16, 8)
		if key.contains("vert"):
			base = Vector2(6, 14)
		elif key.contains("corner"):
			base = Vector2(14, 10)
		elif key.contains("pillar"):
			base = Vector2(10, 8)
		_add("wall_" + key, "Walls & bridges", _pretty(key), "prop", VILLAGE + "village_stone_walls_16px.png", r,
				{"base": base, "base_y": 1.0, "material": &"stone", "cell": true,
				"snap_offset": Vector2(8, 14), "scatter": 16.0, "tags": PackedStringArray(["stone", "wall", "ruin"])})
	var kit: Dictionary = village["bridges_and_pillars"]["regions"]
	for key: String in kit:
		var r: Rect2 = _rect(kit[key])
		_add("bridgekit_" + key, "Walls & bridges", _pretty(key), "decor", VILLAGE + "village_bridges_kit_16px.png", r,
				{"tags": PackedStringArray(["bridge", "pier", "pillar", "log"])})

	# The interior pack.
	var interior: Dictionary = SpriteSheetLoader.load_json(INTERIOR + "manifest.json")
	var flat: Array[String] = ["rug", "doormat"]
	var bases: Dictionary = {
		"bed": Vector2(22, 10), "work_table": Vector2(30, 10), "bookshelf": Vector2(24, 8),
		"weapon_rack": Vector2(28, 8), "anvil_stump": Vector2(16, 8), "chair": Vector2(10, 6),
		"nightstand": Vector2(12, 6), "barrel": Vector2(12, 8), "crate": Vector2(14, 8),
		"stool": Vector2(10, 6), "chair_side": Vector2(10, 6),
	}
	var statics: Dictionary = interior["static_props"]["rects"]
	for key: String in statics:
		_add("interior_" + key, "Interior props", _pretty(key), "prop", INTERIOR + "interior_props_static_16px.png",
				_rect(statics[key]), {"base": bases.get(key, Vector2.ZERO), "base_y": 1.0,
				"material": &"wood" if bases.has(key) else &"", "flat": key in flat})
	var village_rects: Dictionary = interior.get("village_props", {}).get("rects", {})
	var village_bases: Dictionary = {
		"herb_counter": Vector2(44, 14), "potion_shelf": Vector2(28, 12), "herb_rack": Vector2(20, 10),
		"mortar_table": Vector2(22, 12), "flower_pot": Vector2(12, 8), "shop_counter": Vector2(44, 14),
		"supply_shelf": Vector2(28, 12), "crate_stack": Vector2(22, 14), "rope_barrel": Vector2(14, 10),
		"counter_cat": Vector2(12, 8), "inn_bar": Vector2(52, 14), "keg_rack": Vector2(28, 12),
		"soup_table": Vector2(28, 14), "notice_board": Vector2(20, 10), "inn_bench": Vector2(24, 10),
		"log_pile": Vector2(28, 14), "chopping_block": Vector2(14, 10), "wood_stove": Vector2(22, 14),
		"saw_rack": Vector2(22, 10), "cot_bed": Vector2(22, 26),
	}
	for key: String in village_rects:
		_add("interior_" + key, "Interior props", _pretty(key), "prop", INTERIOR + "village_interior_props_16px.png",
				_rect(village_rects[key]), {"base": village_bases.get(key, Vector2.ZERO), "base_y": 1.0,
				"material": &"wood"})
	var animated: Dictionary = interior["animated_props"]
	var solid_anim: Dictionary = {"forge_chimney_full": Vector2(40, 12), "chimney_fireplace": Vector2(28, 10),
			"quench_tub": Vector2(16, 8), "cauldron_stew": Vector2(16, 8)}
	for key: String in ["forge_chimney_full", "chimney_fireplace", "table_lantern", "wall_candle_sconce",
			"quench_tub", "cauldron_stew", "wall_clock"]:
		var meta: Dictionary = animated[key]
		var file: String = String(meta["file"]).get_file()
		_strip("interior_" + key, "Interior props", _pretty(key), "prop", INTERIOR + file, int(meta["frames"]),
				{"fps": float(meta["fps"]), "base": solid_anim.get(key, Vector2.ZERO), "base_y": 1.0,
				"material": &"stone" if key.contains("chimney") else &""})
	_add("interior_door_front", "Interior props", "Door (front wall)", "decor", INTERIOR + "door_interior_front_5f.png",
			Rect2(0, 0, 32, 48), {"pivot": Vector2(16, 36), "cover": Rect2(0, 0, 160, 96),
			"tags": PackedStringArray(["door", "wall"])})
	_add("interior_door_side", "Interior props", "Door (side wall)", "decor", INTERIOR + "door_interior_side_5f.png",
			Rect2(0, 0, 64, 64), {"pivot": Vector2(32, 62), "cover": Rect2(0, 0, 320, 128),
			"tags": PackedStringArray(["door", "wall"])})


## Peapod enemies, items, pickups (the other cast sheets are found by cell size).
static func _curated_actors() -> void:
	for variant: String in ["classic", "blossom", "sunband", "acorn"]:
		var file: String = "peapod_idle_32x32.png" if variant == "classic" \
				else "peapod_%s_idle_32x32.png" % variant
		_add("peapod_" + variant, "Enemies", variant.capitalize() + " Peapod", "peapod",
				PLACEHOLDER + file, Rect2(0, 0, 32, 32), {"pivot": Vector2(16, 29), "variant": variant, "frames": 6,
				"fps": 6.0, "tags": PackedStringArray(["real", "fights"])})
	_add("item_sword", "Items", "Starlight sword", "decor", PLACEHOLDER + "sword_starlight_r0.png",
			Rect2(0, 0, 9, 17), {"tags": PackedStringArray(["sword", "weapon"])})
	_add("item_shield", "Items", "Winged-star shield", "decor", PLACEHOLDER + "shield_winged_star_r0.png",
			Rect2(0, 0, 16, 16), {"cover": Rect2(0, 0, 48, 16), "tags": PackedStringArray(["shield", "weapon"])})
	_add("item_hammer", "Items", "Arthur's hammer", "decor", PLACEHOLDER + "hammer_arthur_r0.png",
			Rect2(0, 0, 11, 17), {"tags": PackedStringArray(["hammer", "tool", "forge"])})
	_strip("item_sol", "Items", "Sol coin", "decor", UI + "hud_sol_coin_16x16.png", 4,
			{"fps": 8.0, "pivot": Vector2(8, 14), "tags": PackedStringArray(["coin", "money", "gem"])})
	_add("item_heart", "Items", "Heart", "decor", UI + "hud_hearts_16x16.png", Rect2(0, 0, 16, 16),
			{"pivot": Vector2(8, 14), "tags": PackedStringArray(["health", "life"])})
	_add("item_heart_gold", "Items", "Dawn-gold heart", "decor", UI + "hud_hearts_16x16.png", Rect2(48, 0, 16, 16),
			{"pivot": Vector2(8, 14), "tags": PackedStringArray(["health", "life", "gold"])})
	_strip("item_pea", "Items", "Pea projectile", "decor", PLACEHOLDER + "peapod_pea_projectile_16x16.png", 4,
			{"fps": 10.0, "pivot": Vector2(8, 8), "tags": PackedStringArray(["pea", "shot", "enemy"])})
	for sheet: String in ["peapod_pea_variants_16x16", "peapod_pea_small_16x16"]:
		for row: int in 4:
			var small: bool = sheet.contains("small")
			_add("item_%s_%d" % ["pea_small" if small else "pea_variant", row + 1], "Items",
					"%s %d" % ["Small pea" if small else "Pea variant", row + 1], "decor",
					PLACEHOLDER + sheet + ".png", Rect2(0, row * 16, 16, 16),
					{"frames": 4, "fps": 10.0, "pivot": Vector2(8, 8),
					"tags": PackedStringArray(["pea", "shot", "enemy"])})


# ----------------------------------------------------------- cast, found by name

## {name, version, w, h, alt} for a sheet called like neo_walk_v2_32x32; {} if it isn't one.
static func _grid_sheet(stem: String) -> Dictionary:
	var re := RegEx.new()
	re.compile("^(.+?)(?:_v(\\d+))?_(\\d+)x(\\d+)(_alt)?$")
	var m: RegExMatch = re.search(stem)
	if m == null:
		return {}
	return {"name": m.get_string(1), "version": int(m.get_string(2)) if m.get_string(2) != "" else 1,
			"w": int(m.get_string(3)), "h": int(m.get_string(4)), "alt": m.get_string(5) != ""}


## key (name, plus _alt) -> the newest version's {name, version, w, h, alt, file}.
static func _newest_grid_sheets() -> Dictionary:
	var best: Dictionary = {}
	for file: String in DirAccess.get_files_at(PLACEHOLDER):
		if not file.ends_with(".png"):
			continue
		var stem: String = file.get_basename()
		var g: Dictionary = _grid_sheet(stem)
		if g.is_empty() or SKIP.has(stem) or String(g["name"]).begins_with("peapod_pea_"):
			continue
		var key: String = String(g["name"]) + ("_alt" if g["alt"] else "")
		if not best.has(key) or int(g["version"]) > int(best[key]["version"]):
			g["file"] = file
			best[key] = g
	return best


## Characters, enemies and effects: one entry per animation, the newest version of each.
## Only the first row (the character facing the camera) is shown.
static func _grid_sheets() -> void:
	var best: Dictionary = _newest_grid_sheets()
	var keys: Array = best.keys()
	keys.sort()
	for key: String in keys:
		var g: Dictionary = best[key]
		var base_name: String = String(g["name"])
		var group: String = "Characters"
		if base_name.begins_with("peapod"):
			group = "Enemies"
		elif base_name.begins_with("vfx"):
			group = "Effects"
		var path: String = PLACEHOLDER + String(g["file"])
		var tex: Texture2D = load(path) as Texture2D
		if tex == null:
			continue
		var cell := Vector2(int(g["w"]), int(g["h"]))
		var fps: float = 6.0
		for word: String in base_name.split("_"):
			if CHAR_FPS.has(word):
				fps = float(CHAR_FPS[word])
		var floating: bool = base_name.begins_with("ari") or group == "Effects"
		var label: String = _pretty(key.replace("ari_whisp", "ari").replace("vfx_", ""))
		_add("char_" + key, group, label, "decor", path, Rect2(Vector2.ZERO, cell),
				{"frames": maxi(int(tex.get_width() / cell.x), 1), "fps": fps,
				"pivot": Vector2(cell.x / 2.0, cell.y - (6.0 if floating else 2.0)),
				"tags": PackedStringArray(base_name.split("_"))})


# --------------------------------------------------------- strips, found by name

## File name -> {cell, frames, fps, pivot, rows: [{label, frames}]} from the packs' manifests.
static func _strip_meta() -> Dictionary:
	var meta: Dictionary = {}
	var ow: Dictionary = SpriteSheetLoader.load_json(OW + "manifest.json").get("animated_strips", {})
	for v: Dictionary in ow.values():
		meta[String(v["file"]).get_file()] = {"cell": v["cell"], "frames": v["frames"], "fps": v.get("fps", 6),
				"pivot": v.get("pivot", null)}
	for pack: String in [VILLAGE, INTERIOR]:
		var animated: Dictionary = SpriteSheetLoader.load_json(pack + "manifest.json").get("animated_props", {})
		for v: Dictionary in animated.values():
			meta[String(v["file"]).get_file()] = {"cell": v["cell_size"], "frames": v["frames"], "fps": v.get("fps", 6),
					"pivot": null}
	var water: Dictionary = SpriteSheetLoader.load_json(WATER + "manifest.json").get("sprites", {})
	for file: String in water:
		var v: Dictionary = water[file]
		var rows: Array = []
		for label: String in v.get("rows", []):
			rows.append({"label": label, "frames": v["frames"]})
		meta[file] = {"cell": v["cell"], "frames": v["frames"], "fps": v.get("fps", 6), "pivot": v.get("pivot", null),
				"rows": rows}
	var ambient: Dictionary = SpriteSheetLoader.load_json(AMBIENT + "manifest.json")
	for key: String in ambient:
		if key.begins_with("_"):
			continue
		var v: Dictionary = ambient[key]
		var rows: Array = []
		var frames: int = 0
		var fps: float = 6.0
		var anims: Dictionary = v.get("anims", {})
		for anim: String in anims:
			var a: Dictionary = anims[anim]
			while rows.size() <= int(a["row"]):
				rows.append({})
			rows[int(a["row"])] = {"label": _pretty(anim), "frames": a["frames"], "fps": a.get("fps", 6)}
			frames = maxi(frames, int(a["frames"]))
			fps = float(a.get("fps", 6))
		if v.has("variants"):
			rows = []
			for i: int in int(v["variants"]):
				rows.append({"label": "Variant %d" % (i + 1), "frames": frames})
		meta[String(v["file"])] = {"cell": v["cell"], "frames": frames, "fps": fps, "pivot": v.get("pivot", null),
				"rows": rows}
	return meta


## Every anim_*_Nf.png strip no curated entry shows yet, one entry per row.
static func _auto_strips() -> void:
	var meta: Dictionary = _strip_meta()
	var re := RegEx.new()
	re.compile("^(?:anim_)?(.+?)(?:_(\\d+)f|_16px)?$")
	for dir: String in all_dirs():
		for file: String in DirAccess.get_files_at(dir):
			var stem: String = file.get_basename()
			if not file.ends_with(".png") or not is_strip(stem) or SKIP.has(stem) or _covered.has(dir + file):
				continue
			var tex: Texture2D = load(dir + file) as Texture2D
			var m: RegExMatch = re.search(stem)
			var core: String = m.get_string(1) if m != null else stem.trim_prefix("anim_")
			var legacy: bool = dir in LEGACY_DIRS
			var info: Dictionary = meta.get(file, {})
			var frames: int = int(info.get("frames", int(m.get_string(2)) if m != null and m.get_string(2) != "" else 1))
			var cell := Vector2(tex.get_width() / maxi(frames, 1), tex.get_height())
			if info.has("cell"):
				cell = Vector2(float(info["cell"][0]), float(info["cell"][1]))
			var rows: Array = info.get("rows", [])
			var row_count: int = maxi(int(tex.get_height() / cell.y), 1)
			var group: String = "Animated"
			if dir == WATER:
				group = "Water life"
			elif dir == AMBIENT:
				group = "Ambient"
			elif legacy:
				group = LEGACY_GROUP
			for hint: String in STRIP_GROUPS:
				if core.begins_with(hint):
					group = String(STRIP_GROUPS[hint])
			var pivot := Vector2(cell.x / 2.0, cell.y)
			if info.get("pivot") != null:
				pivot = Vector2(float(info["pivot"][0]), float(info["pivot"][1]))
			for row: int in row_count:
				var rinfo: Dictionary = rows[row] if row < rows.size() and rows[row] is Dictionary else {}
				var label: String = _pretty(core)
				var id: String = ("legacy_" if legacy else "strip_") + core
				if row_count > 1:
					var sub: String = String(rinfo.get("label", "%d" % (row + 1)))
					label += " (%s)" % sub.to_lower()
					id += "_%d" % (row + 1)
				if _entries.has(id):
					id += "_" + dir.trim_suffix("/").get_file().trim_suffix("_16px")
				_add(id, group, label, "decor", dir + file, Rect2(0, row * cell.y, cell.x, cell.y),
						{"frames": int(rinfo.get("frames", frames)), "fps": float(rinfo.get("fps", info.get("fps", 6.0))),
						"pivot": pivot, "tags": PackedStringArray(core.split("_"))})


# ------------------------------------------------------- sliced static sprites

static func _overlap(a: Rect2, b: Rect2) -> float:
	var i: Rect2 = a.intersection(b)
	if i.size.x <= 0.0 or i.size.y <= 0.0:
		return 0.0
	return i.get_area() / minf(a.get_area(), b.get_area())


## Adds what data/map_maker/sprites.json lists: static sprites no curated entry already shows.
## The old sheets' sprites take their names from data/map_maker/legacy_names.json.
static func _sliced() -> void:
	if not FileAccess.file_exists(SPRITES_JSON):
		return
	var data: Dictionary = SpriteSheetLoader.load_json(SPRITES_JSON)
	var sheets: Dictionary = data.get("sheets", {})
	var names: Dictionary = SpriteSheetLoader.load_json(LEGACY_NAMES).get("names", {})
	for sheet: String in sheets:
		if not ResourceLoader.exists(sheet):
			continue
		var stem: String = sheet.get_file().get_basename()
		var group: String = String(sheets[sheet].get("group", "Sheet: " + _pretty(stem)))
		var n: int = 0
		for s: Dictionary in sheets[sheet].get("sprites", []):
			n += 1
			var r := Rect2(float(s["x"]), float(s["y"]), float(s["w"]), float(s["h"]))
			var taken: bool = false
			for c: Rect2 in _covered.get(sheet, []):
				taken = taken or _overlap(r, c) > 0.5
			if taken:
				continue
			var label: String = "%s %d" % [_pretty(stem), n]
			for named: Dictionary in names.get(sheet, []):
				if _overlap(r, _rect(named["rect"])) > 0.5:
					label = String(named["name"])
			var id: String = "s_%s_%d_%d" % [stem, int(r.position.x), int(r.position.y)]
			_add(id, group, label, "decor", sheet, r, {"tags": PackedStringArray([stem.replace("_", " ")])})


# -------------------------------------------------------------------- finishing

## Words for searching and the inspector's fields, for every entry.
static func _finish() -> void:
	for id: String in _entries:
		var e: Dictionary = _entries[id]
		var tags: PackedStringArray = PackedStringArray(e["tags"])
		for t: String in GROUP_TAGS.get(String(e["group"]), []):
			if not tags.has(t):
				tags.append(t)
		for w: String in id.split("_", false):
			if w.length() > 2 and not tags.has(w):
				tags.append(w)
		e["tags"] = tags
		if (e["schema"] as Array).is_empty() and SCHEMAS.has(e["kind"]):
			e["schema"] = (SCHEMAS[e["kind"]] as Array).duplicate(true)
	# Keep each group together, in display order, so every list of the palette reads cleanly.
	var by_group: Dictionary = {}
	for id: String in _entries:
		var g: String = String(_entries[id]["group"])
		if not by_group.has(g):
			by_group[g] = []
		by_group[g].append(id)
	var ordered: Dictionary = {}
	for g: String in _group_order():
		for id: String in by_group[g]:
			ordered[id] = _entries[id]
	_entries = ordered
