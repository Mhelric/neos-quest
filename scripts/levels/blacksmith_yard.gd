@tool
extends Level
## Blacksmith Front Yard (Phase 1, step 5): the meadow outside Arthur's
## cottage. Neo steps out of the front door into a dirt clearing; a road runs
## east to the forest gate where Ari arrives once the Peapods are beaten.
## A fenced garden (south-west) is full of tall grass to cut for Sols and
## hearts; a lotus pond and a small cliff plateau break up the meadow.
##
## Tiles are painted from code only while the TileMapLayers are empty, so a
## hand-painted version saved in the editor wins. Props, fences, trees and
## collisions are built at runtime from the constants below.

const TILE: int = 32
const W_TILES: int = 40
const H_TILES: int = 24
const SRC: int = 0
const PROPS: Texture2D = preload("res://assets/tilesets/arthurs_yard_props.png")
const COTTAGE_TEX: Texture2D = preload("res://assets/tilesets/arthurs_cottage_large.png")

# --- Tile atlas coords (arthurs_yard_tileset_32x32.png, manifest section 3) ---
const DIRT_ISLAND: Vector2i = Vector2i(3, 0)    # top-left of the 3x3 dirt island
const CLIFF: Vector2i = Vector2i(6, 0)          # top-left of the 3x3 plateau
const POND: Vector2i = Vector2i(9, 0)           # top-left of the 3x3 lotus pond
const ISLAND_N: Vector2i = Vector2i(4, 0)      # dirt with a grass fringe on top
const ISLAND_C: Vector2i = Vector2i(4, 1)      # plain dirt
const ISLAND_S: Vector2i = Vector2i(4, 2)      # dirt with a grass fringe below

# --- Layout (tile rects: position = top-left tile, size = tiles) ---
const CLEARING: Rect2i = Rect2i(5, 6, 5, 3)     # dirt yard in front of the door
## The road is 2 tiles wide (rows ROAD_ROW and ROAD_ROW + 1), built from the
## dirt island's top and bottom edges until a proper path terrain set exists.
const ROAD_ROW: int = 7
const POND_RECT: Rect2i = Rect2i(22, 13, 3, 3)  # the pond art is a fixed 3x3
const CLIFF_RECT: Rect2i = Rect2i(32, 15, 3, 3)
const GATE_ROWS: Vector2i = Vector2i(6, 9)       # east forest gate opening (rows)

# --- Cottage (arthurs_cottage_large.png 254x211, drawn at 1:1) ---
## Foot = bottom of the stone walls, just above the cobblestone doorstep.
const COTTAGE_SCALE: float = 1.0
const COTTAGE_FOOT: Vector2 = Vector2(280, 216)
const COTTAGE_FOOT_Y_IN_SPRITE: float = 194.0
const COTTAGE_DOOR_X_IN_SPRITE: float = 79.0
## Collision, in sprite pixels (measured from the art): the walls stop 3 px
## above the foot line so Neo can stand on the doorstep; the roof box keeps
## him from slipping round the sides to hide behind the house.
const COTTAGE_WALLS_IN_SPRITE: Rect2 = Rect2(20, 146, 224, 45)
const COTTAGE_ROOF_IN_SPRITE: Rect2 = Rect2(4, 6, 246, 142)

# --- Prop atlas rects (arthurs_yard_props.png, manifest section 4) ---
const OAK: Rect2 = Rect2(172, 24, 100, 118)
const PINE: Rect2 = Rect2(288, 80, 38, 58)
const STUMP: Rect2 = Rect2(344, 106, 38, 32)
const TALL_GRASS: Rect2 = Rect2(8, 165, 38, 41)
const TALL_GRASS_CUT: Rect2 = Rect2(54, 189, 28, 17)
const BUSH: Rect2 = Rect2(96, 167, 40, 39)
const BUSH_CUT: Rect2 = Rect2(144, 170, 36, 36)
const CRATE: Rect2 = Rect2(192, 168, 30, 38)
const CRATE_BROKEN: Rect2 = Rect2(230, 177, 37, 29)
const POT: Rect2 = Rect2(280, 173, 27, 33)
const POT_BROKEN: Rect2 = Rect2(316, 180, 38, 26)
const FENCE_RAIL: Rect2 = Rect2(8, 277, 56, 27)
const FENCE_PICKET: Rect2 = Rect2(72, 277, 54, 27)
const FENCE_POST: Rect2 = Rect2(134, 277, 15, 27)
const FENCE_V: Rect2 = Rect2(156, 258, 15, 46)
const SIGNPOST: Rect2 = Rect2(184, 255, 33, 49)
const BOULDER_TALL: Rect2 = Rect2(278, 266, 38, 38)
const BOULDER_FLAT: Rect2 = Rect2(324, 272, 38, 32)
const BOULDER_SMALL: Rect2 = Rect2(370, 285, 23, 19)
const WILDFLOWERS: Rect2 = Rect2(402, 275, 28, 29)

## Fenced vegetable garden: a picket fence of GARDEN_SEGMENTS pieces per side
## starting at GARDEN_ORIGIN (top-left corner post); GARDEN_GAP_SEGMENT is left
## out of the top side as the way in.
const GARDEN_ORIGIN: Vector2 = Vector2(64, 400)
const GARDEN_SEGMENTS: int = 7
const GARDEN_BOTTOM: float = 672.0
const GARDEN_GAP_SEGMENT: int = 3
## Fence art: post centre inside each piece, and the step that makes pieces
## join (rails overlap, picket spacing stays even).
const RAIL_POST_X: float = 6.0
const RAIL_STEP: float = 56.0
const PICKET_POST_X: float = 6.5
const PICKET_STEP: float = 53.0
const FENCE_V_STEP: float = 44.0

## When the yard is run on its own (F6), start with the sword and shield.
@export var start_equipped_when_run_directly: bool = true

@onready var ground: TileMapLayer = $Ground
@onready var features: TileMapLayer = $Features


func _ready() -> void:
	if ground.get_used_cells().is_empty():
		_paint_ground()
	if features.get_used_cells().is_empty():
		_paint_features()
	if Engine.is_editor_hint():
		return
	if SceneTransition.last_spawn_id == &"" and start_equipped_when_run_directly:
		GameState.has_sword = true
		GameState.has_shield = true
	_build_cottage()
	_build_bounds()
	_build_fences()
	_build_trees()
	_build_props()
	_build_breakables()
	_build_water_and_cliff()
	super._ready()


# ------------------------------------------------------------------ tiles

func _paint_ground() -> void:
	for y: int in H_TILES:
		for x: int in W_TILES:
			ground.set_cell(Vector2i(x, y), SRC, Vector2i(x % 3, y % 3))


func _paint_features() -> void:
	_nine_slice(CLEARING, DIRT_ISLAND)
	# The road leaves the clearing's east column: plain dirt where they meet,
	# then the island's top/bottom fringe tiles out to the gate.
	var join: int = CLEARING.end.x - 1
	features.set_cell(Vector2i(join, ROAD_ROW), SRC, ISLAND_C)
	features.set_cell(Vector2i(join, ROAD_ROW + 1), SRC, ISLAND_S if ROAD_ROW + 1 == CLEARING.end.y - 1 else ISLAND_C)
	for x: int in range(CLEARING.end.x, W_TILES):
		features.set_cell(Vector2i(x, ROAD_ROW), SRC, ISLAND_N)
		features.set_cell(Vector2i(x, ROAD_ROW + 1), SRC, ISLAND_S)
	_nine_slice(POND_RECT, POND)
	_nine_slice(CLIFF_RECT, CLIFF)


## Paints `rect` from a 3x3 corner/edge/centre block, repeating the middle.
func _nine_slice(rect: Rect2i, top_left: Vector2i) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var cx: int = 0 if x == rect.position.x else (2 if x == rect.end.x - 1 else 1)
			var cy: int = 0 if y == rect.position.y else (2 if y == rect.end.y - 1 else 1)
			features.set_cell(Vector2i(x, y), SRC, top_left + Vector2i(cx, cy))


# ------------------------------------------------------------------ cottage

func _build_cottage() -> void:
	var body := StaticBody2D.new()
	body.name = "Cottage"
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = COTTAGE_FOOT
	add_child(body)
	var sprite := Sprite2D.new()
	sprite.texture = COTTAGE_TEX
	sprite.centered = false
	sprite.offset = Vector2(-COTTAGE_TEX.get_width() / 2.0, -COTTAGE_FOOT_Y_IN_SPRITE)
	sprite.scale = Vector2.ONE * COTTAGE_SCALE
	body.add_child(sprite)
	# Walls: the whole front of the house (the door is a DoorTrigger just
	# in front of it, see the scene), deep enough that Neo can't walk behind.
	_add_box(body, _cottage_rect(COTTAGE_WALLS_IN_SPRITE))
	_add_box(body, _cottage_rect(COTTAGE_ROOF_IN_SPRITE))
	# Buildings have no hit surface: the sword passes the cottage silently.


## A rect in cottage sprite pixels -> local to the cottage foot.
func _cottage_rect(r: Rect2) -> Rect2:
	var origin := Vector2(COTTAGE_TEX.get_width() / 2.0, COTTAGE_FOOT_Y_IN_SPRITE)
	return Rect2((r.position - origin) * COTTAGE_SCALE, r.size * COTTAGE_SCALE)


func door_position() -> Vector2:
	return COTTAGE_FOOT + Vector2(COTTAGE_DOOR_X_IN_SPRITE - COTTAGE_TEX.get_width() / 2.0, -4) * COTTAGE_SCALE


# ------------------------------------------------------------------ bounds

func _build_bounds() -> void:
	var w: float = W_TILES * TILE
	var h: float = H_TILES * TILE
	var walls := StaticBody2D.new()
	walls.name = "Bounds"
	walls.collision_layer = 1
	walls.collision_mask = 0
	add_child(walls)
	var gate_top: float = GATE_ROWS.x * TILE
	var gate_bottom: float = (GATE_ROWS.y + 1) * TILE
	for r: Rect2 in [
		Rect2(-32, -32, w + 64, 88),                 # forest edge (north)
		Rect2(-32, h - 12, w + 64, 44),              # south fence
		Rect2(-32, -32, 46, h + 64),                 # west fence
		Rect2(w - 20, -32, 52, gate_top + 32),       # east trees above the gate
		Rect2(w - 20, gate_bottom, 52, h - gate_bottom + 32),
		Rect2(w + 8, gate_top, 24, gate_bottom - gate_top),  # gate (closed for now)
	]:
		_add_box(walls, r)


# ------------------------------------------------------------------ fences

func _build_fences() -> void:
	var w: float = W_TILES * TILE
	var h: float = H_TILES * TILE
	# South rail fence: a post every RAIL_STEP, rails joining them, and an
	# end post so the run doesn't stop on a bare rail.
	var x0: float = 8.0
	var n: int = int((w - 48.0 - x0) / RAIL_STEP)
	for i: int in n:
		_fence_piece(FENCE_RAIL, x0 + i * RAIL_STEP, h, RAIL_POST_X, Vector2.ZERO, "FenceS")
	_post(Vector2(x0 + n * RAIL_STEP, h), Vector2.ZERO, "FenceS")
	# West side: a column of posts that ends in the south fence's corner post.
	_post_column(x0, 120.0, h, Vector2.ZERO, "FenceW")
	# Gate posts either side of the road at the forest edge.
	_prop(FENCE_POST, Vector2(w - 26, GATE_ROWS.x * TILE + 8), Vector2(10, 6), &"wood", "GatePostN")
	_prop(FENCE_POST, Vector2(w - 26, (GATE_ROWS.y + 1) * TILE + 4), Vector2(10, 6), &"wood", "GatePostS")
	# Garden picket fence: top (with the gap), bottom, and post columns down
	# both sides from the corner posts.
	var gx: float = GARDEN_ORIGIN.x
	var top: float = GARDEN_ORIGIN.y
	var right: float = gx + GARDEN_SEGMENTS * PICKET_STEP
	var base := Vector2(PICKET_STEP, 6)
	for i: int in GARDEN_SEGMENTS:
		var px: float = gx + i * PICKET_STEP
		if i == GARDEN_GAP_SEGMENT:
			_post(Vector2(px, top), Vector2(10, 6), "GardenFence")  # the gap's left post
		else:
			_fence_piece(FENCE_PICKET, px, top, PICKET_POST_X, base, "GardenFence")
		_fence_piece(FENCE_PICKET, px, GARDEN_BOTTOM, PICKET_POST_X, base, "GardenFence")
	_post(Vector2(right, top), Vector2(10, 6), "GardenFence")
	_post(Vector2(right, GARDEN_BOTTOM), Vector2(10, 6), "GardenFence")
	_post_column(gx, top, GARDEN_BOTTOM, Vector2(8, FENCE_V_STEP), "GardenFence")
	_post_column(right, top, GARDEN_BOTTOM, Vector2(8, FENCE_V_STEP), "GardenFence")


## World-space rect of the garden (inside the fence).
func garden_rect() -> Rect2:
	return Rect2(GARDEN_ORIGIN, Vector2(GARDEN_SEGMENTS * PICKET_STEP, GARDEN_BOTTOM - GARDEN_ORIGIN.y))


## A fence piece whose post sits at `post_x` (its rails run to the right).
func _fence_piece(rect: Rect2, post_x: float, foot_y: float, post_in_art: float, base: Vector2, node_name: String) -> void:
	_prop(rect, Vector2(post_x - post_in_art + rect.size.x / 2.0, foot_y), base, &"wood", node_name)


func _post(foot: Vector2, base: Vector2, node_name: String) -> void:
	_prop(FENCE_POST, foot + Vector2(0.5, 0), base, &"wood", node_name)


## Vertical run of stacked posts from just below `top` down to `bottom`,
## built upwards from the bottom so it always meets the bottom corner post.
func _post_column(x: float, top: float, bottom: float, base: Vector2, node_name: String) -> void:
	var y: float = bottom - FENCE_V_STEP * 0.5
	while y - FENCE_V.size.y > top - 8.0:
		_prop(FENCE_V, Vector2(x + 0.5, y), base, &"wood", node_name)
		y -= FENCE_V_STEP


# ------------------------------------------------------------------ trees

func _build_trees() -> void:
	var w: float = W_TILES * TILE
	# North forest edge (skipping the cottage roof).
	var north: Array = [
		[OAK, 50.0, 96.0], [PINE, 118.0, 70.0], [OAK, 472.0, 92.0],
		[PINE, 520.0, 66.0], [OAK, 600.0, 90.0], [PINE, 680.0, 70.0], [OAK, 760.0, 96.0],
		[PINE, 840.0, 64.0], [OAK, 920.0, 90.0], [PINE, 1000.0, 72.0], [OAK, 1080.0, 94.0],
		[PINE, 1160.0, 66.0], [OAK, 1236.0, 92.0],
	]
	for t: Array in north:
		_tree(t[0] as Rect2, Vector2(t[1], t[2]))
	# East forest edge, leaving the gate open.
	var east: Array = [[PINE, 286.0, 22.0], [OAK, 350.0, 30.0], [PINE, 430.0, 18.0], [PINE, 492.0, 36.0],
			[OAK, 566.0, 24.0], [PINE, 640.0, 34.0], [OAK, 716.0, 26.0], [PINE, 762.0, 12.0]]
	for t: Array in east:
		_tree(t[0] as Rect2, Vector2(w - float(t[2]), t[1]))
	# A shade oak in the meadow and a few pines dotted around.
	_tree(OAK, Vector2(620, 380))
	_tree(PINE, Vector2(520, 560))
	_tree(PINE, Vector2(900, 660))
	_tree(PINE, Vector2(40, 260))
	_tree(PINE, Vector2(40, 360))
	_tree(OAK, Vector2(1140, 640))


func _tree(rect: Rect2, pos: Vector2) -> AtlasProp:
	var is_oak: bool = rect == OAK
	var p: AtlasProp = _prop(rect, pos, Vector2(28, 12) if is_oak else Vector2(16, 8), &"wood" if is_oak else &"foliage", "Oak" if is_oak else "Pine")
	p.sway_amount = 1.8 if is_oak else 1.4
	p.sway = true
	return p


# ------------------------------------------------------------------ props

func _build_props() -> void:
	Signpost.make_sign(self, "GateSign", PROPS, SIGNPOST, Vector2(1190, 214), PackedStringArray([
		"East: the Whispering Woods.",
		"Peapods have been spotted near the gate. Travellers, keep your shield up!",
	]))
	Signpost.make_sign(self, "GardenSign", PROPS, SIGNPOST, Vector2(304, 392), PackedStringArray([
		"Arthur's garden. Please cut the weeds, not the fence.",
	]))
	_prop(STUMP, Vector2(150, 300), Vector2(26, 10), &"wood", "Stump")
	_prop(BOULDER_TALL, Vector2(700, 600), Vector2(30, 14), &"stone", "Boulder")
	_prop(BOULDER_FLAT, Vector2(1000, 300), Vector2(30, 12), &"stone", "Boulder")
	_prop(BOULDER_SMALL, Vector2(560, 300), Vector2(18, 8), &"stone", "Boulder")
	_prop(BOULDER_SMALL, Vector2(1060, 500), Vector2.ZERO, &"", "BoulderOnCliff")
	for pos: Vector2 in [Vector2(430, 312), Vector2(660, 316), Vector2(860, 320), Vector2(560, 470),
			Vector2(1100, 420), Vector2(330, 720), Vector2(980, 720), Vector2(120, 252)]:
		var f: AtlasProp = _prop(WILDFLOWERS, pos, Vector2.ZERO, &"", "Wildflowers")
		f.sway_amount = 1.0
		f.sway = true
		f.bend_on_touch = true


func _build_breakables() -> void:
	# Pots and crates against the cottage walls.
	for pos: Vector2 in [Vector2(420, 228), Vector2(444, 232)]:
		Breakable.make(self, "Pot", PROPS, POT, POT_BROKEN, &"ceramic", pos, Vector2(20, 10), 1, &"pot")
	for pos: Vector2 in [Vector2(122, 222), Vector2(150, 226)]:
		Breakable.make(self, "Crate", PROPS, CRATE, CRATE_BROKEN, &"wood", pos, Vector2(26, 12), 2, &"crate")
	# The garden: rows of tall grass (weeds) with berry bushes at the back.
	var g: Rect2 = garden_rect()
	for row: int in 5:
		for col: int in 10:
			var pos := Vector2(g.position.x + 40 + col * 32 + (row % 2) * 14, g.position.y + 70 + row * 38)
			if pos.x > g.end.x - 30:
				continue
			_grass(pos)
	for pos: Vector2 in [Vector2(110, 446), Vector2(400, 446)]:
		var b: Breakable = Breakable.make(self, "Bush", PROPS, BUSH, BUSH_CUT, &"foliage", pos, Vector2(30, 12), 1, &"bush")
		b.sway_amount = 1.0
		b.sway = true
	# Wild patches around the meadow.
	for c: Vector2 in [Vector2(800, 580), Vector2(1180, 520), Vector2(640, 700), Vector2(460, 170)]:
		for i: int in 5:
			_grass(c + Vector2((i % 3) * 22 - 22 + (i / 3) * 11, (i / 3) * 18))
	for pos: Vector2 in [Vector2(1100, 720), Vector2(1150, 724)]:
		var b2: Breakable = Breakable.make(self, "Bush", PROPS, BUSH, BUSH_CUT, &"foliage", pos, Vector2(30, 12), 1, &"bush")
		b2.sway_amount = 1.0
		b2.sway = true


func _grass(pos: Vector2) -> Breakable:
	var b: Breakable = Breakable.make(self, "TallGrass", PROPS, TALL_GRASS, TALL_GRASS_CUT, &"grass", pos, Vector2.ZERO, 1, &"grass")
	b.sway_amount = 0.8
	b.sway = true
	b.bend_on_touch = true
	return b


func _build_water_and_cliff() -> void:
	var solid := StaticBody2D.new()
	solid.name = "WaterAndCliff"
	solid.collision_layer = 1
	solid.collision_mask = 0
	add_child(solid)
	# Pond: the water inside the sandy rim (no swimming until Phase 2).
	var p: Rect2 = Rect2(Vector2(POND_RECT.position * TILE), Vector2(POND_RECT.size * TILE))
	_add_box(solid, p.grow(-10))
	# Plateau: the raised block and its cliff face.
	var c: Rect2 = Rect2(Vector2(CLIFF_RECT.position * TILE), Vector2(CLIFF_RECT.size * TILE))
	_add_box(solid, c.grow_individual(-6, -4, -6, -10))
	HitSurface.make(solid, Rect2(c.position.x + 6, c.end.y - 44, c.size.x - 12, 34), &"stone")


# ------------------------------------------------------------------ helpers

func _prop(rect: Rect2, pos: Vector2, base: Vector2, mat: StringName, node_name: String) -> AtlasProp:
	var p := AtlasProp.new()
	p.name = node_name
	p.atlas = PROPS
	p.region = rect
	p.base_size = base
	p.hit_material = mat
	p.position = pos
	add_child(p, true)
	return p


func _add_box(body: Node, rect: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.get_center()
	body.add_child(shape)
