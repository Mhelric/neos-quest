extends Level
## Dawnhearth outskirts (16 px): the field right outside Arthur's house,
## built from docs/dawnhearth_field_blueprint.md (Antigravity's layout,
## polished by Claude Code). 68 x 44 tiles, 8 zones:
##   1 Arthur's homestead     2 Arthur's weed garden   3 Dawnhearth hamlet row
##   4 Dawn-Blossom Overlook  5 Mirror-Dawn Lake       6 Whispering Woods gate
##   7 Sunlit High Lookout    8 Pine Timber Hollow
##
## Everything is built from code at startup: ground, dirt roads and the lake
## use corner matching (16 variants from which of a tile's 4 corners are dirt
## or water), plateaus use the carved cliff-steps tileset, and props come from
## the 16 px overworld pack. The east gate stays shut until Neo beats the two
## Peapods on the woods road; then it opens and Ari flies in (once).

const TILE: int = 16
const W_TILES: int = 68
const H_TILES: int = 44
const SRC: int = 0
const OW: String = "res://assets/tilesets/overworld_16px/"
const PROPS: Texture2D = preload("res://assets/r0_placeholder/props_16.png")
const PROPS_JSON: String = "res://assets/r0_placeholder/props.json"
const CLIFF_TEX: Texture2D = preload("res://assets/tilesets/overworld_16px/cliff_stairs_16px.png")
const MEADOW_TEX: Texture2D = preload("res://assets/tilesets/overworld_16px/anim_meadow_grass_4f.png")
const FENCES: Texture2D = preload("res://assets/tilesets/overworld_16px/fences_gates_16x16.png")
const DOOR_TEX: Texture2D = preload("res://assets/tilesets/buildings_16px/arthurs_house_door_16px.png")
const DIRT_TEX: Texture2D = preload("res://assets/tilesets/overworld_16px/dirt_path_smooth_16px.png")
const PATHS_TEX: Texture2D = preload("res://assets/tilesets/village_16px/village_paths_bridges_16px.png")
const VILLAGE: String = "res://assets/tilesets/village_16px/"
const PEAPOD_SCENE: PackedScene = preload("res://scenes/enemies/peapod_r0.tscn")
const HOUSE_SCENE: String = "res://scenes/levels/arthurs_house_16.tscn"

# ------------------------------------------------------------------ layout

## Dirt vertices (corner points, not tiles): a run of vertices a..b shows as
## dirt from about a - 0.5 to b + 0.5 tiles.
const DIRT_VERTS: Array[Rect2i] = [
	Rect2i(7, 11, 10, 4),    # Arthur's courtyard
	Rect2i(8, 12, 40, 3),    # Dawnhearth lane: courtyard -> overlook slope
	Rect2i(10, 14, 3, 4),    # spur to the garden's double gate (cols 10-11)
	Rect2i(18, 14, 3, 17),   # west lake road
	Rect2i(18, 29, 26, 2),   # south lake road
	Rect2i(41, 14, 3, 17),   # east lake road
	Rect2i(41, 21, 27, 3),   # Whispering Woods road -> east gate
	Rect2i(54, 15, 3, 7),    # overlook front-steps spur
	Rect2i(26, 30, 2, 12),   # south spur -> lookout east slope
	Rect2i(41, 30, 3, 10),   # timber trail -> pine ridge hillside steps
	Rect2i(36, 39, 6, 2),    # woodcutter's yard
	Rect2i(48, 40, 6, 2),    # pine hollow (under the grand steps)
	Rect2i(14, 42, 3, 1),    # lookout's hidden south alcove
]
## Mirror-Dawn Lake (water vertices) and its islet (land vertices cut out).
const WATER_VERTS: Array[Rect2i] = [
	Rect2i(24, 19, 15, 9),
	Rect2i(26, 18, 10, 1),
	Rect2i(23, 21, 1, 5),
	Rect2i(39, 21, 1, 5),
]
const ISLET_VERTS: Rect2i = Rect2i(30, 22, 4, 2)

## Plateaus (tiles): top rows y..y+h-1, then a 2-row cliff face.
## front: [first column, width] carved front steps (always 3 wide);
## slope_w/slope_e: 3x4 hillside steps at the bottom corner, walked along
## the diagonal (StairSlope).
const PLATEAUS: Array[Dictionary] = [
	{"name": "Overlook", "rect": Rect2i(50, 3, 14, 10), "front": [[54, 3]], "slope_w": true},
	{"name": "Lookout", "rect": Rect2i(7, 33, 17, 7), "front": [[14, 3]], "slope_e": true},
	{"name": "PineRidge", "rect": Rect2i(46, 33, 13, 5), "front": [[49, 3]], "slope_w": true},
]
## Neo stops this far (px) short of a plateau's front edge and side edges.
const CLIFF_GAP: float = 4.0
const SIDE_GAP: float = 3.0
## The face reaches this far (px) into a front-steps opening on each side.
## The step tiles have a 5 px stone border before the planks, and Neo's body
## is 5 px wider than his feet on each side: 10 keeps his whole sprite on the
## planks, never over the cliff face beside them.
const STEP_INSET: float = 10.0
## Cobbled village square in front of the store and the inn (tiles).
const PLAZA: Rect2i = Rect2i(28, 11, 17, 5)
## The wooden footbridge from the north bank to the islet (tiles).
const BRIDGE: Rect2i = Rect2i(30, 17, 3, 5)

## Buildings: [name, texture, manifest key, foot position (px), door kind].
const BUILDINGS: Array = [
	["ArthursHouse", "arthurs_house_16px.png", "arthurs_house", Vector2(190, 176), "enter"],
	["HerbalistCottage", "cottage_steep_gable_16px.png", "cottage_steep_gable", Vector2(372, 168), "locked"],
	["GeneralStore", "village_general_store_16px.png", "village_general_store", Vector2(520, 176), "locked"],
	["RisingDawnInn", "village_inn_16px.png", "village_inn", Vector2(688, 176), "locked"],
	["WoodcutterCottage", "cottage_tall_peak_16px.png", "cottage_tall_peak", Vector2(600, 612), "locked"],
]
const LOCKED_LINES: Dictionary = {
	"HerbalistCottage": ["The herbalist's door is locked.", "A note on it reads: \"Out picking herbs by the lake. Back by dusk!\""],
	"GeneralStore": ["\"CLOSED for stocktaking.\"", "Through the window: rope, lamp oil, and a very smug cat."],
	"RisingDawnInn": ["The Rising Dawn Inn. The door is barred this early.", "Something smells like onion soup."],
	"WoodcutterCottage": ["The woodcutter's door is locked.", "Loud snoring rumbles from inside."],
}
## Chimney tops in each building picture (px from its top-left), for smoke.
const CHIMNEYS: Dictionary = {
	"arthurs_house": Vector2(114, 9), "cottage_steep_gable": Vector2(84, 21),
	"cottage_tall_peak": Vector2(89, 14), "village_general_store": Vector2(115, 12),
	"village_inn": Vector2(27, 8),
}

## Interior trees: [kind, x, y] foot positions (px). Kinds: oak, blossom,
## pine and the oak variants oak_young / oak_branchy / oak_bigleaf / oak_old.
const TREES: Array = [
	# 1 homestead
	["blossom", 76, 172], ["oak_old", 40, 124], ["pine", 296, 116],
	# 3 village
	["oak_young", 782, 120],
	# 4 overlook
	["blossom", 842, 82], ["blossom", 922, 76], ["blossom", 990, 94], ["blossom", 986, 172],
	# 5 lake
	["oak_bigleaf", 352, 300], ["blossom", 360, 450], ["oak_branchy", 640, 296], ["oak", 636, 446],
	# 6 woods road
	["oak_branchy", 726, 300], ["pine", 990, 286], ["oak_old", 1030, 448], ["pine", 1052, 300],
	["oak_young", 1062, 440],
	# south meadow
	["pine", 468, 548], ["oak_bigleaf", 462, 664], ["blossom", 360, 502], ["oak", 744, 486],
	# woodcutter's yard
	["pine", 530, 560], ["pine", 676, 664], ["oak_old", 704, 560],
	# 7 lookout
	["blossom", 214, 626], ["oak_young", 312, 572], ["pine", 344, 562],
	# 8 pine ridge
	["pine", 904, 552], ["pine", 790, 548], ["oak_branchy", 1000, 604], ["pine", 1020, 520],
]
const BUSHES: Array[Vector2] = [
	Vector2(84, 312), Vector2(236, 312), Vector2(84, 450), Vector2(236, 450),
	Vector2(344, 424), Vector2(352, 438), Vector2(712, 412), Vector2(812, 470), Vector2(896, 452),
	Vector2(258, 520), Vector2(1036, 246), Vector2(452, 520), Vector2(1000, 650), Vector2(330, 120),
	Vector2(800, 330),
]
## [kind, x, y]: rock_big / rock_mossy / rock_small / rock_mossy_small.
const ROCKS: Array = [
	["rock_small", 374, 286], ["rock_small", 618, 452],
	["rock_big", 746, 420], ["rock_mossy", 826, 440], ["rock_big", 954, 462],
	["rock_mossy_small", 932, 148],
	["rock_big", 138, 572], ["rock_mossy", 192, 552],
	["rock_mossy", 736, 668], ["rock_small", 250, 686],
]
## Tall grass clumps (cuttable), scattered organically: [x, y, radius x,
## radius y, density 0..1] in px. Tufts thin out towards the edges and skip
## dirt, water, cliffs and anything solid.
const GRASS_CLUMPS: Array = [
	[112, 334, 30, 22, 0.95], [212, 336, 26, 20, 0.9],     # garden weeds, north beds
	[204, 418, 30, 22, 0.9],                               # garden weeds, south bed
	[400, 284, 30, 9, 0.7], [610, 288, 22, 9, 0.6],        # north lake bank
	[300, 430, 16, 26, 0.6],                               # west shore
	[790, 452, 36, 16, 0.8], [904, 478, 30, 14, 0.7],      # woods road meadow
	[870, 300, 26, 12, 0.6],                               # under the overlook
	[470, 590, 36, 18, 0.75], [690, 520, 22, 10, 0.5],     # south meadow
	[260, 600, 26, 14, 0.6], [110, 610, 22, 12, 0.5],      # lookout top
	[960, 560, 30, 14, 0.6],                               # pine ridge
	[1040, 180, 18, 30, 0.5], [60, 360, 12, 40, 0.45],     # field edges
]
## [view (0 front, 1 back, 2 right side), x, y]
const BENCHES: Array = [[0, 92, 196], [1, 584, 268], [2, 344, 372], [0, 920, 138]]
const LAMPS: Array[Vector2] = [
	Vector2(270, 184), Vector2(776, 190), Vector2(852, 186),
	Vector2(344, 330), Vector2(992, 330), Vector2(992, 410), Vector2(672, 466),
]
## The village square's hanging lanterns and banners (px foot positions).
const LANTERNS: Array[Vector2] = [Vector2(438, 182), Vector2(596, 182), Vector2(452, 258), Vector2(716, 258)]
const BANNERS: Array[Vector2] = [Vector2(436, 258), Vector2(732, 258)]
## Static village props from village_props_static_16px.png: [rect key, x, y, solid width].
const VILLAGE_PROPS: Array = [
	["notice_board", 476, 252, 20], ["market_stall_red", 660, 254, 40], ["flowerbed_planter", 414, 188, 28],
	["flower_pot_small", 344, 180, 8], ["water_trough", 984, 276, 20], ["hay_bale_big", 944, 272, 18],
	["firewood_stack", 652, 628, 18], ["wood_cart", 504, 648, 30], ["hay_bale_small", 480, 626, 12],
	["milepost_sign", 776, 320, 6],
]
## Arthur's vegetable beds (veggie_patches_16px.png): [kind, x, y].
const VEGGIE_BEDS: Array = [["cabbage", 104, 438], ["carrot", 140, 438]]
## Animated village props: [kind, x, y].
const VILLAGE_ANIMS: Array = [["village_well", 548, 252], ["clothesline", 290, 140], ["clothesline", 500, 598]]
## [name, x, y, lines]
const SIGNS: Array = [
	["SmithySign", 236, 186, ["Arthur's Smithy.", "Dawnhearth's finest blades and horseshoes."]],
	["GardenSign", 210, 278, ["Arthur's garden.", "Please cut the weeds, not the fence."]],
	["CrossroadsSign", 750, 250, ["West: Dawnhearth square.", "Northeast: Dawn-Blossom Overlook.", "East: the Whispering Woods."]],
	["GateSign", 958, 324, ["East: the Whispering Woods.", "Peapods spotted near the gate. Keep your shield up!"]],
	["TimberSign", 632, 474, ["Old Timber Trail.", "South: the woodcutter's yard. East: the pine ridge."]],
	["IsletSign", 464, 270, ["Islet footbridge.", "Mind the lily pads. They're not stepping stones."]],
]
## Breakables: [kind (crate / barrel / vase), x, y]
const BREAKABLES: Array = [
	["crate", 284, 168], ["barrel", 300, 172], ["vase", 128, 184], ["vase", 140, 186],
	["vase", 330, 182], ["vase", 576, 186], ["barrel", 748, 182], ["crate", 612, 188],
	["crate", 628, 660], ["barrel", 646, 662],
	["vase", 198, 576], ["vase", 212, 580],
	["crate", 888, 564], ["barrel", 906, 570], ["vase", 872, 572],
]
## Chests: [flag, x, y, sols]
const CHESTS: Array = [
	[&"field_chest_overlook", 968, 112, 20], [&"field_chest_lookout", 168, 574, 30],
	[&"field_chest_islet", 504, 364, 15],
]
## Peapods: [variant, x, y, guards the gate]
const PEAPODS: Array = [
	["blossom", 880, 110, false],
	["classic", 824, 364, true], ["classic", 920, 392, true],
	["sunband", 248, 584, false],
	["acorn", 808, 656, false],
]
const PEA_ROWS: Dictionary = {"classic": 0, "acorn": 1, "blossom": 2, "sunband": 3}

## Fences (tiles): the garden is a picket box with a two-leaf gate in its
## north side (cols GARDEN_GATE_COL and the next); everything else is rail.
const GARDEN: Rect2i = Rect2i(4, 18, 12, 11)    # cols 4-15, rows 18-28
const GARDEN_GATE_COL: int = 10
## Long rail fences: [from, to] tiles, horizontal runs with capped ends.
const RAIL_RUNS: Array = [
	[Vector2i(57, 18), Vector2i(62, 18)],  # paddock under the overlook
]
const EAST_GATE_COL: int = 63
const EAST_GATE_ROWS: Vector2i = Vector2i(21, 24)   # rows 21-23: the gateway (WoodsGate)
const EAST_FENCE_ROWS: Array[Vector2i] = [Vector2i(17, 21), Vector2i(24, 28)]
const ARI_ARRIVAL: Vector2 = Vector2(1040, 360)

var _ground: TileMapLayer
var _cliff_src: int = -1
var _meadow_src: int = -1
var _water_src: int = -1
var _dirt_src: int = -1
var _regions: Dictionary = {}
var _gate_pods_left: int = 0
var _woods_gate: WoodsGate
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_ground = $Ground
	_rng.seed = 2611
	_regions = SpriteSheetLoader.load_json(PROPS_JSON)
	_build_tileset()
	_paint_ground()
	_paint_plateaus()
	_add_water_life()
	_build_bounds()
	_build_water_collision()
	_build_plateau_collision()
	_build_buildings()
	_build_village()
	_build_fences()
	_build_trees()
	_build_nature()
	_build_fixtures()
	_build_breakables()
	_build_chests()
	_build_east_gate()
	if SceneTransition.last_spawn_id == &"":
		# Started straight here (F6): Neo already has his sword and shield.
		GameState.has_sword = true
		GameState.has_shield = true
	# Demo: Ari travels with Neo from the start.
	GameState.set_flag(&"ari_joined")
	super._ready()
	_spawn_peapods()


# ------------------------------------------------------------------ tiles

func _build_tileset() -> void:
	var ts: TileSet = _ground.tile_set.duplicate() as TileSet
	_water_src = WaterLife.add_lively_source(ts)
	var cliff := TileSetAtlasSource.new()
	cliff.texture = CLIFF_TEX
	cliff.texture_region_size = Vector2i(TILE, TILE)
	_cliff_src = ts.add_source(cliff)
	for y: int in 5:
		for x: int in 13:
			var c := Vector2i(x, y)
			cliff.create_tile(c)
			var kind: String = "dirt"
			if x <= 2:
				kind = "grass" if y <= 2 else "stone"
			cliff.get_tile_data(c, 0).set_custom_data("ground", kind)
	# Rounder dirt-path edges (same corner-index layout as the dirt rows of
	# the placeholder tileset, at (idx % 8, idx / 8)).
	var base: TileSetAtlasSource = ts.get_source(SRC) as TileSetAtlasSource
	var dirt := TileSetAtlasSource.new()
	dirt.texture = DIRT_TEX
	dirt.texture_region_size = Vector2i(TILE, TILE)
	_dirt_src = ts.add_source(dirt)
	for idx: int in range(1, 16):
		var c := Vector2i(idx % 8, idx / 8)
		dirt.create_tile(c)
		var bd: TileData = base.get_tile_data(Vector2i(idx % 8, 1 + idx / 8), 0)
		dirt.get_tile_data(c, 0).set_custom_data("ground", bd.get_custom_data("ground") if bd != null else "dirt")
	var meadow := TileSetAtlasSource.new()
	meadow.texture = MEADOW_TEX
	meadow.texture_region_size = Vector2i(TILE, TILE)
	_meadow_src = ts.add_source(meadow)
	meadow.create_tile(Vector2i.ZERO)
	meadow.set_tile_animation_columns(Vector2i.ZERO, 4)
	meadow.set_tile_animation_frames_count(Vector2i.ZERO, 4)
	meadow.set_tile_animation_speed(Vector2i.ZERO, 3.0)
	meadow.get_tile_data(Vector2i.ZERO, 0).set_custom_data("ground", "grass")
	_ground.tile_set = ts


func _paint_ground() -> void:
	for y: int in H_TILES:
		for x: int in W_TILES:
			var cell := Vector2i(x, y)
			var water: int = _water_index(cell)
			var dirt: int = corner_index(cell, DIRT_VERTS)
			if water > 0:
				_ground.set_cell(cell, _water_src, WaterLife.tile_for(water, cell))
			elif dirt > 0:
				_ground.set_cell(cell, _dirt_src, Vector2i(dirt % 8, dirt / 8))
			elif absi(hash(cell * 7 + Vector2i(3, 1))) % 100 < 4:
				_ground.set_cell(cell, _meadow_src, Vector2i.ZERO)
			else:
				_ground.set_cell(cell, SRC, Vector2i(_grass_variant(cell), 0))


## Which of the cell's 4 corners lie in `verts`: TL | TR<<1 | BL<<2 | BR<<3.
static func corner_index(cell: Vector2i, verts: Array[Rect2i]) -> int:
	var idx: int = 0
	var corners: Array[Vector2i] = [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]
	for i: int in 4:
		for r: Rect2i in verts:
			if r.has_point(corners[i]):
				idx |= 1 << i
				break
	return idx


func _water_index(cell: Vector2i) -> int:
	var idx: int = corner_index(cell, WATER_VERTS)
	var corners: Array[Vector2i] = [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]
	for i: int in 4:
		if ISLET_VERTS.has_point(corners[i]):
			idx &= ~(1 << i)
	return idx


func _grass_variant(cell: Vector2i) -> int:
	var h: int = absi(hash(cell)) % 100
	if h < 4:
		return 4
	if h < 7:
		return 5
	if h < 14:
		return 6
	if h < 22:
		return 7
	return h % 4


func _cliff(cell: Vector2i, atlas: Vector2i) -> void:
	_ground.set_cell(cell, _cliff_src, atlas)


func _paint_plateaus() -> void:
	for p: Dictionary in PLATEAUS:
		var r: Rect2i = p["rect"]
		for y: int in range(r.position.y, r.end.y + 2):
			for x: int in range(r.position.x, r.end.x):
				var c: int = 0 if x == r.position.x else (2 if x == r.end.x - 1 else 1)
				var row: int
				if y < r.end.y:
					row = 0 if y == r.position.y else (2 if y == r.end.y - 1 else 1)
				else:
					row = 3 + (y - r.end.y)
				_cliff(Vector2i(x, y), Vector2i(c, row))
		var last: int = r.end.y - 1
		for f: Array in p.get("front", []):
			var x0: int = int(f[0])
			var w: int = int(f[1])
			for i: int in w:
				var kind: int = 6 if w == 1 else (3 if i == 0 else (5 if i == w - 1 else 4))
				for dr: int in 3:
					_cliff(Vector2i(x0 + i, last + dr), Vector2i(kind, dr))
		if p.get("slope_w", false):
			for dr: int in 4:
				for dc: int in 3:
					_cliff(Vector2i(r.position.x - 2 + dc, last - 1 + dr), Vector2i(10 + dc, dr))
		if p.get("slope_e", false):
			for dr: int in 4:
				for dc: int in 3:
					_cliff(Vector2i(r.end.x - 1 + dc, last - 1 + dr), Vector2i(7 + dc, dr))
		for top: int in p.get("mid_w", []):
			for dr: int in 2:
				for dc: int in 2:
					_cliff(Vector2i(r.position.x - 1 + dc, top + dr), Vector2i(5 + dc, 3 + dr))
		for top: int in p.get("mid_e", []):
			for dr: int in 2:
				for dc: int in 2:
					_cliff(Vector2i(r.end.x - 1 + dc, top + dr), Vector2i(3 + dc, 3 + dr))


func _add_water_life() -> void:
	var life := WaterLife.new()
	life.name = "WaterLife"
	life.lily_pads = 7
	life.leaves = 5
	life.fish = 3
	add_child(life)
	life.layer_path = life.get_path_to(_ground)


# ------------------------------------------------------------------ collision

func _wall(r: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.position = r.get_center()
	body.add_child(shape)
	add_child(body)
	return body


func _build_bounds() -> void:
	var w: float = W_TILES * TILE
	var h: float = H_TILES * TILE
	_wall(Rect2(-16, -16, w + 32, 40))        # north, behind the tree line
	_wall(Rect2(-16, h - 12, w + 32, 28))     # south
	_wall(Rect2(-16, -16, 30, h + 32))        # west
	_wall(Rect2(w - 10, -16, 26, h + 32))     # east (the woods beyond the gate)


func _build_water_collision() -> void:
	for y: int in H_TILES:
		for x: int in W_TILES:
			if BRIDGE.has_point(Vector2i(x, y)):
				continue
			var idx: int = _water_index(Vector2i(x, y))
			var n: int = (idx & 1) + ((idx >> 1) & 1) + ((idx >> 2) & 1) + ((idx >> 3) & 1)
			var cell := Rect2(x * TILE, y * TILE, TILE, TILE)
			if n >= 3 or idx == 6 or idx == 9:
				_wall(cell)
			elif idx == 3:
				_wall(Rect2(cell.position, Vector2(TILE, TILE / 2.0)))
			elif idx == 12:
				_wall(Rect2(cell.position + Vector2(0, TILE / 2.0), Vector2(TILE, TILE / 2.0)))
			elif idx == 5:
				_wall(Rect2(cell.position, Vector2(TILE / 2.0, TILE)))
			elif idx == 10:
				_wall(Rect2(cell.position + Vector2(TILE / 2.0, 0), Vector2(TILE / 2.0, TILE)))


## Each plateau: its 2-row cliff face is solid except where the front steps
## are carved, and walls run along its north, west and east rims. Neo stops
## a few px short of the front and side edges (CLIFF_GAP, SIDE_GAP) instead
## of standing right on them, and at the front edge he can hop down to the
## ground with [E] (a LedgeEdge per stretch of face). A hillside slope opens
## the rim at the bottom corner; its StairSlope walks Neo along the diagonal
## over a solid cliff. The cliff bodies are in group "cliff"; they block
## peas and sight lines too.
func _build_plateau_collision() -> void:
	for p: Dictionary in PLATEAUS:
		var r: Rect2i = p["rect"]
		var last: int = r.end.y - 1
		var body := StaticBody2D.new()
		body.name = String(p["name"]) + "Cliff"
		body.collision_layer = 1
		body.collision_mask = 0
		body.add_to_group(&"cliff")
		add_child(body)
		var open_cols: Dictionary = {}
		for f: Array in p.get("front", []):
			for i: int in int(f[1]):
				open_cols[int(f[0]) + i] = true
		var face_y: float = r.end.y * TILE
		var run_start: int = -1
		for x: int in range(r.position.x, r.end.x + 1):
			var solid: bool = x < r.end.x and not open_cols.has(x)
			if solid and run_start < 0:
				run_start = x
			elif not solid and run_start >= 0:
				# Reaches STEP_INSET px into a front-steps opening on either
				# side, so Neo's body on the steps never overlaps the face.
				var x0: float = run_start * TILE - (STEP_INSET if open_cols.has(run_start - 1) else 0.0)
				var x1: float = x * TILE - (0.0 if x >= r.end.x else -STEP_INSET)
				# Beside a hillside slope the face starts just past the slope's
				# top end: the slope's own cliff covers the corner, and Neo's
				# feet on the steps clear it.
				if run_start == r.position.x and p.get("slope_w", false):
					x0 = (r.position.x - 2) * TILE + 42.0 + 4.5
				if x >= r.end.x and p.get("slope_e", false):
					x1 = (r.end.x - 1) * TILE + 6.0 - 4.5
				_shape(body, Rect2(x0, face_y - CLIFF_GAP, x1 - x0, 2 * TILE - 2 + CLIFF_GAP))
				LedgeEdge.make(self, String(p["name"]) + "Ledge", Rect2(x0, face_y - CLIFF_GAP - 2.0, x1 - x0, 10.0),
					face_y + 2 * TILE + 7.0)
				run_start = -1
		# North rim.
		_shape(body, Rect2(r.position.x * TILE, r.position.y * TILE - 2, r.size.x * TILE, 6))
		# West and east rims (SIDE_GAP px thicker on the plateau side), open
		# at a hillside slope's top from just above the stairs' lane (the
		# slope's top end is at (last - 1) * TILE + 15).
		var top_y: float = r.position.y * TILE
		var open_y: float = (last - 1) * TILE + 15.0 + StairSlope.LANE_TOP - 5.0
		for west: bool in [true, false]:
			var slope: bool = p.get("slope_w" if west else "slope_e", false)
			var x: float = r.position.x * TILE - 2.0 if west else r.end.x * TILE - 4.0 - SIDE_GAP
			_shape(body, Rect2(x, top_y, 6 + SIDE_GAP, (open_y if slope else face_y) - top_y))
		var under: float = (last + 3) * TILE
		for west: bool in [true, false]:
			if not p.get("slope_w" if west else "slope_e", false):
				continue
			var o := Vector2((r.position.x - 2) * TILE if west else (r.end.x - 1) * TILE, (last - 1) * TILE)
			var a: Vector2 = o + (Vector2(42, 15) if west else Vector2(6, 15))
			var b: Vector2 = o + (Vector2(3, 46) if west else Vector2(45, 46))
			var art := Rect2i((10 if west else 7) * TILE, 0, 48, 64)
			var edge_x: float = r.position.x * TILE if west else r.end.x * TILE
			var behind_y: float = face_y - CLIFF_GAP - 0.5
			StairSlope.make(self, String(p["name"]) + ("SlopeW" if west else "SlopeE"),
				a, b, 8.5, under, CLIFF_TEX, art, o, behind_y, edge_x)
			# Below the rim's opening, the plateau's side stays closed to Neo
			# while he's off the stairs, down to the behind line: from behind
			# the steps he can't walk onto the plateau, and from the plateau
			# he steps onto the flight instead of off the edge.
			var rim := StaticBody2D.new()
			rim.name = String(p["name"]) + "StairRim"
			rim.collision_layer = StairSlope.STAIR_SIDE
			rim.collision_mask = 0
			var rx: float = r.position.x * TILE - 2.0 if west else r.end.x * TILE - 4.0 - SIDE_GAP
			_shape(rim, Rect2(rx, open_y - 1.0, 6 + SIDE_GAP, behind_y + StairSlope.BEHIND_DEPTH - open_y + 1.0))
			add_child(rim)


## 1 on a plateau top, 0 on the ground, -1 on stairs, cliff faces and water.
## Peapods keep to their own height.
func terrain_height(pos: Vector2) -> int:
	var cell := Vector2i(floori(pos.x / TILE), floori(pos.y / TILE))
	if BRIDGE.has_point(cell):
		return 0
	for p: Dictionary in PLATEAUS:
		var r: Rect2i = p["rect"]
		var last: int = r.end.y - 1
		for f: Array in p.get("front", []):
			if Rect2i(int(f[0]), last, int(f[1]), 3).has_point(cell):
				return -1
		# The plateau's own corner column at a slope's top is still its top.
		if r.has_point(cell):
			return 1
		if p.get("slope_w", false) and Rect2i(r.position.x - 2, last - 1, 3, 4).has_point(cell):
			return -1
		if p.get("slope_e", false) and Rect2i(r.end.x - 1, last - 1, 3, 4).has_point(cell):
			return -1
		if Rect2i(r.position.x, r.end.y, r.size.x, 2).has_point(cell):
			return -1
	var w: int = _water_index(cell)
	if (w & 1) + ((w >> 1) & 1) + ((w >> 2) & 1) + ((w >> 3) & 1) >= 2:
		return -1
	return 0


# ------------------------------------------------------------------ buildings

func _build_buildings() -> void:
	var manifest: Dictionary = SpriteSheetLoader.load_json("res://assets/tilesets/buildings_16px/manifest.json")
	var specs: Dictionary = manifest.get("buildings", {})
	for b: Array in BUILDINGS:
		var spec: Dictionary = specs[b[2]]
		var size: Vector2 = Vector2(float(spec["size"][0]), float(spec["size"][1]))
		var foot_y: float = float(spec["foot_y"])
		var image_foot := Vector2(size.x / 2.0, foot_y)
		var body := StaticBody2D.new()
		body.name = String(b[0])
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = b[3]
		add_child(body)
		var sprite := Sprite2D.new()
		sprite.name = "Sprite"
		sprite.texture = load("res://assets/tilesets/buildings_16px/" + String(b[1])) as Texture2D
		sprite.centered = false
		sprite.offset = -image_foot
		body.add_child(sprite)
		if CHIMNEYS.has(String(b[2])):
			_chimney_smoke(body, (CHIMNEYS[String(b[2])] as Vector2) - image_foot)
		var wall: Array = spec["wall_rects"][0]
		var wall_rect := Rect2(float(wall[0]), foot_y - 30.0, float(wall[2]), 28.0)
		var door: Array = spec["door_inner_rect"]
		var door_rect := Rect2(float(door[0]), float(door[1]), float(door[2]), float(door[3]))
		var door_off := Vector2(float(spec["door_sprite_offset"][0]), float(spec["door_sprite_offset"][1]))
		if String(b[4]) == "enter":
			# Leave the doorway open; the swinging door and the trigger sit in it.
			for r: Rect2 in [
					Rect2(wall_rect.position.x, wall_rect.position.y, door_rect.position.x - wall_rect.position.x, wall_rect.size.y),
					Rect2(door_rect.end.x, wall_rect.position.y, wall_rect.end.x - door_rect.end.x, wall_rect.size.y),
					Rect2(door_rect.position.x, wall_rect.position.y, door_rect.size.x, 12)]:
				_shape(body, Rect2(r.position - image_foot, r.size))
			var swing := BuildingDoor.new()
			swing.name = "Door"
			swing.position = door_off - image_foot
			body.add_child(swing)
			var trigger := DoorTrigger.new()
			trigger.name = "FrontDoor"
			trigger.target_scene = HOUSE_SCENE
			trigger.target_spawn = &"from_yard"
			trigger.arrive_facing = Vector2.UP
			trigger.position = Vector2(door_rect.get_center().x, foot_y - 7.0) - image_foot
			_shape(trigger, Rect2(-8, -5, 16, 10))
			body.add_child(trigger)
		else:
			_shape(body, Rect2(wall_rect.position - image_foot, wall_rect.size))
			var door_sign := Signpost.new()
			door_sign.name = "Door"
			door_sign.atlas = DOOR_TEX
			door_sign.region = Rect2(0, 0, 28, 36)
			door_sign.base_size = Vector2.ZERO
			door_sign.lines = PackedStringArray(LOCKED_LINES.get(String(b[0]), ["It's locked."]))
			door_sign.position = door_off + Vector2(14, 36) - image_foot
			body.add_child(door_sign)
			# A building has no hit surface (the sword passes it), so the
			# locked door gets its own interact zone on layer 8.
			var zone := Area2D.new()
			zone.name = "InteractZone"
			zone.collision_layer = 128
			zone.collision_mask = 0
			zone.monitoring = false
			_shape(zone, Rect2(-10, -30, 20, 30))
			door_sign.add_child(zone)


func _chimney_smoke(building: Node2D, at: Vector2) -> void:
	var sheet: Texture2D = load(VILLAGE + "anim_chimney_smoke_4f.png") as Texture2D
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(sf, &"puff", sheet, Vector2i(16, 24), 4, 0, 4.0, true)
	var smoke := AnimatedSprite2D.new()
	smoke.name = "ChimneySmoke"
	smoke.sprite_frames = sf
	smoke.centered = false
	smoke.offset = Vector2(-8, -24)
	smoke.position = at
	smoke.modulate = Color(1, 1, 1, 0.85)
	building.add_child(smoke)
	smoke.play(&"puff")
	smoke.frame = _rng.randi_range(0, 3)


# ------------------------------------------------------------------ village

## The cobbled square (a 9-slice of cobble_plaza_3x3 with the dawn-star
## mosaic in the middle, blending into the lane), the islet footbridge and
## the village's props, lanterns and banners.
func _build_village() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = PATHS_TEX
	src.texture_region_size = Vector2i(TILE, TILE)
	ts.add_source(src, 0)
	for y: int in 3:
		for x: int in 9:
			src.create_tile(Vector2i(x, y))
	var pave := TileMapLayer.new()
	pave.name = "Paving"
	pave.z_index = -9
	pave.tile_set = ts
	add_child(pave)
	var lane_rows: Array[int] = [12, 13]
	for y: int in range(PLAZA.position.y, PLAZA.end.y):
		for x: int in range(PLAZA.position.x, PLAZA.end.x):
			var cx: int = 0 if x == PLAZA.position.x else (2 if x == PLAZA.end.x - 1 else 1)
			var cy: int = 0 if y == PLAZA.position.y else (2 if y == PLAZA.end.y - 1 else 1)
			if lane_rows.has(y):
				cx = 1  # the lane runs straight through
			pave.set_cell(Vector2i(x, y), 0, Vector2i(cx, cy))
	for y: int in lane_rows:
		pave.set_cell(Vector2i(PLAZA.position.x - 1, y), 0, Vector2i(5, 1))
		pave.set_cell(Vector2i(PLAZA.end.x, y), 0, Vector2i(5, 1))
	var mid: int = PLAZA.position.x + PLAZA.size.x / 2 - 1
	for dy: int in 2:
		for dx: int in 2:
			pave.set_cell(Vector2i(mid + dx, 12 + dy), 0, Vector2i(7 + dx, dy))
	# Footbridge to the islet (a sprite, so it can sit between tile rows).
	var bridge := Sprite2D.new()
	bridge.name = "IsletBridge"
	bridge.texture = PATHS_TEX
	bridge.region_enabled = true
	bridge.region_rect = Rect2(80, 48, 48, 64)
	bridge.centered = false
	bridge.z_index = -9
	bridge.position = Vector2(BRIDGE.position.x * TILE, BRIDGE.position.y * TILE + 8)
	add_child(bridge)
	var bx: float = BRIDGE.position.x * TILE
	var by: float = BRIDGE.position.y * TILE + 6
	_wall(Rect2(bx + 2, by, 7, 68)).add_to_group(&"cliff")
	_wall(Rect2(bx + 39, by, 7, 68)).add_to_group(&"cliff")
	# Props.
	var manifest: Dictionary = SpriteSheetLoader.load_json(VILLAGE + "manifest.json")
	var rects: Dictionary = manifest["static_props"]["rects"]
	var props_tex: Texture2D = load(VILLAGE + "village_props_static_16px.png") as Texture2D
	for v: Array in VILLAGE_PROPS:
		var r: Array = rects[String(v[0])]
		var prop := AtlasProp.new()
		prop.name = String(v[0]).to_pascal_case()
		prop.atlas = props_tex
		prop.region = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
		var solid: float = float(v[3])
		prop.base_size = Vector2(solid, 6) if solid > 0.0 else Vector2.ZERO
		prop.flat_on_floor = solid <= 0.0
		prop.hit_material = (&"straw" if String(v[0]).begins_with("hay") else &"wood") if solid > 0.0 else &""
		prop.position = Vector2(v[1], v[2])
		add_child(prop, true)
	var veg_tex: Texture2D = load(OW + "veggie_patches_16px.png") as Texture2D
	for v: Array in VEGGIE_BEDS:
		var bed := AtlasProp.new()
		bed.name = "VeggieBed"
		bed.atlas = veg_tex
		bed.region = Rect2(0 if v[0] == "cabbage" else 32, 0, 32, 20)
		bed.base_size = Vector2(26, 6)
		bed.base_offset_y = 1.0
		bed.hit_material = &"foliage"
		bed.position = Vector2(v[1], v[2])
		add_child(bed, true)
	var anims: Dictionary = {
		"village_well": ["anim_village_well_4f.png", Vector2(26, 8), &"stone", 5.0],
		# Neo walks under the line; only its two posts are solid (below).
		"clothesline": ["anim_clothesline_4f.png", Vector2.ZERO, &"", 5.0],
		"lantern": ["anim_lantern_post_hanging_4f.png", Vector2(5, 3), &"metal", 6.0],
		"banner": ["anim_banner_post_4f.png", Vector2(5, 3), &"wood", 6.0],
	}
	var list: Array = VILLAGE_ANIMS.duplicate()
	for l: Vector2 in LANTERNS:
		list.append(["lantern", l.x, l.y])
	for b: Vector2 in BANNERS:
		list.append(["banner", b.x, b.y])
	var glow: GradientTexture2D = _radial_texture()
	for a: Array in list:
		var spec: Array = anims[String(a[0])]
		var sheet: Texture2D = load(VILLAGE + String(spec[0])) as Texture2D
		var cw: int = sheet.get_width() / 4
		var prop := AtlasProp.new()
		prop.name = String(a[0]).to_pascal_case()
		prop.atlas = sheet
		prop.region = Rect2(0, 0, cw, sheet.get_height())
		prop.base_size = spec[1]
		prop.hit_material = spec[2]
		prop.position = Vector2(a[1], a[2])
		add_child(prop, true)
		prop.anim_cols = 4
		prop.anim_fps = float(spec[3])
		prop.anim_sheet = sheet
		if String(a[0]) == "clothesline":
			for px: float in [-20.0, 20.0]:
				var post := StaticBody2D.new()
				post.name = "Post"
				post.collision_layer = 1
				post.collision_mask = 0
				_shape(post, Rect2(px - 2.0, -3.0, 4, 3))
				prop.add_child(post, true)
				HitSurface.make(post, Rect2(px - 2.0, -24.0, 4, 24), &"wood", prop)
		if String(a[0]) == "lantern":
			var light := PointLight2D.new()
			light.name = "Glow"
			light.texture = glow
			light.color = Color("ffd25a")
			light.energy = 0.14
			light.texture_scale = 0.14
			light.position = Vector2(5, -24)
			prop.add_child(light)


func _shape(owner_node: Node, r: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = r.size
	shape.shape = box
	shape.position = r.get_center()
	owner_node.add_child(shape)


# ------------------------------------------------------------------ fences

## Fence tile columns in fences_gates_16x16.png.
enum Fence { HORIZ, VERT, POST, NW, NE, SW, SE, T_S, T_N, GATE_CLOSED, GATE_OPEN }


func _fence_tile(cell: Vector2i, row: int, col: int, solid: bool = true) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = "Fence"
	s.texture = FENCES
	s.region_enabled = true
	s.region_rect = Rect2(col * TILE, row * TILE, TILE, TILE)
	s.centered = false
	s.offset = Vector2(-8, -14)
	s.position = Vector2(cell.x * TILE + 8, cell.y * TILE + 14)
	add_child(s, true)
	if solid:
		var vertical: bool = col == Fence.VERT
		var r: Rect2 = Rect2(cell.x * TILE + 5, cell.y * TILE, 6, TILE) if vertical else Rect2(cell.x * TILE, cell.y * TILE + 9, TILE, 6)
		var body: StaticBody2D = _wall(r)
		body.name = "FenceBody"
		body.add_to_group(&"fence")
		# The blade stops at the fence with a wooden knock.
		HitSurface.make(body, r.grow_individual(0, 8, 0, 0) if not vertical else r, &"wood", s)
	return s


func _build_fences() -> void:
	# Garden: a closed picket box; the double gate fills two tiles of its
	# north side (the gate art carries its own posts).
	var g: Rect2i = GARDEN
	for x: int in range(g.position.x, g.end.x):
		var top_col: int = Fence.NW if x == g.position.x else (Fence.NE if x == g.end.x - 1 else Fence.HORIZ)
		var bot_col: int = Fence.SW if x == g.position.x else (Fence.SE if x == g.end.x - 1 else Fence.HORIZ)
		if x != GARDEN_GATE_COL and x != GARDEN_GATE_COL + 1:
			_fence_tile(Vector2i(x, g.position.y), 1, top_col)
		_fence_tile(Vector2i(x, g.end.y - 1), 1, bot_col)
	for y: int in range(g.position.y + 1, g.end.y - 1):
		_fence_tile(Vector2i(g.position.x, y), 1, Fence.VERT)
		_fence_tile(Vector2i(g.end.x - 1, y), 1, Fence.VERT)
	var gate := FenceGate.new()
	gate.name = "GardenGate"
	gate.position = Vector2((GARDEN_GATE_COL + 1) * TILE, g.position.y * TILE + 14)
	add_child(gate)
	# Long rail runs with capped ends.
	for run: Array in RAIL_RUNS:
		var a: Vector2i = run[0]
		var b: Vector2i = run[1]
		for x: int in range(a.x, b.x + 1):
			var col: int = Fence.NW if x == a.x else (Fence.NE if x == b.x else Fence.HORIZ)
			_fence_tile(Vector2i(x, a.y), 0, col)
	# East gate wings.
	for run: Vector2i in EAST_FENCE_ROWS:
		for y: int in range(run.x, run.y):
			_fence_tile(Vector2i(EAST_GATE_COL, y), 0, Fence.VERT)


func _build_east_gate() -> void:
	_woods_gate = WoodsGate.new()
	_woods_gate.name = "EastGate"
	_woods_gate.position = Vector2(EAST_GATE_COL * TILE + 8, EAST_GATE_ROWS.x * TILE)
	add_child(_woods_gate)
	if GameState.has_flag(&"field_gate_open"):
		_set_gate_open(false)


func _set_gate_open(with_fx: bool) -> void:
	if is_instance_valid(_woods_gate):
		_woods_gate.open(with_fx)


func is_gate_open() -> bool:
	return is_instance_valid(_woods_gate) and _woods_gate.is_open


# ------------------------------------------------------------------ trees & nature

func _tree(kind: String, pos: Vector2) -> AtlasProp:
	# Oak variants (anim_oak_<v>_4f.png) have their foot 5 px above the
	# cell bottom, like the oak.
	var variant: bool = kind.begins_with("oak_")
	var path: String = OW + ("anim_%s_4f.png" % kind if variant else "anim_%s_tree_4f.png" % kind)
	var sheet: Texture2D = load(path) as Texture2D
	var cw: int = int(sheet.get_width() / 4) if variant else (24 if kind == "pine" else 32)
	var ch: int = sheet.get_height() if variant else 40
	var prop := AtlasProp.new()
	prop.name = "Tree"
	prop.atlas = sheet
	prop.region = Rect2(0, 0, cw, ch)
	prop.base_size = Vector2(6, 4) if kind == "pine" or kind == "oak_young" else Vector2(8, 5)
	prop.base_offset_y = 1.0
	prop.hit_material = &"foliage"
	prop.position = pos
	add_child(prop, true)
	prop.anim_cols = 4
	prop.anim_fps = 3.0
	prop.anim_sheet = sheet
	return prop


func _build_trees() -> void:
	for t: Array in TREES:
		_tree(String(t[0]), Vector2(t[1], t[2]))
	# The woodland ring around the field (gaps left at the east gate).
	var kinds: Array[String] = ["oak", "pine", "oak", "pine", "blossom", "pine", "oak"]
	var i: int = 0
	var x: float = 10.0
	while x < W_TILES * TILE:
		_tree(kinds[i % kinds.size()], Vector2(x + _rng.randi_range(-3, 3), 30 + _rng.randi_range(0, 8)))
		_tree(kinds[(i + 3) % kinds.size()], Vector2(x + 13 + _rng.randi_range(-3, 3), H_TILES * TILE - 4 + _rng.randi_range(0, 4)))
		x += 28.0
		i += 1
	var y: float = 64.0
	while y < H_TILES * TILE - 30:
		_tree(kinds[(i + 1) % kinds.size()], Vector2(10 + _rng.randi_range(-3, 3), y))
		if y < EAST_GATE_ROWS.x * TILE - 24 or y > EAST_GATE_ROWS.y * TILE + 40:
			_tree(kinds[(i + 2) % kinds.size()], Vector2(W_TILES * TILE - 10 + _rng.randi_range(-3, 3), y))
		y += 30.0
		i += 1


func _build_nature() -> void:
	var tall: Texture2D = load(OW + "anim_tall_grass_4f.png") as Texture2D
	for b: Vector2 in BUSHES:
		Breakable.make(self, "Bush", PROPS, _rect(_regions["bush"]), _rect(_regions["bush_cut"]), &"foliage", b, Vector2(10, 5), 1, &"bush")
	var rocks: Texture2D = load(OW + "rocks_set_16px.png") as Texture2D
	var rock_rects: Dictionary = {
		"rock_big": Rect2(0, 0, 24, 18), "rock_mossy": Rect2(24, 0, 24, 18),
		"rock_small": Rect2(48, 5, 16, 13), "rock_mossy_small": Rect2(64, 5, 16, 13),
	}
	for r: Array in ROCKS:
		var rock := AtlasProp.new()
		rock.name = "Rock"
		rock.atlas = rocks
		rock.region = rock_rects[r[0]]
		rock.base_size = Vector2(18, 7) if String(r[0]).begins_with("rock_big") or r[0] == "rock_mossy" else Vector2(11, 5)
		rock.base_offset_y = 1.0
		rock.hit_material = &"stone"
		rock.position = Vector2(r[1], r[2])
		add_child(rock, true)
	# Organic clumps: jittered points inside each ellipse, thinning out
	# towards the rim, only on plain grass.
	for clump: Array in GRASS_CLUMPS:
		var c := Vector2(float(clump[0]), float(clump[1]))
		var rx: float = float(clump[2])
		var ry: float = float(clump[3])
		var density: float = float(clump[4])
		var y: float = -ry
		var row: int = 0
		while y <= ry:
			var x: float = -rx + (row % 2) * 6.0
			while x <= rx:
				var p := c + Vector2(x + _rng.randf_range(-4, 4), y + _rng.randf_range(-3, 3))
				var d: float = Vector2((p.x - c.x) / rx, (p.y - c.y) / ry).length()
				if d <= 1.0 and _rng.randf() < density * (1.0 - d * d * 0.7) and _ground_kind(p) == "grass":
					var tuft: Breakable = Breakable.make(self, "TallGrass", PROPS, _rect(_regions["grass"]), _rect(_regions["grass_cut"]), &"grass", p.round(), Vector2.ZERO, 1, &"grass")
					tuft.bend_on_touch = true
					tuft.anim_fps = 4.0
					tuft.anim_sheet = tall
				x += 12.0
			y += 10.0
			row += 1


func _ground_kind(pos: Vector2) -> String:
	var td: TileData = _ground.get_cell_tile_data(_ground.local_to_map(pos))
	return String(td.get_custom_data("ground")) if td != null else ""


func _rect(v: Array) -> Rect2:
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))


# ------------------------------------------------------------------ fixtures

func _build_fixtures() -> void:
	var bench_tex: Texture2D = load(OW + "bench_16px.png") as Texture2D
	var facings: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.RIGHT]
	# Back view (1): Neo sits just above the bench's origin with y-sort on,
	# so the backrest is drawn over his legs.
	# Side view (2): Neo sits a little right of the backrest and the seat's
	# edge and front legs are drawn over him (front_overlay).
	var offsets: Array[Vector2] = [Vector2(0, -1), Vector2(0, -5), Vector2(4, -4)]
	for i: int in BENCHES.size():
		var b: Array = BENCHES[i]
		var view: int = int(b[0])
		var bench := AtlasProp.new()
		bench.name = "Bench%d" % i
		bench.atlas = bench_tex
		bench.region = Rect2(view * 32, 0, 32, 32)
		bench.base_size = Vector2(10, 6) if view == 2 else Vector2(26, 6)
		bench.base_offset_y = 3.0
		bench.hit_material = &"wood"
		bench.position = Vector2(b[1], b[2])
		add_child(bench, true)
		var seat: Seat = Seat.make(bench, "Seat", Vector2.ZERO, Seat.Kind.CHAIR, offsets[view], facings[view],
			Vector2(30, 20), Vector2(0, -6), "", Vector2(20, 5))
		seat.prompt_rise = 34.0
		if view == 1:
			seat.occupant_z = 0
		elif view == 2:
			var front := Sprite2D.new()
			front.name = "SeatFront"
			front.texture = bench_tex
			front.region_enabled = true
			front.region_rect = Rect2(64, 22, 32, 10)
			front.centered = false
			front.position = Vector2(-16, -10)
			front.z_index = 2
			front.visible = false
			bench.add_child(front)
			seat.front_overlay = front
	var lamp_tex: Texture2D = load(OW + "anim_lamppost_4f.png") as Texture2D
	var glow: GradientTexture2D = _radial_texture()
	for i: int in LAMPS.size():
		var lamp := AtlasProp.new()
		lamp.name = "Lamppost%d" % i
		lamp.atlas = lamp_tex
		lamp.region = Rect2(0, 0, 16, 36)
		lamp.base_size = Vector2(5, 3)
		lamp.hit_material = &"metal"
		lamp.position = LAMPS[i]
		add_child(lamp, true)
		lamp.anim_cols = 4
		lamp.anim_fps = 6.0
		lamp.anim_sheet = lamp_tex
		var light := PointLight2D.new()
		light.name = "Glow"
		light.texture = glow
		light.color = Color("ffd25a")
		light.energy = 0.16
		light.texture_scale = 0.16
		light.position = Vector2(4, -29)
		lamp.add_child(light)
	var sign_tex: Texture2D = load(OW + "signpost_16x20.png") as Texture2D
	for s: Array in SIGNS:
		Signpost.make_sign(self, String(s[0]), sign_tex, Rect2(0, 0, 16, 20), Vector2(s[1], s[2]), PackedStringArray(s[3]))


static func _radial_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	return tex


func _build_breakables() -> void:
	var sheets: Dictionary = {
		"crate": [load(OW + "anim_box_break_4f.png"), 24, &"wood", &"crate", Vector2(14, 10)],
		"barrel": [load("res://assets/tilesets/interior_16px/anim_barrel_break_4f.png"), 24, &"wood", &"crate", Vector2(14, 10)],
		"vase": [load(OW + "anim_vase_break_4f.png"), 16, &"ceramic", &"pot", Vector2(9, 5)],
	}
	for b: Array in BREAKABLES:
		var spec: Array = sheets[b[0]]
		var cell: int = int(spec[1])
		var frames: Array[Rect2] = []
		for i: int in 4:
			frames.append(Rect2(i * cell, 0, cell, cell))
		var brk: Breakable = Breakable.make(self, String(b[0]).capitalize(), spec[0] as Texture2D, frames[0], frames[3],
			spec[2], Vector2(b[1], b[2]) + Vector2(0, 3 if cell == 24 else 1), spec[4], 1, spec[3])
		brk.base_offset_y = 3.0 if cell == 24 else 1.0
		var middle: Array[Rect2] = [frames[1], frames[2]]
		brk.break_sequence = middle


func _build_chests() -> void:
	for c: Array in CHESTS:
		var chest := OverworldChest.new()
		chest.name = "Chest_" + String(c[0])
		chest.flag = c[0]
		chest.sols = int(c[3])
		chest.position = Vector2(c[1], c[2])
		add_child(chest, true)


# ------------------------------------------------------------------ peapods & Ari

func _spawn_peapods() -> void:
	for p: Array in PEAPODS:
		var pod: Peapod = PEAPOD_SCENE.instantiate() as Peapod
		var variant: String = String(p[0])
		pod.name = "Peapod_" + variant.capitalize()
		pod.animations_path = "res://data/peapod_r0_%s_animations.json" % variant
		pod.pea_row = int(PEA_ROWS[variant])
		pod.position = Vector2(p[1], p[2])
		add_child(pod, true)
		if bool(p[3]):
			pod.add_to_group(&"gate_peapod")
			_gate_pods_left += 1
			pod.defeated.connect(_on_gate_pod_defeated)


func _on_gate_pod_defeated() -> void:
	_gate_pods_left -= 1
	if _gate_pods_left > 0 or is_gate_open():
		return
	GameState.set_flag(&"field_gate_open")
	_set_gate_open(true)
	Fx.shake(get_tree(), 1.5, 0.2)
	if not GameState.has_flag(&"ari_joined"):
		_ari_arrives()
		return
	var ari: Node2D = get_tree().get_first_node_in_group(&"companion") as Node2D
	if ari != null:
		Dialogue.bark(ari, "The gate's open! Whispering Woods, here we come.")


## Ari zips in through the opened gate, says hi and starts following Neo.
func _ari_arrives() -> void:
	GameState.set_flag(&"ari_joined")
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var ari: AriCompanion = spawn_ari(player)
	ari.global_position = ARI_ARRIVAL
	ari.fly_to(player.global_position + Vector2(18, -26), 150.0)
	await ari.arrived
	if is_instance_valid(ari):
		Dialogue.bark(ari, "Whoa! You beat those Peapods? Nice swordwork, kid!")
		ari.start_following()
