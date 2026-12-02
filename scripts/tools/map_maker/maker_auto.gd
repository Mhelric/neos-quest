extends RefCounted
## One-shot tools that change many cells at once: frame the map, smooth edges, scatter
## sprites, add a stream behind a waterfall. Each returns how many things it changed.

const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const TILE: int = 16


## A random walk of -1..1 with the same length as a side (a gently wobbling border).
static func _wobble(length: int, rng: RandomNumberGenerator, irregular: bool) -> Array[int]:
	var out: Array[int] = []
	var v: int = 0
	for i: int in length:
		if irregular:
			var roll: float = rng.randf()
			if roll < 0.22:
				v = maxi(v - 1, -1)
			elif roll > 0.78:
				v = mini(v + 1, 1)
		out.append(v)
	return out


## Fills a border `thickness` tiles deep on the chosen sides. kind: "forest" (T), "cliff"
## (level 2) or "water". sides: {n, s, w, e} bools. Clears what stood in the border.
static func frame_map(data: RefCounted, kind: String, thickness: int, sides: Dictionary,
		irregular: bool, rng: RandomNumberGenerator) -> int:
	var s: Vector2i = data.size()
	var wn: Array[int] = _wobble(s.x, rng, irregular)
	var ws: Array[int] = _wobble(s.x, rng, irregular)
	var ww: Array[int] = _wobble(s.y, rng, irregular)
	var we: Array[int] = _wobble(s.y, rng, irregular)
	var border: Dictionary = {}
	for y: int in s.y:
		for x: int in s.x:
			var inside: bool = false
			if sides.get("n", true) and y < thickness + wn[x]:
				inside = true
			if sides.get("s", true) and s.y - 1 - y < thickness + ws[x]:
				inside = true
			if sides.get("w", true) and x < thickness + ww[y]:
				inside = true
			if sides.get("e", true) and s.x - 1 - x < thickness + we[y]:
				inside = true
			if inside:
				border[Vector2i(x, y)] = true
	for c: Vector2i in border:
		match kind:
			"forest":
				data.put("heights", c, "T")
				data.put("surfaces", c, ".")
			"cliff":
				data.put("heights", c, "2")
				data.put("surfaces", c, ".")
			"water":
				data.put("heights", c, "0")
				data.put("surfaces", c, "~")
		data.put("features", c, ".")
		data.decals.erase(c)
		for layer_index: int in 3:
			data.stamps.erase(Vector3i(c.x, c.y, layer_index))
	for i: int in range(data.objects.size() - 1, -1, -1):
		var pos: Vector2 = data.objects[i]["pos"]
		if border.has(Vector2i((pos - Vector2(0, 1)) / float(TILE))):
			data.objects.remove_at(i)
	return border.size()


## Removes one-tile spikes and holes: a cell whose neighbours agree on another value (3 of 4)
## takes that value. Works on land heights and ground surfaces; cells with features are left.
static func smooth(data: RefCounted, rect: Rect2i, passes: int = 2) -> int:
	var changed: int = 0
	var area: Rect2i = rect.intersection(Rect2i(Vector2i.ZERO, data.size()))
	for _p: int in passes:
		var edits: Array = []
		for grid_name: String in ["heights", "surfaces"]:
			for y: int in range(area.position.y, area.end.y):
				for x: int in range(area.position.x, area.end.x):
					var c := Vector2i(x, y)
					if data.char_at("features", c) != ".":
						continue
					var own: String = data.char_at(grid_name, c)
					var counts: Dictionary = {}
					for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						var ch: String = data.char_at(grid_name, c + d)
						if ch != "":
							counts[ch] = int(counts.get(ch, 0)) + 1
					for ch: String in counts:
						if ch != own and int(counts[ch]) >= 3:
							edits.append([grid_name, c, ch])
		for e: Array in edits:
			if data.put(e[0], e[1], e[2]):
				changed += 1
		if edits.is_empty():
			break
	return changed


## Is a sprite allowed to stand at tile `c`? (not forest, cliff face, water, a feature)
static func ground_ok(data: RefCounted, faces: Dictionary, c: Vector2i, id: String, grass_only: bool) -> bool:
	if not data.inside(c) or data.char_at("heights", c) == "T" or faces.has(c):
		return false
	if data.char_at("features", c) != ".":
		return false
	var surface: String = data.char_at("surfaces", c)
	if surface == "~" or surface == "c":
		return false
	if id.begins_with("crop_"):
		return surface == "t"
	if grass_only:
		return surface == "."
	return true


## Scatters the sprites in `ids` over `rect` (tiles): about `density` per 100 tiles, only on
## suitable ground, at least `spacing` px from anything already there. Returns how many.
static func scatter(data: RefCounted, ids: PackedStringArray, rect: Rect2i, density: float,
		spacing: float, rng: RandomNumberGenerator, grass_only: bool = true) -> int:
	if ids.is_empty():
		return 0
	var area: Rect2i = rect.intersection(Rect2i(Vector2i.ZERO, data.size()))
	if area.size.x <= 0 or area.size.y <= 0:
		return 0
	var faces: Dictionary = data.find_faces()
	var wanted: int = maxi(1, roundi(density * area.size.x * area.size.y / 100.0))
	var grid: Dictionary = {}                          # spatial hash of positions
	for o: Dictionary in data.objects:
		var key := Vector2i((o["pos"] as Vector2) / (spacing * 2.0))
		if not grid.has(key):
			grid[key] = []
		(grid[key] as Array).append(o["pos"])
	var placed: int = 0
	var attempts: int = wanted * 8
	while placed < wanted and attempts > 0:
		attempts -= 1
		var id: String = ids[rng.randi() % ids.size()]
		var e: Dictionary = Catalog.entry(id)
		if e.is_empty() or e.get("cell", false):
			continue
		var p := Vector2(rng.randf_range(area.position.x * TILE, area.end.x * TILE),
				rng.randf_range(area.position.y * TILE, area.end.y * TILE)).snappedf(4.0)
		if not ground_ok(data, faces, Vector2i((p - Vector2(0, 1)) / float(TILE)), id, grass_only):
			continue
		var key := Vector2i(p / (spacing * 2.0))
		var crowded: bool = false
		for dx: int in range(-1, 2):
			for dy: int in range(-1, 2):
				for q: Vector2 in grid.get(key + Vector2i(dx, dy), []):
					if q.distance_to(p) < spacing:
						crowded = true
		if crowded:
			continue
		data.objects.append({"id": id, "pos": p, "extra": {}})
		if not grid.has(key):
			grid[key] = []
		(grid[key] as Array).append(p)
		placed += 1
	return placed


## Gives each waterfall lip a stream: if the cell above isn't water, paints `rows` rows of water
## above (same level, not forest). Returns the cells painted.
static func add_stream_above(data: RefCounted, lips: Array[Vector2i], rows: int = 2) -> int:
	var painted: int = 0
	for lip: Vector2i in lips:
		if data.char_at("surfaces", lip + Vector2i.UP) == "~":
			continue
		for dy: int in range(0, rows + 1):
			var t: Vector2i = lip - Vector2i(0, dy)
			if not data.inside(t) or data.level_of(t) != data.level_of(lip) or data.char_at("heights", t) == "T":
				break
			if data.put("surfaces", t, "~"):
				painted += 1
	return painted
