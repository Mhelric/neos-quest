@tool
extends Level
## Dawnhearth Grotto (16 px): starter cliff-face cave entered from the north
## cove of Dawnhearth Field. Built from assets/tilesets/cave_16px/ with warm
## torches, shimmering Dawn crystals, a spring puddle, and a treasure chest.

const TILE: int = 16
const SRC: int = 0
const DIR: String = "res://assets/tilesets/cave_16px/"
const PROPS: Texture2D = preload("res://assets/tilesets/cave_16px/cave_props_static_16px.png")

const ROOM_COLS: int = 16
const ROOM_ROWS: int = 12
const EXIT_COL_START: int = 6

const B_NW := Vector2i(0, 3)
const B_N := Vector2i(1, 3)
const B_NE := Vector2i(2, 3)
const B_W := Vector2i(3, 3)
const B_E := Vector2i(4, 3)
const B_SW := Vector2i(5, 3)
const B_S := Vector2i(6, 3)
const B_SE := Vector2i(7, 3)
const VOID := Vector2i(8, 3)

const WALL_COLLISION_RECTS: Array[Rect2] = [
	Rect2(-32, -32, 320, 66),   # north rock wall (feet stop at y 34)
	Rect2(-32, 0, 34, 224),     # west rock wall
	Rect2(254, 0, 34, 224),     # east rock wall
	Rect2(-32, 176, 142, 48),   # south wall west of exit arch
	Rect2(130, 176, 158, 48),   # south wall east of exit arch
	Rect2(104, 192, 32, 16),    # backstop behind exit trigger
	Rect2(179, 51, 42, 42),     # northeast spring puddle
]

## [name, atlas key, foot x, foot y, base w, base h, hit material]
const STATIC_PROPS: Array = [
	["StalagmiteNW", "stalagmite_tall", 28, 52, 16, 10, &"stone"],
	["StalagmiteNE", "stalagmite_small", 232, 48, 12, 8, &"stone"],
	["StalagmiteSW", "stalagmite_tall", 36, 156, 16, 10, &"stone"],
	["PillarWest", "stone_pillar", 72, 68, 14, 10, &"stone"],
	["PillarEast", "stone_pillar", 164, 68, 14, 10, &"stone"],
	["CaveBoulder1", "cave_boulder", 54, 114, 20, 10, &"stone"],
	["CaveBoulder2", "moss_rock", 206, 138, 14, 8, &"stone"],
	["CrystalGold", "crystal_gold", 148, 54, 12, 8, &"stone"],
	["CrystalPurple", "crystal_purple", 230, 116, 12, 8, &"stone"],
	["CaveCrate", "cave_crate", 26, 92, 14, 10, &"wood"],
	["CaveBarrel", "cave_barrel", 26, 112, 14, 10, &"wood"],
]

const DECALS: Array = [
	[Vector2i(4, 5), Vector2i(3, 4)],
	[Vector2i(9, 8), Vector2i(5, 4)],
	[Vector2i(13, 7), Vector2i(4, 4)],
	[Vector2i(5, 9), Vector2i(5, 4)],
]

var _regions: Dictionary = {}
var _torch_lights: Array[PointLight2D] = []
var _light_time: float = 0.0

@onready var floor_layer: TileMapLayer = $Floor
@onready var wall_layer: TileMapLayer = $Walls


func _ready() -> void:
	if floor_layer.get_used_cells().is_empty():
		_paint_floor()
	if wall_layer.get_used_cells().is_empty():
		_paint_walls()
	if Engine.is_editor_hint():
		return
	var manifest: Dictionary = SpriteSheetLoader.load_json(DIR + "manifest.json")
	_regions = manifest.get("static_props", {}).get("rects", {})
	_build_wall_collisions()
	_build_props()
	_build_chest()
	_setup_lights()
	GameState.set_flag(&"ari_joined")
	super._ready()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _torch_lights.is_empty():
		return
	_light_time += delta
	for i: int in _torch_lights.size():
		var light: PointLight2D = _torch_lights[i]
		if is_instance_valid(light):
			light.energy = 0.72 + 0.08 * sin(_light_time * 6.5 + float(i) * 1.9)


func _paint_floor() -> void:
	for y: int in range(2, ROOM_ROWS - 1):
		for x: int in range(0, ROOM_COLS):
			var cell := Vector2i(x, y)
			floor_layer.set_cell(cell, SRC, Vector2i((x + y * 2) % 3, (y + x) % 3))
	# Daylight floor threshold under the south exit arch
	floor_layer.set_cell(Vector2i(EXIT_COL_START + 1, ROOM_ROWS - 1), SRC, Vector2i(1, 1))
	# Northeast spring puddle (cols 11..13, rows 3..5)
	for ly: int in 3:
		for lx: int in 3:
			floor_layer.set_cell(Vector2i(11 + lx, 3 + ly), SRC, Vector2i(9 + lx, ly))
	# Subtle floor decals on wall_layer (z -9, non-solid)
	for d: Array in DECALS:
		wall_layer.set_cell(d[0] as Vector2i, SRC, d[1] as Vector2i)


func _paint_walls() -> void:
	# North rock wall (cols 0..15, rows 0..1)
	for x: int in range(0, ROOM_COLS):
		var atlas_col: int = 3 if x == 0 else (5 if x == ROOM_COLS - 1 else 4)
		if x in [3, 10]:
			atlas_col = 6
		elif x in [5, 13]:
			atlas_col = 7
		elif x == 8:
			atlas_col = 8
		wall_layer.set_cell(Vector2i(x, 0), SRC, Vector2i(atlas_col, 0))
		wall_layer.set_cell(Vector2i(x, 1), SRC, Vector2i(atlas_col, 1))

	var south: int = ROOM_ROWS - 1
	wall_layer.set_cell(Vector2i(-1, -1), SRC, B_NW)
	for x: int in range(0, ROOM_COLS):
		wall_layer.set_cell(Vector2i(x, -1), SRC, B_N)
	wall_layer.set_cell(Vector2i(ROOM_COLS, -1), SRC, B_NE)

	for y: int in range(0, south):
		wall_layer.set_cell(Vector2i(-1, y), SRC, B_W)
		wall_layer.set_cell(Vector2i(ROOM_COLS, y), SRC, B_E)

	wall_layer.set_cell(Vector2i(-1, south), SRC, B_SW)
	for x: int in range(0, ROOM_COLS):
		if x < EXIT_COL_START or x >= EXIT_COL_START + 3:
			wall_layer.set_cell(Vector2i(x, south), SRC, B_S)
	wall_layer.set_cell(Vector2i(ROOM_COLS, south), SRC, B_SE)

	# 3x2 south daylight exit arch (cols 6..8, rows 10..11)
	for dy: int in 2:
		for dx: int in 3:
			wall_layer.set_cell(Vector2i(EXIT_COL_START + dx, south - 1 + dy), SRC, Vector2i(dx, 4 + dy))

	# Outer dark rock void framing the 320x180 viewport
	for y: int in range(-6, south + 7):
		for x: int in range(-8, ROOM_COLS + 9):
			var cell := Vector2i(x, y)
			if x >= 0 and x < ROOM_COLS and y >= 2 and y < south:
				continue
			if wall_layer.get_cell_source_id(cell) == -1:
				wall_layer.set_cell(cell, SRC, VOID)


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


func _region(key: String) -> Rect2:
	var v: Array = _regions.get(key, [0, 0, 16, 16])
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))


func _build_props() -> void:
	for s: Array in STATIC_PROPS:
		var prop := AtlasProp.new()
		prop.name = String(s[0])
		prop.atlas = PROPS
		prop.region = _region(String(s[1]))
		prop.base_size = Vector2(float(s[4]), float(s[5]))
		prop.hit_material = s[6]
		prop.position = Vector2(float(s[2]), float(s[3]))
		add_child(prop, true)

	# Animated torches flanking the chest & exit
	var torch_sheet: Texture2D = load(DIR + "anim_cave_torch_4f.png") as Texture2D
	for idx: int in 2:
		var pos: Vector2 = [Vector2(88, 42), Vector2(152, 42)][idx]
		var torch := AtlasProp.new()
		torch.name = "CaveTorch%d" % idx
		torch.atlas = torch_sheet
		torch.region = Rect2(0, 0, 16, 24)
		torch.base_size = Vector2(6, 4)
		torch.hit_material = &"wood"
		torch.anim_sheet = torch_sheet
		torch.anim_cols = 4
		torch.anim_fps = 7.0
		torch.position = pos
		add_child(torch, true)

	# Shimmering Dawn crystal clusters
	var crystal_sheet: Texture2D = load(DIR + "anim_crystal_glint_4f.png") as Texture2D
	for idx: int in 2:
		var pos: Vector2 = [Vector2(166, 108), Vector2(236, 98)][idx]
		var crystal := AtlasProp.new()
		crystal.name = "DawnCrystal%d" % idx
		crystal.atlas = crystal_sheet
		crystal.region = Rect2(0, 0, 16, 24)
		crystal.base_size = Vector2(12, 8)
		crystal.hit_material = &"stone"
		crystal.anim_sheet = crystal_sheet
		crystal.anim_cols = 4
		crystal.anim_fps = 5.0
		crystal.position = pos
		add_child(crystal, true)


func _build_chest() -> void:
	var chest := OverworldChest.new()
	chest.name = "GrottoChest"
	chest.flag = &"dawnhearth_cave_chest"
	chest.sols = 25
	chest.position = Vector2(120, 54)
	add_child(chest, true)


func _setup_lights() -> void:
	var tex: Texture2D = _radial_texture()
	for pos: Vector2 in [Vector2(88, 32), Vector2(152, 32)]:
		var light := PointLight2D.new()
		light.position = pos
		light.color = Color(1.0, 0.78, 0.35, 1.0)
		light.energy = 0.75
		light.texture_scale = 0.65
		light.texture = tex
		add_child(light)
		_torch_lights.append(light)
	for pos: Vector2 in [Vector2(166, 96), Vector2(236, 88)]:
		var glow := PointLight2D.new()
		glow.position = pos
		glow.color = Color(0.55, 0.85, 1.0, 1.0)
		glow.energy = 0.55
		glow.texture_scale = 0.5
		glow.texture = tex
		add_child(glow)
	var exit_light := PointLight2D.new()
	exit_light.position = Vector2(120, 180)
	exit_light.color = Color(1.0, 0.94, 0.72, 1.0)
	exit_light.energy = 0.7
	exit_light.texture_scale = 0.75
	exit_light.texture = tex
	add_child(exit_light)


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
