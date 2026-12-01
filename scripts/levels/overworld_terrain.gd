class_name OverworldTerrain
extends Node2D
## Builds an overworld area from three ASCII maps
## (docs/overworld_terrain_architecture.md section 4):
##   heights:  0 1 2 land levels, T forest canopy wall
##   surfaces: . grass, d dirt, ~ water, c cobble
##   features: . none, S front stairs, W waterfall, X cracked wall, B bridge
##             (S and W sit on a plateau's south lip; X is the centre of 3;
##             B is a 5x2 east-west or 3x4 north-south block over water)
## It paints the tile layers (v2 kit), spawns waterfalls, builds collision and
## ledge hops, and answers height_at(). Dirt and water are corner-matched: all
## 4 corners of a d or ~ cell are that material, so edges spill half a tile out.
## Cave mouths (G) aren't built yet and are reported as errors.

const TILE: int = 16
const OW: String = "res://assets/tilesets/overworld_16px/"
const WATER_PATH: String = "res://assets/tilesets/water_16px/overworld_water_v2_16px.png"
const SRC_GROUND: int = 0
const SRC_CLIFFS: int = 1
const SRC_WATER: int = 2
const SRC_CANOPY: int = 3
const CLIFF_GAP: float = 4.0
const BRIDGES: String = "res://assets/tilesets/village_16px/village_paths_bridges_16px.png"
## Bridge art by block size: its sheet region, the rail strips redrawn on the
## canopy layer (local px) and the strips that block Neo (local px).
const BRIDGE_KINDS: Dictionary = {
	Vector2i(5, 2): {"region": Rect2(0, 48, 80, 32), "rails": [Rect2(0, 22, 80, 10)],
			"walls": [Rect2(0, 0, 80, 5), Rect2(0, 29, 80, 3)]},
	Vector2i(3, 4): {"region": Rect2(80, 48, 48, 64), "rails": [Rect2(3, 0, 6, 64), Rect2(39, 0, 6, 64)],
			"walls": [Rect2(0, 0, 7, 64), Rect2(41, 0, 7, 64)]},
}
const STEP_INSET: float = 10.0
## Top-left atlas cells of the ground decals (GroundDetail layer).
const DECALS: Dictionary = {
	"clover": Vector2i(5, 0), "pebbles": Vector2i(6, 0), "dig_spot": Vector2i(7, 0),
	"daisy": Vector2i(0, 1), "blossom": Vector2i(4, 1),
}

var size: Vector2i = Vector2i.ZERO
var ground: TileMapLayer
var detail: TileMapLayer
var cliffs: TileMapLayer
var canopy_base: TileMapLayer
var canopy_overlay: TileMapLayer
## One record per waterfall: {run: Vector2i (lip cell), width, rows, name,
## rect: Rect2 (px), clear: Rect2 (no pond life in here)}.
var falls: Array[Dictionary] = []
## Bridge decks in px.
var bridges: Array[Rect2] = []
## Map mistakes found by build() (also push_error'd).
var errors: PackedStringArray = PackedStringArray()

var _heights: PackedStringArray
var _surfaces: PackedStringArray
var _features: PackedStringArray
## Face cell -> {lip: Vector2i, row: int, rows: int}.
var _faces: Dictionary = {}
var _stair_cells: Dictionary = {}
var _tileset: TileSet


# ------------------------------------------------------------------- build

func build(heights: PackedStringArray, surfaces: PackedStringArray, features: PackedStringArray,
		decals: Dictionary = {}) -> void:
	_heights = heights
	_surfaces = surfaces
	_features = features
	size = Vector2i(heights[0].length(), heights.size())
	for grid: PackedStringArray in [heights, surfaces, features]:
		if grid.size() != size.y or Array(grid).any(func(row: String) -> bool: return row.length() != size.x):
			_error("every map needs %d rows of %d characters" % [size.y, size.x])
			return
	_tileset = _make_tileset()
	ground = _layer("Ground", -10)
	detail = _layer("GroundDetail", -10)
	cliffs = _layer("Cliffs", -9)
	canopy_base = _layer("CanopyBase", -8)
	canopy_overlay = _layer("CanopyOverlay", 5)
	_find_faces()
	_paint_ground()
	_paint_cliffs()
	_paint_shadows()
	_paint_canopy()
	for cell: Vector2i in decals:
		detail.set_cell(cell, SRC_GROUND, DECALS[String(decals[cell])])
	_build_features()
	_build_collision()


func _error(message: String) -> void:
	errors.append(message)
	push_error("OverworldTerrain: " + message)


func _layer(layer_name: String, z: int) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = _tileset
	layer.z_index = z
	layer.collision_enabled = false
	add_child(layer)
	return layer


func _make_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "ground")
	ts.set_custom_data_layer_type(0, TYPE_STRING)
	var sheets: Array = [
		[SRC_GROUND, OW + "overworld_ground_v2_16px.png", "overworld_ground"],
		[SRC_CLIFFS, OW + "overworld_cliffs_v2_16px.png", "overworld_cliffs"],
		[SRC_WATER, WATER_PATH, "overworld_water"],
		[SRC_CANOPY, OW + "overworld_canopy_v2_16px.png", "overworld_canopy"],
	]
	for s: Array in sheets:
		var src: TileSetAtlasSource = TileAnimations.make_source(load(s[1]) as Texture2D, s[2])
		ts.add_source(src, s[0])
		for i: int in src.get_tiles_count():
			var c: Vector2i = src.get_tile_id(i)
			src.get_tile_data(c, 0).set_custom_data("ground", _material(s[0], c))
	return ts


## Footstep material of an atlas cell (also what WaterLife reads).
func _material(source: int, c: Vector2i) -> String:
	match source:
		SRC_GROUND:
			if c.y == 2 or c.y == 3:
				return "grass" if c == Vector2i(0, 2) else "dirt"
			return "stone" if c.y == 5 and c.x >= 4 else "grass"
		SRC_WATER:
			if c.y == 4:
				return "water"
			var idx: int = c.y * 4 + c.x / 4
			return "grass" if idx == 0 else ("water" if idx == 15 else "shore")
		SRC_CLIFFS:
			return "stone" if c.x >= 5 and c.x <= 8 and c.y <= 2 else "grass"
	return "grass"


# ----------------------------------------------------------------- queries

func _char(grid: PackedStringArray, c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.x >= size.x or c.y >= size.y:
		return ""
	return grid[c.y][c.x]


## Land level of a map cell: 0-2, or -1 for off the map and canopy.
func level_of(c: Vector2i) -> int:
	var ch: String = _char(_heights, c)
	return int(ch) if ch.is_valid_int() else -1


## Level at a position: -1 on stairs, cliff faces, water and canopy.
func height_at(pos: Vector2) -> int:
	var c := Vector2i(floori(pos.x / TILE), floori(pos.y / TILE))
	if _char(_features, c) == "B":
		return maxi(level_of(c), 0)
	if _faces.has(c) or _stair_cells.has(c) or _char(_surfaces, c) == "~":
		return -1
	if _char(_heights, c) == "T":
		return -1
	return maxi(level_of(c), 0)


func is_face(c: Vector2i) -> bool:
	return _faces.has(c)


## 16-corner index of `material` for a cell: NW 1, NE 2, SW 4, SE 8.
func corner_index(c: Vector2i, material: String) -> int:
	var idx: int = 0
	var corners: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	for i: int in 4:
		var v: Vector2i = c + corners[i]
		for d: Vector2i in corners:
			if _char(_surfaces, v - d) == material:
				idx |= 1 << i
				break
	return idx


## A lip is a plateau cell with a cliff face hanging below it.
func _is_lip(c: Vector2i) -> bool:
	var below: Dictionary = _faces.get(c + Vector2i.DOWN, {})
	return not below.is_empty() and below["lip"] == c


func _find_faces() -> void:
	_faces.clear()
	for y: int in size.y:
		for x: int in size.x:
			var c := Vector2i(x, y)
			var top: int = level_of(c)
			var low: int = level_of(c + Vector2i.DOWN)
			if top <= 0 or low < 0 or low >= top:
				continue
			var rows: int = 4 if top - low >= 2 else 2
			for r: int in rows:
				var f := Vector2i(x, y + 1 + r)
				if f.y < size.y:
					_faces[f] = {"lip": c, "row": r, "rows": rows}


# ------------------------------------------------------------------ paint

func _paint_ground() -> void:
	for y: int in size.y:
		for x: int in size.x:
			var c := Vector2i(x, y)
			var water: int = 0 if level_of(c) > 0 else corner_index(c, "~")
			var dirt: int = corner_index(c, "d")
			if water == 15:
				ground.set_cell(c, SRC_WATER, Vector2i(_water_variant(c) * 4, 4))
			elif water > 0:
				ground.set_cell(c, SRC_WATER, Vector2i((water % 4) * 4, water / 4))
			elif _char(_surfaces, c) == "c":
				ground.set_cell(c, SRC_GROUND, Vector2i(4 + (x * 3 + y) % 4, 5))
			elif dirt > 0:
				ground.set_cell(c, SRC_GROUND, Vector2i(dirt % 8, 2 + dirt / 8))
			else:
				ground.set_cell(c, SRC_GROUND, Vector2i(_grass_variant(c), 0))


## 70 / 12 / 8 / 5 / 5 % (reboot plan 14.1).
func _grass_variant(c: Vector2i) -> int:
	var h: int = (c.x * 73 + c.y * 139 + c.x * c.y * 17) % 100
	for i: int in 4:
		if h < [70, 82, 90, 95][i]:
			return i
	return 4


func _water_variant(c: Vector2i) -> int:
	return (c.x + c.y) % 4


func _paint_cliffs() -> void:
	for y: int in size.y:
		for x: int in size.x:
			var c := Vector2i(x, y)
			if _faces.has(c):
				cliffs.set_cell(c, SRC_CLIFFS, _face_tile(c))
			elif level_of(c) > 0:
				cliffs.set_cell(c, SRC_CLIFFS, _rim_tile(c))


func _rim_tile(c: Vector2i) -> Vector2i:
	var h: int = level_of(c)
	var low := func(d: Vector2i) -> bool: return level_of(c + d) < h
	var col: int = 0 if low.call(Vector2i.LEFT) else (2 if low.call(Vector2i.RIGHT) else 1)
	var row: int = 0 if low.call(Vector2i.UP) else (2 if low.call(Vector2i.DOWN) else 1)
	if col == 1 and row == 1:
		var inner: Dictionary = {
			Vector2i(-1, -1): Vector2i(3, 0), Vector2i(1, -1): Vector2i(4, 0),
			Vector2i(-1, 1): Vector2i(3, 1), Vector2i(1, 1): Vector2i(4, 1),
		}
		for d: Vector2i in inner:
			if low.call(d):
				return inner[d]
	return Vector2i(col, row)


func _face_tile(c: Vector2i) -> Vector2i:
	var f: Dictionary = _faces[c]
	var lip: Vector2i = f["lip"]
	var col: int = 1
	if not _same_face(lip + Vector2i.LEFT, lip):
		col = 0
	elif not _same_face(lip + Vector2i.RIGHT, lip):
		col = 2
	var row: int = f["row"]
	if f["rows"] == 4:
		if row == 1 or row == 2:
			return Vector2i(5 + col, 2 + row)
		return Vector2i(col, 3 if row == 0 else 4)
	if row == 0 and col == 1:
		var variants: Array[Vector2i] = [Vector2i(1, 3), Vector2i(3, 2), Vector2i(4, 2), Vector2i(9, 2)]
		return variants[(c.x * 7 + c.y * 3) % variants.size()]
	return Vector2i(col, 3 + row)


func _same_face(other: Vector2i, lip: Vector2i) -> bool:
	return _is_lip(other) and level_of(other) == level_of(lip)


## East cast shadows beside plateaus and faces, south shadows under faces.
func _paint_shadows() -> void:
	var raised := func(c: Vector2i) -> bool: return _faces.has(c) or level_of(c) > 0
	for y: int in size.y:
		for x: int in size.x:
			var c := Vector2i(x, y)
			if raised.call(c) or _char(_surfaces, c) != "." or corner_index(c, "~") > 0:
				continue
			var west: Vector2i = c + Vector2i.LEFT
			if raised.call(west):
				var col: int = 7
				if not raised.call(west + Vector2i.UP) and west.y > 0:
					col = 6
				elif not raised.call(west + Vector2i.DOWN):
					col = 8
				detail.set_cell(c, SRC_CLIFFS, Vector2i(col, 5))
				continue
			var above: Dictionary = _faces.get(c + Vector2i.UP, {})
			if not above.is_empty() and above["row"] == above["rows"] - 1:
				var edge: int = 0
				if not _faces.has(c + Vector2i(-1, -1)):
					edge = 1
				elif not _faces.has(c + Vector2i(1, -1)):
					edge = 2
				detail.set_cell(c, SRC_GROUND, Vector2i(edge, 4))


func _is_canopy(c: Vector2i) -> bool:
	var ch: String = _char(_heights, c)
	return ch == "T" or ch == ""


func _paint_canopy() -> void:
	var fills: Array[Vector2i] = [Vector2i(1, 1), Vector2i(1, 1), Vector2i(1, 1), Vector2i(3, 0),
			Vector2i(4, 0), Vector2i(5, 0)]
	for y: int in size.y:
		for x: int in size.x:
			var c := Vector2i(x, y)
			if _char(_heights, c) != "T":
				continue
			var col: int = 0 if not _is_canopy(c + Vector2i.LEFT) else (2 if not _is_canopy(c + Vector2i.RIGHT) else 1)
			var row: int = 0 if not _is_canopy(c + Vector2i.UP) else (2 if not _is_canopy(c + Vector2i.DOWN) else 1)
			var tile := Vector2i(col, row)
			if tile == Vector2i(1, 1):
				tile = fills[(x * 5 + y * 3) % fills.size()]
			canopy_base.set_cell(c, SRC_CANOPY, tile)
			# The top 8 px of a north edge's leaves draw over Neo.
			if row == 0:
				canopy_overlay.set_cell(c, SRC_CANOPY, Vector2i(3 + col, 3))
			# Trunks and shade under a south edge.
			if not _is_canopy(c + Vector2i.DOWN) and not _faces.has(c + Vector2i.DOWN):
				detail.set_cell(c + Vector2i.DOWN, SRC_CANOPY, Vector2i(col, 3))


# --------------------------------------------------------------- features

## Consecutive cells of `ch` per row: [{cell: Vector2i, width: int}].
func _runs(ch: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for y: int in size.y:
		var x: int = 0
		while x < size.x:
			if _features[y][x] != ch:
				x += 1
				continue
			var start: int = x
			while x < size.x and _features[y][x] == ch:
				x += 1
			out.append({"cell": Vector2i(start, y), "width": x - start})
	return out


func _build_features() -> void:
	if not _runs("G").is_empty():
		_error("feature 'G' isn't built yet")
	_build_bridges()
	for run: Dictionary in _runs("S"):
		_stamp_stairs(run["cell"], run["width"])
	for run: Dictionary in _runs("W"):
		_spawn_fall(run["cell"], run["width"])
	for run: Dictionary in _runs("X"):
		_stamp_cracked(run["cell"])


## Each connected block of B cells becomes one bridge: the deck under Neo and
## its rails again on the canopy layer, so he walks behind them.
func _build_bridges() -> void:
	var done: Dictionary = {}
	for y: int in size.y:
		for x: int in size.x:
			var c := Vector2i(x, y)
			if _char(_features, c) != "B" or done.has(c):
				continue
			var block := Vector2i.ONE
			while _char(_features, c + Vector2i(block.x, 0)) == "B":
				block.x += 1
			while _char(_features, c + Vector2i(0, block.y)) == "B":
				block.y += 1
			var whole: bool = true
			for dy: int in block.y:
				for dx: int in block.x:
					whole = whole and _char(_features, c + Vector2i(dx, dy)) == "B"
					done[c + Vector2i(dx, dy)] = true
			if not whole or not BRIDGE_KINDS.has(block):
				_error("bridge at %s is %s (5x2 or 3x4)" % [c, block])
				continue
			_add_bridge(Vector2(c * TILE), BRIDGE_KINDS[block])


func _add_bridge(pos: Vector2, kind: Dictionary) -> void:
	var texture: Texture2D = load(BRIDGES) as Texture2D
	var region: Rect2 = kind["region"]
	_region_sprite(self, "BridgeDeck", texture, region, pos, -8)
	for rail: Rect2 in kind["rails"]:
		add_overhead(texture, Rect2(region.position + rail.position, rail.size), pos + rail.position)
	var body: StaticBody2D = _body("BridgeRails")
	for wall: Rect2 in kind["walls"]:
		_shape(body, Rect2(pos + wall.position, wall.size))
	bridges.append(Rect2(pos, region.size))


## Draws part of a sheet above Neo (bridge rails, eaves, archway tops).
func add_overhead(texture: Texture2D, region: Rect2, pos: Vector2) -> Sprite2D:
	return _region_sprite(canopy_overlay, "Overhead", texture, region, pos, 0)


func _region_sprite(parent: Node, node_name: String, texture: Texture2D, region: Rect2,
		pos: Vector2, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = node_name
	s.texture = texture
	s.region_enabled = true
	s.region_rect = region
	s.centered = false
	s.position = pos
	s.z_index = z
	parent.add_child(s, true)
	return s


func _stamp_stairs(lip: Vector2i, width: int) -> void:
	if width > 3:
		_error("stairs at %s are %d wide (1-3)" % [lip, width])
		return
	var columns: Array = [[8], [5, 7], [5, 6, 7]][width - 1]
	for i: int in width:
		var top: Vector2i = lip + Vector2i(i, 0)
		var below: Dictionary = _faces.get(top + Vector2i.DOWN, {})
		if not _is_lip(top) or below["rows"] != 2:
			_error("stairs at %s need a 2-row south cliff face" % top)
			return
		for r: int in 3:
			var cell: Vector2i = top + Vector2i(0, r)
			cliffs.set_cell(cell, SRC_CLIFFS, Vector2i(columns[i], r))
			_stair_cells[cell] = true


func _spawn_fall(lip: Vector2i, width: int) -> void:
	if width != 2 and width != 3:
		_error("waterfall at %s is %d wide (2 or 3)" % [lip, width])
		return
	var rows: int = 0
	for i: int in width:
		var top: Vector2i = lip + Vector2i(i, 0)
		var here: int = _faces[top + Vector2i.DOWN]["rows"] if _is_lip(top) else 0
		if here == 0 or (rows != 0 and here != rows):
			_error("waterfall at %s needs one even south cliff face" % lip)
			return
		rows = here
	var wide: String = "_3w" if width == 3 else ""
	var fall_name: String = "cliff_waterfall" + wide + ("_tall" if rows == 4 else "")
	if width == 3 and rows == 4:
		fall_name = "cliff_waterfall_3w_tall"
	var x: float = lip.x * TILE
	var top_y: float = (lip.y + 1) * TILE
	var foot: float = top_y + rows * TILE
	var rect := Rect2(x, top_y, width * TILE, rows * TILE)
	_loop_sprite("Waterfall", fall_name, rect.position, -8)
	_loop_sprite("WaterfallApron", "waterfall_apron" + wide, Vector2(x - TILE, foot), -9)
	_loop_sprite("WaterfallSplash", "waterfall_splash" + wide, Vector2(x, foot - 5.0), -8)
	falls.append({"run": lip, "width": width, "rows": rows, "name": fall_name, "rect": rect,
			"clear": Rect2(x - TILE, top_y, (width + 2) * TILE, (rows + 1) * TILE)})


func _loop_sprite(node_name: String, entry_name: String, pos: Vector2, z: int) -> void:
	var s := AnimatedSprite2D.new()
	s.name = node_name
	s.sprite_frames = TileAnimations.block_frames(entry_name)
	s.centered = false
	s.position = pos
	s.z_index = z
	add_child(s, true)
	s.play(&"default")


func _stamp_cracked(centre: Vector2i) -> void:
	var origin: Vector2i = centre + Vector2i(-1, 1)
	if not (_faces.has(origin) and _faces.has(origin + Vector2i(2, 1))):
		_error("cracked wall at %s needs 3 columns of cliff face" % centre)
		return
	var s := Sprite2D.new()
	s.name = "CrackedWall"
	var at := AtlasTexture.new()
	at.atlas = load(OW + "cliff_caves_v2_16px.png") as Texture2D
	at.region = Rect2(48, 0, 48, 32)
	s.texture = at
	s.centered = false
	s.position = Vector2(origin * TILE)
	s.z_index = -9
	add_child(s)


# -------------------------------------------------------------- collision

func _body(body_name: String) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = body_name
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	return body


func _shape(body: StaticBody2D, r: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = r.size
	shape.shape = box
	shape.position = r.get_center()
	body.add_child(shape)


func _build_collision() -> void:
	var cliff: StaticBody2D = _body("CliffBody")
	cliff.add_to_group(&"cliff")
	var solid: StaticBody2D = _body("SolidBody")
	for y: int in size.y:
		_collide_faces(cliff, y)
		for x: int in size.x:
			var c := Vector2i(x, y)
			var px := Vector2(c * TILE)
			var h: int = level_of(c)
			if h > 0:
				if y > 0 and level_of(c + Vector2i.UP) >= 0 and level_of(c + Vector2i.UP) < h:
					_shape(cliff, Rect2(px + Vector2(0, -2), Vector2(TILE, 6)))
				if x > 0 and level_of(c + Vector2i.LEFT) < h and not _faces.has(c):
					_shape(cliff, Rect2(px + Vector2(-2, 0), Vector2(5, TILE)))
				if x < size.x - 1 and level_of(c + Vector2i.RIGHT) < h and not _faces.has(c):
					_shape(cliff, Rect2(px + Vector2(TILE - 3, 0), Vector2(5, TILE)))
			if _char(_heights, c) == "T":
				_shape(solid, Rect2(px, Vector2(TILE, TILE)))
			elif not _faces.has(c) and h <= 0 and _char(_features, c) != "B":
				_collide_water(solid, c)
	_build_ledges()


## The faces on row `y`, plus a CLIFF_GAP strip on the lips above them, as
## merged runs that reach STEP_INSET px into any stair opening beside them.
func _collide_faces(body: StaticBody2D, y: int) -> void:
	for lips: bool in [false, true]:
		var start: int = -1
		for x: int in size.x + 1:
			var c := Vector2i(x, y)
			var is_solid: bool = x < size.x and not _stair_cells.has(c) \
					and (_is_lip(c) if lips else _faces.has(c))
			if is_solid and start < 0:
				start = x
			elif not is_solid and start >= 0:
				var x0: float = start * TILE
				var x1: float = x * TILE
				if _stair_cells.has(Vector2i(start - 1, y)):
					x0 -= _stair_inset(Vector2i(start - 1, y))
				if _stair_cells.has(c):
					x1 += _stair_inset(c)
				var top: float = y * TILE + (TILE - CLIFF_GAP if lips else 0.0)
				_shape(body, Rect2(x0, top, x1 - x0, CLIFF_GAP if lips else float(TILE)))
				start = -1


func _stair_inset(c: Vector2i) -> float:
	var left: int = c.x
	var right: int = c.x
	while _stair_cells.has(Vector2i(left - 1, c.y)):
		left -= 1
	while _stair_cells.has(Vector2i(right + 1, c.y)):
		right += 1
	return minf(STEP_INSET, ((right - left + 1) * TILE - 12) / 2.0)


func _collide_water(body: StaticBody2D, c: Vector2i) -> void:
	var idx: int = corner_index(c, "~")
	var n: int = (idx & 1) + ((idx >> 1) & 1) + ((idx >> 2) & 1) + ((idx >> 3) & 1)
	var px := Vector2(c * TILE)
	var half: float = TILE / 2.0
	if n >= 3 or idx == 6 or idx == 9:
		_shape(body, Rect2(px, Vector2(TILE, TILE)))
	elif idx == 3:
		_shape(body, Rect2(px, Vector2(TILE, half)))
	elif idx == 12:
		_shape(body, Rect2(px + Vector2(0, half), Vector2(TILE, half)))
	elif idx == 5:
		_shape(body, Rect2(px, Vector2(half, TILE)))
	elif idx == 10:
		_shape(body, Rect2(px + Vector2(half, 0), Vector2(half, TILE)))


## A one-way hop along every plain south face that drops onto open ground.
func _build_ledges() -> void:
	var cracked: Dictionary = {}
	for run: Dictionary in _runs("X"):
		for dx: int in [-1, 0, 1]:
			cracked[(run["cell"] as Vector2i) + Vector2i(dx, 0)] = true
	for y: int in size.y:
		var start: int = -1
		for x: int in size.x + 1:
			var c := Vector2i(x, y)
			var open: bool = x < size.x and _is_lip(c) and _features[y][x] == "." and not cracked.has(c) \
					and _faces[c + Vector2i.DOWN]["rows"] == 2 and level_of(c) == 1 \
					and y + 3 < size.y and height_at(Vector2((x + 0.5) * TILE, (y + 3.5) * TILE)) == 0
			if open and start < 0:
				start = x
			elif not open and start >= 0:
				var face_top: float = (y + 1) * TILE
				LedgeEdge.make(self, "LedgeEdge", Rect2(start * TILE, face_top - CLIFF_GAP - 2.0,
						(x - start) * TILE, 10.0), face_top + 2 * TILE + 7.0)
				start = -1
