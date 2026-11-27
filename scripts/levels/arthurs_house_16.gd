@tool
extends Level
## Arthur's house at 16 px (docs/arthurs_house_16px_blueprint.md). An
## L-shaped room that matches the twin-wing exterior: the west living wing
## (bed, bookshelf, drafting table, chest, front door) and the recessed east
## forge wing (forge, cauldron, anvil, quench tub, weapon rack) where Arthur
## hammers at his anvil.
##
## Floor and wall tiles are painted from code only while the TileMapLayers
## are empty, so a hand-painted version in the editor wins. Props, wall
## collisions, seats and lights are built at runtime.

const TILE: int = 16
const SRC: int = 0
const PROPS: Texture2D = preload("res://assets/tilesets/interior_16px/interior_props_static_16px.png")
const DIR: String = "res://assets/tilesets/interior_16px/"
const OVERWORLD_DIR: String = "res://assets/tilesets/overworld_16px/"

## West wing: cols 0-9, floor rows 2-11. East (forge) wing: cols 10-19, floor
## rows 2-7. Rows 0-1 are the north wall; the front door is cols 4-5, row 12.
const WEST: Rect2i = Rect2i(0, 0, 10, 12)
const EAST: Rect2i = Rect2i(10, 0, 10, 8)
const DOOR_COL: int = 4
## Wall between the dining room and Arthur's workshop: col 10, from the north
## wall down to DIVIDER_END_ROW (exclusive); rows 6-7 below it are the doorway.
const DIVIDER_COL: int = 10
const DIVIDER_END_ROW: int = 6

# Atlas coords in interior_tileset_16px.png (assets/tilesets/interior_16px/manifest.json).
const WALL_PLAIN: Vector2i = Vector2i(3, 0)
const WALL_VARIANT: Vector2i = Vector2i(5, 0)
const WALL_WINDOW: Vector2i = Vector2i(7, 0)
const HEARTH: Vector2i = Vector2i(9, 0)
const HEARTH_FILL: Vector2i = Vector2i(11, 3)
const B_NW: Vector2i = Vector2i(0, 3)
const B_N: Vector2i = Vector2i(1, 3)
const B_NE: Vector2i = Vector2i(2, 3)
const B_W: Vector2i = Vector2i(3, 3)
const B_E: Vector2i = Vector2i(4, 3)
const B_SW: Vector2i = Vector2i(5, 3)
const B_S: Vector2i = Vector2i(6, 3)
const B_SE: Vector2i = Vector2i(7, 3)
const DOOR_L: Vector2i = Vector2i(8, 3)
const DOOR_R: Vector2i = Vector2i(9, 3)
const VOID: Vector2i = Vector2i(10, 3)
## Width of the border beams in the B_* tiles.
const BEAM_PX: int = 5

## One 2x2 bay per two columns, west to east (cols 0-19).
const WALL_BAYS: Array[Vector2i] = [
	WALL_PLAIN,    # cols 0-1   bed nook
	WALL_WINDOW,   # cols 2-3   window over the nightstand
	WALL_PLAIN,    # cols 4-5   wall clock
	WALL_VARIANT,  # cols 6-7   braced bay with herbs behind the bookshelf
	WALL_PLAIN,    # cols 8-9   wall shelf
	WALL_PLAIN,    # cols 10-11 the divider wall covers col 10
	WALL_PLAIN,    # cols 12-13 wall sconce
	WALL_VARIANT,  # cols 14-15 dried herbs hanging above the weapon rack
	WALL_PLAIN,    # cols 16-17 left of the forge
	WALL_PLAIN,    # cols 18-19 behind the forge
]

const WALL_COLLISION_RECTS: Array[Rect2] = [
	Rect2(-32, -32, 384, 66),   # north wall (feet stop at y 34)
	Rect2(-32, 0, 34, 224),     # west
	Rect2(318, 0, 34, 144),     # east of the forge wing
	Rect2(158, 128, 194, 80),   # the L's missing south-east corner
	Rect2(-32, 192, 104, 32),   # south wall, left of the door
	Rect2(88, 192, 88, 32),     # south wall, right of the door
	Rect2(64, 208, 32, 16),     # backstop behind the door trigger
	Rect2(160, 0, 16, 96),      # divider between dining room and workshop (doorway y 96-128)
]

## [name, atlas key, foot x, foot y, base w, base h, hit material]
const FURNITURE: Array = [
	["Bed", "bed", 22, 64, 22, 28, &"fabric"],
	["Nightstand", "nightstand", 50, 50, 14, 12, &"wood"],
	["Bookshelf", "bookshelf", 112, 46, 24, 14, &"wood"],
	["WeaponRack", "weapon_rack", 234, 46, 30, 12, &"metal"],
	["WorkTable", "work_table", 80, 114, 28, 14, &"wood"],
	["ChairLeft", "chair_side", 56, 110, 12, 9, &"wood"],
	["ChairRight", "chair_side", 104, 110, 12, 9, &"wood"],
	["WorkStool", "stool", 196, 68, 12, 8, &"wood"],
	["Anvil", "anvil_stump", 256, 90, 20, 12, &"metal"],
]
## Furniture drawn mirrored: the side-view chair's backrest is on its left
## (it faces right), so the chair right of the table is flipped to face it.
const FLIPPED: Array[String] = ["ChairRight"]
## Flat floor pieces and wall decorations: [name, key, foot x, foot y].
const FLAT: Array = [
	["HearthRug", "rug", 80, 126],
	["Doormat", "doormat", 80, 192],
]
const WALL_DECOR: Array = [
	["WallShelf", "wall_shelf", 144, 27],
]
## Animated fixtures: [name, file, foot x, foot y, base w, base h, fps, hit material].
const FIXTURES: Array = [
	["Forge", "anim_forge_chimney_full_4f.png", 296, 54, 44, 22, 8.0, &"stone"],
	["Cauldron", "anim_cauldron_stew_4f.png", 262, 58, 16, 10, 6.0, &"metal"],
	["QuenchTub", "anim_quench_tub_4f.png", 284, 88, 16, 10, 5.0, &"wood"],
	["WallClock", "anim_wall_clock_4f.png", 80, 28, 0, 0, 4.0, &""],
	["WallSconce", "anim_wall_candle_sconce_4f.png", 208, 26, 0, 0, 6.0, &""],
]

@export var forge_flicker: bool = true

var _forge_light: PointLight2D
var _light_time: float = 0.0
var _regions: Dictionary = {}

@onready var floor_layer: TileMapLayer = $Floor
@onready var wall_layer: TileMapLayer = $Walls


func _ready() -> void:
	if floor_layer.get_used_cells().is_empty():
		_paint_floor()
	if wall_layer.get_used_cells().is_empty():
		_paint_walls()
	_add_inner_corner_beam()
	_add_divider_beams()
	if Engine.is_editor_hint():
		return
	var manifest: Dictionary = SpriteSheetLoader.load_json(DIR + "manifest.json")
	_regions = manifest.get("static_props", {}).get("rects", {})
	_setup_lights()
	_build_wall_collisions()
	_build_furniture()
	_build_fixtures()
	_build_side_door()
	_build_breakables()
	_setup_seats()
	# Demo: Ari is with Neo from the moment he wakes up.
	GameState.set_flag(&"ari_joined")
	super._ready()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not forge_flicker or _forge_light == null:
		return
	_light_time += delta
	_forge_light.energy = 0.85 + 0.08 * sin(_light_time * 7.0) + 0.04 * sin(_light_time * 17.3)


# --------------------------------------------------------------- tiles

func _is_floor(cell: Vector2i) -> bool:
	return (cell.x >= WEST.position.x and cell.x < WEST.end.x and cell.y >= 2 and cell.y < WEST.end.y) \
		or (cell.x >= EAST.position.x and cell.x < EAST.end.x and cell.y >= 2 and cell.y < EAST.end.y)


func _paint_floor() -> void:
	for y: int in range(0, WEST.end.y + 1):
		for x: int in range(0, EAST.end.x):
			var cell := Vector2i(x, y)
			if _is_floor(cell):
				floor_layer.set_cell(cell, SRC, Vector2i(x % 3, y % 3))
	# Cobblestone hearth under the forge workshop: 5x5 tiled pad (cols 15-19, rows 2-6).
	for y: int in 5:
		var hy: int = 0 if y == 0 else (2 if y == 4 else 1)
		for x: int in 5:
			var hx: int = 0 if x == 0 else (2 if x == 4 else 1)
			var tile: Vector2i = HEARTH + Vector2i(hx, hy)
			if hx == 1 and hy == 1 and ((x + y) % 2 == 1):
				tile = HEARTH_FILL
			floor_layer.set_cell(Vector2i(15 + x, 2 + y), SRC, tile)
	# Floor shows through the open halves of the door jambs.
	for x: int in [DOOR_COL, DOOR_COL + 1]:
		floor_layer.set_cell(Vector2i(x, WEST.end.y), SRC, Vector2i(x % 3, WEST.end.y % 3))


func _paint_walls() -> void:
	for bay: int in WALL_BAYS.size():
		for y: int in 2:
			for x: int in 2:
				wall_layer.set_cell(Vector2i(bay * 2 + x, y), SRC, WALL_BAYS[bay] + Vector2i(x, y))
	var south: int = WEST.end.y        # row 12
	var east_south: int = EAST.end.y   # row 8
	var right: int = EAST.end.x        # col 20
	# Top beam.
	wall_layer.set_cell(Vector2i(-1, -1), SRC, B_NW)
	for x: int in range(0, right):
		wall_layer.set_cell(Vector2i(x, -1), SRC, B_N)
	wall_layer.set_cell(Vector2i(right, -1), SRC, B_NE)
	# Sides.
	for y: int in range(0, south):
		wall_layer.set_cell(Vector2i(-1, y), SRC, B_W)
	for y: int in range(0, east_south):
		wall_layer.set_cell(Vector2i(right, y), SRC, B_E)
	# Forge wing's south beam, the inner L corner and the west wing's east side.
	for x: int in range(EAST.position.x + 1, right):
		wall_layer.set_cell(Vector2i(x, east_south), SRC, B_S)
	wall_layer.set_cell(Vector2i(right, east_south), SRC, B_SE)
	# Inner corner of the L: the forge wing's beam runs on along the top,
	# and _add_inner_corner_beam() draws the west wing's beam down its left.
	wall_layer.set_cell(Vector2i(EAST.position.x, east_south), SRC, B_S)
	for y: int in range(east_south + 1, south):
		wall_layer.set_cell(Vector2i(EAST.position.x, y), SRC, B_E)
	# West wing's south beam with the front door.
	wall_layer.set_cell(Vector2i(-1, south), SRC, B_SW)
	for x: int in range(0, EAST.position.x):
		var tile: Vector2i = B_S
		if x == DOOR_COL:
			tile = DOOR_L
		elif x == DOOR_COL + 1:
			tile = DOOR_R
		wall_layer.set_cell(Vector2i(x, south), SRC, tile)
	wall_layer.set_cell(Vector2i(EAST.position.x, south), SRC, B_SE)
	# Divider wall top (dark); _add_divider_beams() trims both sides and its end.
	for y: int in range(0, DIVIDER_END_ROW):
		wall_layer.set_cell(Vector2i(DIVIDER_COL, y), SRC, VOID)
	# Dark void everywhere else so the 320x180 screen is framed.
	for y: int in range(-6, south + 7):
		for x: int in range(-8, right + 9):
			var cell := Vector2i(x, y)
			if _is_floor(cell) or wall_layer.get_cell_source_id(cell) != -1:
				continue
			wall_layer.set_cell(cell, SRC, VOID)


## The atlas has no inner-corner tile, so the cell where the L turns gets
## the S tile (beam along the top) plus this strip of the E tile's beam
## (5 px wide) down its left side.
func _add_inner_corner_beam() -> void:
	if has_node(^"InnerCornerBeam"):
		return
	var tileset_source: TileSetAtlasSource = wall_layer.tile_set.get_source(SRC) as TileSetAtlasSource
	var beam := Sprite2D.new()
	beam.name = "InnerCornerBeam"
	beam.texture = tileset_source.texture
	beam.centered = false
	beam.region_enabled = true
	beam.region_rect = Rect2(B_E.x * TILE, B_E.y * TILE + BEAM_PX, BEAM_PX, TILE - BEAM_PX)
	beam.position = Vector2(EAST.position.x * TILE, EAST.end.y * TILE + BEAM_PX)
	beam.z_index = wall_layer.z_index
	add_child(beam)


## Trims the divider's dark wall top like the outer walls: the E tile's beam
## down its west side, the W tile's beam down its east side, and the N tile's
## beam across its south end at the doorway.
func _add_divider_beams() -> void:
	if has_node(^"DividerBeams"):
		return
	var tex: Texture2D = (wall_layer.tile_set.get_source(SRC) as TileSetAtlasSource).texture
	var holder := Node2D.new()
	holder.name = "DividerBeams"
	holder.z_index = wall_layer.z_index
	add_child(holder)
	var x0: float = DIVIDER_COL * TILE
	for row: int in range(0, DIVIDER_END_ROW):
		var y: float = row * TILE
		_beam_strip(holder, tex, Rect2(B_E.x * TILE, B_E.y * TILE, BEAM_PX, TILE), Vector2(x0, y))
		_beam_strip(holder, tex, Rect2(B_W.x * TILE + TILE - BEAM_PX, B_W.y * TILE, BEAM_PX, TILE), Vector2(x0 + TILE - BEAM_PX, y))
	_beam_strip(holder, tex, Rect2(B_N.x * TILE, B_N.y * TILE + TILE - BEAM_PX, TILE, BEAM_PX), Vector2(x0, DIVIDER_END_ROW * TILE - BEAM_PX))


func _beam_strip(holder: Node2D, tex: Texture2D, region_rect: Rect2, pos: Vector2) -> void:
	var strip := Sprite2D.new()
	strip.texture = tex
	strip.centered = false
	strip.region_enabled = true
	strip.region_rect = region_rect
	strip.position = pos
	holder.add_child(strip)


# --------------------------------------------------------------- props

func _build_wall_collisions() -> void:
	var body := StaticBody2D.new()
	body.name = "WallCollision"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	for rect: Rect2 in WALL_COLLISION_RECTS:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.get_center()
		body.add_child(shape)
	# Walls are part of the building: the sword passes them without a reaction.


func _region(key: String) -> Rect2:
	var v: Array = _regions.get(key, [0, 0, 16, 16])
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))


func _prop(node_name: String, tex: Texture2D, region: Rect2, foot: Vector2, base: Vector2, material: StringName) -> AtlasProp:
	var prop := AtlasProp.new()
	prop.name = node_name
	prop.atlas = tex
	prop.region = region
	prop.base_size = base
	prop.hit_material = material
	prop.position = foot
	add_child(prop, true)
	return prop


func _build_furniture() -> void:
	for f: Array in FURNITURE:
		var piece: AtlasProp = _prop(f[0], PROPS, _region(f[1]), Vector2(f[2], f[3]), Vector2(f[4], f[5]), f[6])
		piece.flip_h = FLIPPED.has(String(f[0]))
	for f: Array in FLAT:
		var rug: AtlasProp = _prop(f[0], PROPS, _region(f[1]), Vector2(f[2], f[3]), Vector2.ZERO, &"")
		rug.flat_on_floor = true
	for f: Array in WALL_DECOR:
		_prop(f[0], PROPS, _region(f[1]), Vector2(f[2], f[3]), Vector2.ZERO, &"")
	# Lantern on the drafting table, next to the Starlight Sword blueprint.
	var table: Node = get_node_or_null(^"WorkTable")
	if table != null:
		var lantern: Texture2D = load(DIR + "anim_table_lantern_4f.png") as Texture2D
		var lamp := AtlasProp.new()
		lamp.name = "TableLantern"
		lamp.atlas = lantern
		lamp.region = Rect2(0, 0, 16, 16)
		lamp.base_size = Vector2.ZERO
		lamp.anim_sheet = lantern
		lamp.anim_cols = 4
		lamp.anim_fps = 6.0
		lamp.position = Vector2(-8, -14)
		table.add_child(lamp, true)


func _build_fixtures() -> void:
	for f: Array in FIXTURES:
		var sheet: Texture2D = load(DIR + String(f[1])) as Texture2D
		var cell := Vector2(sheet.get_width() / 4.0, sheet.get_height())
		var prop := AtlasProp.new()
		prop.name = f[0]
		prop.atlas = sheet
		prop.region = Rect2(Vector2.ZERO, cell)
		prop.base_size = Vector2(f[4], f[5])
		prop.hit_material = f[7]
		prop.anim_sheet = sheet
		prop.anim_cols = 4
		prop.anim_fps = f[6]
		prop.position = Vector2(f[2], f[3])
		add_child(prop, true)


## The crate and barrel smash in 4 frames (intact, crack, burst, planks).
## Their art sits 3 px above the cell bottom, so the node is 3 px lower.
## The door in the divider's doorway (col 10, rows 6-7): it swings open away
## from Neo as he walks up and closes behind him.
func _build_side_door() -> void:
	if has_node(^"DividerDoor"):
		return
	var door := InteriorSideDoor.new()
	door.name = "DividerDoor"
	door.position = Vector2(DIVIDER_COL * TILE, DIVIDER_END_ROW * TILE)
	add_child(door)


func _build_breakables() -> void:
	var specs: Array = [
		["CrateSW", OVERWORLD_DIR + "anim_box_break_4f.png", Vector2(20, 152)],
		["BarrelSW", DIR + "anim_barrel_break_4f.png", Vector2(20, 174)],
	]
	for s: Array in specs:
		var sheet: Texture2D = load(String(s[1])) as Texture2D
		var frames: Array[Rect2] = []
		for i: int in 4:
			frames.append(Rect2(i * 24, 0, 24, 24))
		var b: Breakable = Breakable.make(self, s[0], sheet, frames[0], frames[3], &"wood",
			(s[2] as Vector2) + Vector2(0, 3), Vector2(14, 10), 1, &"crate")
		b.base_offset_y = 3.0
		var middle: Array[Rect2] = [frames[1], frames[2]]
		b.break_sequence = middle


## [prop, seat name, facing, Ari's perch offset]. Both table chairs face the
## table; the stool in Arthur's workshop faces his forge corner.
const CHAIR_SEATS: Array = [
	["ChairLeft", "ChairLeftSeat", Vector2.RIGHT, Vector2(-16, -14)],
	["ChairRight", "ChairRightSeat", Vector2.LEFT, Vector2(16, -14)],
	["WorkStool", "WorkStoolSeat", Vector2.RIGHT, Vector2(-16, -12)],
]


func _setup_seats() -> void:
	for c: Array in CHAIR_SEATS:
		var prop: Node2D = get_node_or_null(NodePath(String(c[0]))) as Node2D
		if prop == null:
			continue
		var seat: Seat = Seat.make(prop, String(c[1]), Vector2.ZERO, Seat.Kind.CHAIR,
			Vector2(0, -2), c[2], Vector2(20, 18), Vector2(0, -6),
			"house_sit_stool", c[3])
		seat.prompt_rise = 34.0
	var bed: Node2D = get_node_or_null(^"Bed") as Node2D
	if bed != null:
		var b: Seat = Seat.make(bed, "BedSeat", Vector2.ZERO, Seat.Kind.BED,
			Vector2(0, -14), Vector2.DOWN, Vector2(34, 42), Vector2(0, -16),
			"house_sit_bed", Vector2(24, 6))
		b.prompt_rise = 34.0


# --------------------------------------------------------------- light

func _setup_lights() -> void:
	_forge_light = get_node_or_null(^"ForgeLight") as PointLight2D
	for light_name: NodePath in [^"ForgeLight", ^"LanternLight", ^"WindowLight"]:
		var light: PointLight2D = get_node_or_null(light_name) as PointLight2D
		if light != null and light.texture == null:
			light.texture = _radial_texture()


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
