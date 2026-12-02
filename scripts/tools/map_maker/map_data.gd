extends RefCounted
## One map-maker map: the three OverworldTerrain grids plus decals, placed
## objects and hand-stamped tiles. Saves to and loads from a data/maps/*.gd
## file. Also knows OverworldTerrain's placement rules, so the tool can show
## what won't draw before the engine sees it.

const Self := preload("res://scripts/tools/map_maker/map_data.gd")
const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const TILE: int = 16
## Ids of objects that were replaced; used until the catalog's own table is there.
const LEGACY_IDS: Dictionary = {"fence_picket": "fence", "fence_rail": "fence"}
const MIN_SIZE := Vector2i(20, 12)
const MAX_SIZE := Vector2i(160, 120)
const GRIDS: Array[String] = ["heights", "surfaces", "features"]

var heights := PackedStringArray()
var surfaces := PackedStringArray()
var features := PackedStringArray()
## Vector2i -> OverworldTerrain.DECALS key.
var decals: Dictionary = {}
## {id: String, pos: Vector2 (px), extra: Dictionary}
var objects: Array[Dictionary] = []
## Vector3i(cell x, cell y, layer 0 under / 1 solid / 2 over) ->
## {sheet: String, atlas: Vector2i}
var stamps: Dictionary = {}


static func blank(width: int, height: int) -> RefCounted:
	var data: RefCounted = Self.new()
	for y: int in height:
		data.heights.append("0".repeat(width))
		data.surfaces.append(".".repeat(width))
		data.features.append(".".repeat(width))
	return data


func size() -> Vector2i:
	return Vector2i(0 if heights.is_empty() else heights[0].length(), heights.size())


func inside(c: Vector2i) -> bool:
	var s: Vector2i = size()
	return c.x >= 0 and c.y >= 0 and c.x < s.x and c.y < s.y


func grid(grid_name: String) -> PackedStringArray:
	return get(grid_name)


## "" off the map.
func char_at(grid_name: String, c: Vector2i) -> String:
	return grid(grid_name)[c.y][c.x] if inside(c) else ""


## True when the cell changed.
func put(grid_name: String, c: Vector2i, ch: String) -> bool:
	if not inside(c) or char_at(grid_name, c) == ch:
		return false
	var rows: PackedStringArray = grid(grid_name)
	var row: String = rows[c.y]
	rows[c.y] = row.substr(0, c.x) + ch + row.substr(c.x + 1)
	set(grid_name, rows)
	return true


func resize(width: int, height: int) -> void:
	for grid_name: String in GRIDS:
		var fill: String = "0" if grid_name == "heights" else "."
		var out := PackedStringArray()
		var rows: PackedStringArray = grid(grid_name)
		for y: int in height:
			var row: String = rows[y] if y < rows.size() else ""
			out.append((row + fill.repeat(maxi(0, width - row.length()))).substr(0, width))
		set(grid_name, out)
	for c: Vector2i in decals.keys():
		if not inside(c):
			decals.erase(c)
	for key: Vector3i in stamps.keys():
		if not inside(Vector2i(key.x, key.y)):
			stamps.erase(key)
	var px := Vector2(size() * TILE)
	objects = objects.filter(func(o: Dictionary) -> bool:
		return Rect2(Vector2.ZERO, px).has_point((o["pos"] as Vector2) - Vector2(0, 1)))


func snapshot() -> Dictionary:
	return {
		"heights": heights.duplicate(), "surfaces": surfaces.duplicate(),
		"features": features.duplicate(), "decals": decals.duplicate(),
		"objects": objects.duplicate(true), "stamps": stamps.duplicate(true),
	}


func restore(snap: Dictionary) -> void:
	heights = (snap["heights"] as PackedStringArray).duplicate()
	surfaces = (snap["surfaces"] as PackedStringArray).duplicate()
	features = (snap["features"] as PackedStringArray).duplicate()
	decals = (snap["decals"] as Dictionary).duplicate()
	objects.assign((snap["objects"] as Array).duplicate(true))
	stamps = (snap["stamps"] as Dictionary).duplicate(true)


# --------------------------------------------------------------- regions
# The clipboard, prefabs and "clear selection" all work on a rectangle of tiles.
# A prefab is simply a small map saved with save().

## Plain level-0 grass with nothing on it.
func is_blank_cell(c: Vector2i) -> bool:
	return char_at("heights", c) == "0" and char_at("surfaces", c) == "." \
			and char_at("features", c) == "." and not decals.has(c)


## Indices of the objects whose foot is inside `rect_px` (map px).
func objects_in(rect_px: Rect2) -> Array[int]:
	var out: Array[int] = []
	for i: int in objects.size():
		if rect_px.has_point(objects[i]["pos"] as Vector2):
			out.append(i)
	return out


## A new map holding the tiles of `rect` and the objects standing in them, moved so
## the rectangle's top-left becomes (0, 0).
func crop(rect: Rect2i) -> RefCounted:
	var out: RefCounted = Self.blank(maxi(rect.size.x, 1), maxi(rect.size.y, 1))
	var origin_px := Vector2(rect.position * TILE)
	for y: int in rect.size.y:
		for x: int in rect.size.x:
			var src: Vector2i = rect.position + Vector2i(x, y)
			if not inside(src):
				continue
			var dst := Vector2i(x, y)
			for grid_name: String in GRIDS:
				out.put(grid_name, dst, char_at(grid_name, src))
			if decals.has(src):
				out.decals[dst] = decals[src]
			for layer_index: int in 3:
				var key := Vector3i(src.x, src.y, layer_index)
				if stamps.has(key):
					out.stamps[Vector3i(x, y, layer_index)] = (stamps[key] as Dictionary).duplicate()
	for i: int in objects_in(Rect2(origin_px, Vector2(rect.size * TILE))):
		var o: Dictionary = objects[i]
		out.objects.append({"id": o["id"], "pos": (o["pos"] as Vector2) - origin_px,
				"extra": (o.get("extra", {}) as Dictionary).duplicate(true)})
	return out


## Merges `other` into this map with its top-left tile at `origin`; returns the tiles it
## covered (clipped to the map). opts (all default true): terrain, features, decals,
## stamps, objects; "transparent": cells of `other` that are blank grass leave this map
## alone, so a pasted house doesn't flatten the land around it. With transparent off the
## whole rectangle is replaced.
func paste(other: RefCounted, origin: Vector2i, opts: Dictionary = {}) -> Rect2i:
	var transparent: bool = opts.get("transparent", true)
	var size_o: Vector2i = other.size()
	var covered := Rect2i(origin, size_o).intersection(Rect2i(Vector2i.ZERO, size()))
	if not transparent:
		clear_region(covered, opts)
	for y: int in size_o.y:
		for x: int in size_o.x:
			var src := Vector2i(x, y)
			var dst: Vector2i = origin + src
			if not inside(dst):
				continue
			var blank: bool = other.is_blank_cell(src)
			if opts.get("terrain", true) and not (transparent and blank):
				put("heights", dst, other.char_at("heights", src))
				put("surfaces", dst, other.char_at("surfaces", src))
			if opts.get("features", true):
				var f: String = other.char_at("features", src)
				if f != "." or not transparent:
					put("features", dst, f)
			if opts.get("decals", true) and other.decals.has(src):
				decals[dst] = other.decals[src]
			if opts.get("stamps", true):
				for layer_index: int in 3:
					var key := Vector3i(src.x, src.y, layer_index)
					if other.stamps.has(key):
						stamps[Vector3i(dst.x, dst.y, layer_index)] = (other.stamps[key] as Dictionary).duplicate()
	if opts.get("objects", true):
		var shift := Vector2(origin * TILE)
		for o: Dictionary in other.objects:
			objects.append({"id": o["id"], "pos": (o["pos"] as Vector2) + shift,
					"extra": (o.get("extra", {}) as Dictionary).duplicate(true)})
	return covered


## Resets the tiles of `rect` to blank level-0 grass and removes what stands on them.
## Same opts as paste() (terrain, features, decals, stamps, objects).
func clear_region(rect: Rect2i, opts: Dictionary = {}) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var c := Vector2i(x, y)
			if not inside(c):
				continue
			if opts.get("terrain", true):
				put("heights", c, "0")
				put("surfaces", c, ".")
			if opts.get("features", true):
				put("features", c, ".")
			if opts.get("decals", true):
				decals.erase(c)
			if opts.get("stamps", true):
				for layer_index: int in 3:
					stamps.erase(Vector3i(x, y, layer_index))
	if opts.get("objects", true):
		var doomed: Array[int] = objects_in(Rect2(Vector2(rect.position * TILE), Vector2(rect.size * TILE)))
		doomed.reverse()
		for i: int in doomed:
			objects.remove_at(i)


# ------------------------------------------------------------ engine rules

## Land level 0-2, or -1 for off the map and forest.
func level_of(c: Vector2i) -> int:
	var ch: String = char_at("heights", c)
	return int(ch) if ch.is_valid_int() else -1


## The same cliff faces OverworldTerrain finds: cell -> {lip, row, rows}.
func find_faces() -> Dictionary:
	var faces: Dictionary = {}
	var s: Vector2i = size()
	for y: int in s.y:
		for x: int in s.x:
			var c := Vector2i(x, y)
			var top: int = level_of(c)
			var low: int = level_of(c + Vector2i.DOWN)
			if top <= 0 or low < 0 or low >= top:
				continue
			var rows: int = 4 if top - low >= 2 else 2
			for r: int in rows:
				var f := Vector2i(x, y + 1 + r)
				if f.y < s.y:
					faces[f] = {"lip": c, "row": r, "rows": rows}
	return faces


static func is_lip(faces: Dictionary, c: Vector2i) -> bool:
	var below: Dictionary = faces.get(c + Vector2i.DOWN, {})
	return not below.is_empty() and below["lip"] == c


## Why a stair or waterfall run starting at `start` can't be built ("" = fine).
func run_problem(faces: Dictionary, kind: String, start: Vector2i, width: int) -> String:
	if kind == "S" and width > 3:
		return "stairs are 1 to 3 wide"
	if kind == "W" and width != 2 and width != 3:
		return "a waterfall is 2 or 3 wide"
	var rows: int = 0
	for i: int in width:
		var c: Vector2i = start + Vector2i(i, 0)
		if not is_lip(faces, c):
			return "needs a straight south-facing cliff edge"
		var here: int = faces[c + Vector2i.DOWN]["rows"]
		if kind == "S" and here != 2:
			return "stairs only climb one level (a 2-row cliff)"
		if rows != 0 and here != rows:
			return "the cliff must be the same height all the way across"
		rows = here
		if not inside(c + Vector2i(0, here)):
			return "the cliff runs off the map"
	return ""


## Why a cracked wall ('X') or cave mouth ('G') can't sit on lip cell `c`.
func wall_problem(faces: Dictionary, c: Vector2i) -> String:
	for dx: int in [-1, 0, 1]:
		for dy: int in [1, 2]:
			if not faces.has(c + Vector2i(dx, dy)):
				return "needs 3 tiles of south-facing cliff"
	return ""


## Horizontal runs of `kind`: [{cell: Vector2i, width: int}].
func runs(kind: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var s: Vector2i = size()
	for y: int in s.y:
		var x: int = 0
		while x < s.x:
			if features[y][x] != kind:
				x += 1
				continue
			var start: int = x
			while x < s.x and features[y][x] == kind:
				x += 1
			out.append({"cell": Vector2i(start, y), "width": x - start})
	return out


## Bridge blocks, read the way the engine reads them:
## [{cell, block, cells: Array[Vector2i], ok: bool}]
func bridge_blocks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var done: Dictionary = {}
	var s: Vector2i = size()
	for y: int in s.y:
		for x: int in s.x:
			var c := Vector2i(x, y)
			if char_at("features", c) != "B" or done.has(c):
				continue
			var block := Vector2i.ONE
			while char_at("features", c + Vector2i(block.x, 0)) == "B":
				block.x += 1
			while char_at("features", c + Vector2i(0, block.y)) == "B":
				block.y += 1
			var cells: Array[Vector2i] = []
			var whole: bool = true
			for dy: int in block.y:
				for dx: int in block.x:
					var cell: Vector2i = c + Vector2i(dx, dy)
					if char_at("features", cell) == "B":
						cells.append(cell)
						done[cell] = true
					else:
						whole = false
			out.append({"cell": c, "block": block, "cells": cells,
					"ok": whole and OverworldTerrain.bridge_kinds().has(block)})
	return out


## {features: grid safe to hand to OverworldTerrain.build(), problems:
## [{rect: Rect2i, text}], caves: Array[Vector2i]}. Features that can't be
## built are left out but stay in the map. Caves are drawn by the tool, since
## the engine doesn't build 'G' yet.
func engine_features() -> Dictionary:
	var faces: Dictionary = find_faces()
	var clean: PackedStringArray = features.duplicate()
	var problems: Array[Dictionary] = []
	var caves: Array[Vector2i] = []
	var drop := func(cell: Vector2i) -> void:
		var row: String = clean[cell.y]
		clean[cell.y] = row.substr(0, cell.x) + "." + row.substr(cell.x + 1)
	for kind: String in ["S", "W"]:
		for run: Dictionary in runs(kind):
			var why: String = run_problem(faces, kind, run["cell"], run["width"])
			if why != "":
				problems.append({"rect": Rect2i(run["cell"], Vector2i(run["width"], 1)), "text": why})
				for i: int in run["width"]:
					drop.call((run["cell"] as Vector2i) + Vector2i(i, 0))
	for kind: String in ["X", "G"]:
		for run: Dictionary in runs(kind):
			for i: int in run["width"]:
				var c: Vector2i = (run["cell"] as Vector2i) + Vector2i(i, 0)
				var why: String = wall_problem(faces, c)
				if why != "":
					problems.append({"rect": Rect2i(c, Vector2i.ONE), "text": why})
					drop.call(c)
				elif kind == "G":
					caves.append(c)
					drop.call(c)
	for b: Dictionary in bridge_blocks():
		if not b["ok"]:
			problems.append({"rect": Rect2i(b["cell"], b["block"]),
					"text": "a bridge is a 3x4 (front) or 4x3 (side) block that doesn't touch another"})
			for cell: Vector2i in b["cells"]:
				drop.call(cell)
	return {"features": clean, "problems": problems, "caves": caves}


## Shapes that build but look wrong: [{rect: Rect2i, text}].
func shape_warnings() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var faces: Dictionary = find_faces()
	var s: Vector2i = size()
	var forest := func(c: Vector2i) -> bool: return not inside(c) or char_at("heights", c) == "T"
	for y: int in s.y:
		for x: int in s.x:
			var c := Vector2i(x, y)
			var text: String = ""
			var h: int = level_of(c)
			if faces.has(c):
				var f: Dictionary = faces[c]
				if h > level_of(f["lip"]) - (2 if f["rows"] == 4 else 1):
					text = "a cliff face covers higher ground: leave %d rows of lower ground under the edge" % f["rows"]
				elif char_at("surfaces", c) == "~":
					text = "water under a cliff face is hidden"
			elif h > 0 and x > 0 and x < s.x - 1 and level_of(c + Vector2i.LEFT) < h \
					and level_of(c + Vector2i.RIGHT) < h:
				text = "a cliff 1 tile wide only draws one side: make it 2 wide"
			elif h > 0 and char_at("surfaces", c) == "~" and char_at("features", c) != "W" and _water_meets_drop(c, h):
				text = "water at a cliff edge is hidden by the rim: stop the pond a tile short, or place a waterfall"
			elif forest.call(c) and ((not forest.call(c + Vector2i.LEFT) and not forest.call(c + Vector2i.RIGHT))
					or (not forest.call(c + Vector2i.UP) and not forest.call(c + Vector2i.DOWN))):
				text = "forest 1 tile thick looks cut off: make it 2 thick"
			if text != "":
				out.append({"rect": Rect2i(c, Vector2i.ONE), "text": text})
	for run: Dictionary in runs("W"):
		var start: Vector2i = run["cell"]
		var dry: bool = false
		for i: int in int(run["width"]):
			dry = dry or char_at("surfaces", start + Vector2i(i, -1)) != "~"
		if dry:
			out.append({"rect": Rect2i(start, Vector2i(int(run["width"]), 1)),
					"text": "this waterfall has no water above it: paint a stream or pond behind it"})
	return out


## A raised water cell with lower ground (inside the map) right beside it.
func _water_meets_drop(c: Vector2i, h: int) -> bool:
	for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var n: Vector2i = c + d
		if inside(n) and char_at("heights", n) in ["0", "1"] and level_of(n) < h:
			return true
	return false


# ----------------------------------------------------------------- files

static func _grid_source(grid_name: String, rows: PackedStringArray) -> String:
	var out: String = "const %s: PackedStringArray = [\n" % grid_name
	for row: String in rows:
		out += "\t\"%s\",\n" % row
	return out + "]\n"


static func _literal(value: Variant) -> String:
	return var_to_str(value).replace("\n", " ")


func to_source() -> String:
	var out: String = "## Made with the map maker (docs/map_maker.md). The tool rewrites this file,\n" \
			+ "## so hand-added code and comments are lost on the next save.\n\n" \
			+ "const MAP_MAKER: int = 1\n\n"
	out += "## 0-2 land levels, T forest canopy wall.\n" + _grid_source("HEIGHTS", heights)
	out += "## . grass, d dirt, ~ water, c cobble.\n" + _grid_source("SURFACES", surfaces)
	out += "## S stairs, W waterfall, G cave mouth, X cracked wall, B bridge.\n" \
			+ _grid_source("FEATURES", features)
	out += "const DECALS: Dictionary = {\n"
	var cells: Array = decals.keys()
	cells.sort()
	for c: Vector2i in cells:
		out += "\tVector2i(%d, %d): \"%s\",\n" % [c.x, c.y, decals[c]]
	out += "}\n## [id, foot position in px, extra]\nconst OBJECTS: Array = [\n"
	for o: Dictionary in objects:
		var p: Vector2 = o["pos"]
		out += "\t[\"%s\", Vector2(%s, %s), %s],\n" % [o["id"], p.x, p.y, _literal(o.get("extra", {}))]
	out += "]\n## [layer (0 under Neo, 1 solid, 2 over Neo), cell, sheet, atlas cell]\n" \
			+ "const TILES: Array = [\n"
	var keys: Array = stamps.keys()
	keys.sort()
	for k: Vector3i in keys:
		var st: Dictionary = stamps[k]
		var a: Vector2i = st["atlas"]
		out += "\t[%d, Vector2i(%d, %d), \"%s\", Vector2i(%d, %d)],\n" % [k.z, k.x, k.y, st["sheet"], a.x, a.y]
	return out + "]\n"


func save(path: String) -> Error:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(to_source())
	return OK


## null when the file isn't a map.
static func load_file(path: String) -> RefCounted:
	if not FileAccess.file_exists(path):
		return null
	var source: String = FileAccess.get_file_as_string(path)
	if not source.contains("const HEIGHTS"):
		return null
	var script := GDScript.new()
	script.source_code = source
	if script.reload() != OK:
		return null
	return from_constants(script.get_script_constant_map())


static func from_constants(k: Dictionary) -> RefCounted:
	if not (k.has("HEIGHTS") and k.has("SURFACES") and k.has("FEATURES")):
		return null
	var data: RefCounted = Self.new()
	data.heights = PackedStringArray(k["HEIGHTS"])
	data.surfaces = PackedStringArray(k["SURFACES"])
	data.features = PackedStringArray(k["FEATURES"])
	var s: Vector2i = data.size()
	for grid_name: String in GRIDS:
		var rows: PackedStringArray = data.grid(grid_name)
		if rows.size() != s.y or Array(rows).any(func(r: String) -> bool: return r.length() != s.x):
			return null
	data.decals = (k.get("DECALS", {}) as Dictionary).duplicate()
	for o: Array in k.get("OBJECTS", []):
		data.objects.append({"id": migrate_id(String(o[0])), "pos": o[1] as Vector2,
				"extra": (o[2] as Dictionary).duplicate(true) if o.size() > 2 else {}})
	for t: Array in k.get("TILES", []):
		var c: Vector2i = t[1]
		data.stamps[Vector3i(c.x, c.y, int(t[0]))] = {"sheet": String(t[2]), "atlas": t[3] as Vector2i}
	if not k.has("MAP_MAKER") and not k.has("OBJECTS"):
		data._import_placements(k)
	return data


## An old object id as today's id: the catalog's `migrate_id` if it has one, else the
## small table above. Unknown ids pass through unchanged.
static func migrate_id(id: String) -> String:
	var current: String = Catalog.migrate_id(id)
	return current if current != id else String(LEGACY_IDS.get(id, id))


func _add(id: String, pos: Vector2, extra: Dictionary = {}) -> void:
	objects.append({"id": id, "pos": pos, "extra": extra})


## Reads the placement lists of a hand-written draft (the field v2 draft).
func _import_placements(k: Dictionary) -> void:
	for b: Array in k.get("BUILDINGS", []):
		_add("building_" + String(b[1]), b[2])
	for t: Array in k.get("TREES", []):
		var kind: String = t[0]
		_add("tree_" + kind, t[1])
	for r: Array in k.get("ROCKS", []):
		_add(String(r[0]), r[1])
	var rng := RandomNumberGenerator.new()
	rng.seed = 2611
	for g: Array in k.get("GRASS_CLUMPS", []):
		var centre: Vector2 = g[0]
		var radius: Vector2 = g[1]
		var y: float = -radius.y
		while y <= radius.y:
			var x: float = -radius.x
			while x <= radius.x:
				var p: Vector2 = (centre + Vector2(x + rng.randi_range(-3, 3), y + rng.randi_range(-2, 2))).round()
				var cell := Vector2i((p / TILE).floor())
				if ((p - centre) / radius).length() < 1.0 and inside(cell) and char_at("surfaces", cell) == ".":
					_add("tall_grass", p)
				x += 12.0
			y += 9.0
	for c: Array in k.get("CHESTS", []):
		_add("chest", c[1], {"flag": String(c[0]), "sols": int(c[2])})
	if k.has("HOOK_CHEST"):
		_add("chest", k["HOOK_CHEST"], {"sols": 20})
	for p: Array in k.get("PEAPODS", []):
		_add("peapod_" + String(p[0]), p[1])
	for s: Array in k.get("SIGNS", []):
		_add("sign", s[1], {"lines": [String(s[0]).trim_suffix("Sign") + " sign."]})
	for lamp: Vector2 in k.get("LAMPS", []):
		_add("lamppost", lamp)
	for bench: Array in k.get("BENCHES", []):
		_add(["bench_front", "bench_back", "bench_side"][int(bench[0])], bench[1])
	if k.has("GARDEN"):
		var g: Rect2i = k["GARDEN"]
		var gate: int = k.get("GARDEN_GATE_COL", -99)
		for x: int in range(g.position.x, g.end.x):
			for y: int in range(g.position.y, g.end.y):
				var edge: bool = x == g.position.x or x == g.end.x - 1 or y == g.position.y or y == g.end.y - 1
				if edge and not (y == g.position.y and (x == gate or x == gate + 1)):
					_add("fence_picket", Vector2(x * TILE + 8, y * TILE + 14))
		if gate >= 0:
			_add("garden_gate", Vector2((gate + 1) * TILE, g.position.y * TILE + 14))
	if k.has("EAST_GATE_COL"):
		var rows: Vector2i = k["EAST_GATE_ROWS"]
		_add("woods_gate", Vector2(int(k["EAST_GATE_COL"]) * TILE + 8, rows.x * TILE))
	var spawns: Dictionary = k.get("SPAWNS", {})
	if spawns.has(&"from_house"):
		_add("neo_start", spawns[&"from_house"])
