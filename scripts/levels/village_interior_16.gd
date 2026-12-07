@tool
extends Level
## Reusable 16 px village interior builder for Dawnhearth's 4 village buildings
## ("herbalist", "store", "inn", "woodcutter"). Uses interior_tileset_16px.png,
## interior_props_static_16px.png, and village_interior_props_16px.png.

const TILE: int = 16
const SRC: int = 0
const DIR: String = "res://assets/tilesets/interior_16px/"
const FIELD_SCENE: String = "res://scenes/levels/dawnhearth_field.tscn"
const PROPS_SHARED: Texture2D = preload("res://assets/tilesets/interior_16px/interior_props_static_16px.png")
const PROPS_VILLAGE: Texture2D = preload("res://assets/tilesets/interior_16px/village_interior_props_16px.png")

const WALL_PLAIN := Vector2i(3, 0)
const WALL_VARIANT := Vector2i(5, 0)
const WALL_WINDOW := Vector2i(7, 0)
const HEARTH := Vector2i(9, 0)
const HEARTH_FILL := Vector2i(11, 3)
const B_NW := Vector2i(0, 3)
const B_N := Vector2i(1, 3)
const B_NE := Vector2i(2, 3)
const B_W := Vector2i(3, 3)
const B_E := Vector2i(4, 3)
const B_SW := Vector2i(5, 3)
const B_S := Vector2i(6, 3)
const B_SE := Vector2i(7, 3)
const DOOR_L := Vector2i(8, 3)
const DOOR_R := Vector2i(9, 3)
const VOID := Vector2i(10, 3)

const LAYOUTS: Dictionary = {
	"herbalist": {
		"cols": 14,
		"rows": 10,
		"door_col": 6,
		"return_spawn": &"from_herbalist",
		"bays": [WALL_PLAIN, WALL_WINDOW, WALL_VARIANT, WALL_PLAIN, WALL_VARIANT, WALL_WINDOW, WALL_PLAIN],
		"hearth": Rect2i(0, 0, 0, 0),
		"lights": [[112, 86, 0.45, 0.55], [48, 22, 0.3, 0.45], [176, 22, 0.3, 0.45]],
		"props": [
			["HerbCounter", "village", "herb_counter", 112, 74, 44, 14, &"wood"],
			["PotionShelf", "village", "potion_shelf", 34, 42, 28, 12, &"wood"],
			["HerbRack", "village", "herb_rack", 74, 40, 20, 10, &"wood"],
			["MortarTable", "village", "mortar_table", 178, 60, 22, 12, &"wood"],
			["FlowerPot1", "village", "flower_pot", 20, 144, 12, 8, &"ceramic"],
			["FlowerPot2", "village", "flower_pot", 204, 144, 12, 8, &"ceramic"],
			["Bookshelf", "shared", "bookshelf", 202, 42, 24, 12, &"wood"],
			["Stool", "shared", "stool", 148, 92, 12, 8, &"wood"],
		],
		"flat": [
			["HerbRug", "shared", "rug", 112, 122],
			["Doormat", "shared", "doormat", 112, 158],
		],
		"fixtures": [
			["HearthFireplace", "anim_chimney_fireplace_4f.png", 128, 40, 28, 14, 7.0, &"stone"],
			["TableLantern", "anim_table_lantern_4f.png", 178, 48, 0, 0, 6.0, &""],
		],
		"notes": [
			["HerbNote", "village", "flower_pot", 162, 140, &"ceramic", ["Fresh Moon-Mint and Dawn-Blossom bundles sit drying.", "A label reads: \"Back before dusk — Herbalist Mira.\""]],
		],
	},
	"store": {
		"cols": 16,
		"rows": 10,
		"door_col": 7,
		"return_spawn": &"from_store",
		"bays": [WALL_PLAIN, WALL_WINDOW, WALL_PLAIN, WALL_VARIANT, WALL_PLAIN, WALL_WINDOW, WALL_PLAIN, WALL_PLAIN],
		"hearth": Rect2i(0, 0, 0, 0),
		"lights": [[96, 86, 0.5, 0.6], [204, 96, 0.45, 0.55], [48, 22, 0.3, 0.45]],
		"props": [
			["ShopCounter", "village", "shop_counter", 78, 76, 44, 14, &"wood"],
			["SupplyShelf1", "village", "supply_shelf", 34, 42, 28, 12, &"wood"],
			["SupplyShelf2", "village", "supply_shelf", 74, 42, 28, 12, &"wood"],
			["SupplyShelf3", "village", "supply_shelf", 180, 42, 28, 12, &"wood"],
			["CrateStack", "village", "crate_stack", 226, 52, 22, 14, &"wood"],
			["RopeBarrel1", "village", "rope_barrel", 22, 134, 14, 10, &"wood"],
			["RopeBarrel2", "village", "rope_barrel", 232, 136, 14, 10, &"wood"],
			["WorkTable", "shared", "work_table", 196, 104, 28, 14, &"wood"],
		],
		"flat": [
			["StoreRug", "shared", "rug", 128, 124],
			["Doormat", "shared", "doormat", 128, 158],
		],
		"fixtures": [
			["WallSconce", "anim_wall_candle_sconce_4f.png", 128, 26, 0, 0, 6.0, &""],
			["TableLantern", "anim_table_lantern_4f.png", 200, 92, 0, 0, 6.0, &""],
		],
		"notes": [
			["StoreCat", "village", "counter_cat", 92, 66, &"fabric", ["The shopkeeper's cat blinks slowly from the counter.", "It guards the rope and lamp oil with unmatched smugness."]],
		],
	},
	"inn": {
		"cols": 16,
		"rows": 10,
		"door_col": 7,
		"return_spawn": &"from_inn",
		"bays": [WALL_PLAIN, WALL_WINDOW, WALL_PLAIN, WALL_PLAIN, WALL_VARIANT, WALL_WINDOW, WALL_PLAIN, WALL_PLAIN],
		"hearth": Rect2i(11, 2, 4, 3),
		"lights": [[212, 46, 0.75, 0.8], [76, 104, 0.45, 0.55], [48, 22, 0.3, 0.45]],
		"props": [
			["InnBar", "village", "inn_bar", 60, 74, 52, 14, &"wood"],
			["KegRack", "village", "keg_rack", 42, 42, 28, 12, &"wood"],
			["SoupTable1", "village", "soup_table", 78, 122, 28, 14, &"wood"],
			["SoupTable2", "village", "soup_table", 198, 122, 28, 14, &"wood"],
			["InnBench1", "village", "inn_bench", 78, 142, 24, 10, &"wood"],
			["InnBench2", "village", "inn_bench", 198, 142, 24, 10, &"wood"],
		],
		"flat": [
			["InnRug", "shared", "rug", 128, 102],
			["Doormat", "shared", "doormat", 128, 158],
		],
		"fixtures": [
			["InnFireplace", "anim_chimney_fireplace_4f.png", 212, 42, 28, 14, 7.0, &"stone"],
			["InnCauldron", "anim_cauldron_stew_4f.png", 174, 48, 16, 10, 6.0, &"metal"],
			["WallClock", "anim_wall_clock_4f.png", 128, 28, 0, 0, 4.0, &""],
		],
		"notes": [
			["NoticeBoard", "village", "notice_board", 112, 44, &"wood", ["Rising Dawn Inn — Today's Special: Roasted Onion Soup (5 Sols).", "Rooms upstairs are booked by traveling Skavian merchants."]],
		],
	},
	"woodcutter": {
		"cols": 14,
		"rows": 10,
		"door_col": 6,
		"return_spawn": &"from_woodcutter",
		"bays": [WALL_PLAIN, WALL_WINDOW, WALL_PLAIN, WALL_VARIANT, WALL_PLAIN, WALL_WINDOW, WALL_PLAIN],
		"hearth": Rect2i(7, 2, 3, 3),
		"lights": [[144, 48, 0.72, 0.75], [64, 104, 0.4, 0.5], [48, 22, 0.3, 0.45]],
		"props": [
			["CotBed", "village", "cot_bed", 26, 62, 22, 26, &"fabric"],
			["WoodStove", "village", "wood_stove", 144, 48, 22, 14, &"metal"],
			["SawRack", "village", "saw_rack", 80, 40, 22, 10, &"wood"],
			["LogPile", "village", "log_pile", 192, 54, 28, 14, &"wood"],
			["ChoppingBlock", "village", "chopping_block", 196, 98, 14, 10, &"wood"],
			["WorkTable", "shared", "work_table", 66, 112, 28, 14, &"wood"],
			["WorkStool", "shared", "stool", 96, 114, 12, 8, &"wood"],
		],
		"flat": [
			["CabinRug", "shared", "rug", 112, 134],
			["Doormat", "shared", "doormat", 112, 158],
		],
		"fixtures": [
			["TableLantern", "anim_table_lantern_4f.png", 66, 100, 0, 0, 6.0, &""],
			["WallSconce", "anim_wall_candle_sconce_4f.png", 112, 26, 0, 0, 6.0, &""],
		],
		"notes": [
			["TimberLog", "village", "log_pile", 174, 136, &"wood", ["Stacked pine logs split cleanly for the Dawnhearth hearths.", "A tall mug of pine-needle tea sits warm on the stove."]],
		],
	},
}

@export var interior_id: String = "herbalist"

var _shared_rects: Dictionary = {}
var _village_rects: Dictionary = {}
var _lights: Array[PointLight2D] = []
var _light_time: float = 0.0

@onready var floor_layer: TileMapLayer = $Floor
@onready var wall_layer: TileMapLayer = $Walls


func _ready() -> void:
	var cfg: Dictionary = LAYOUTS.get(interior_id, LAYOUTS["herbalist"])
	if floor_layer.get_used_cells().is_empty():
		_paint_floor(cfg)
	if wall_layer.get_used_cells().is_empty():
		_paint_walls(cfg)
	if Engine.is_editor_hint():
		return
	var manifest: Dictionary = SpriteSheetLoader.load_json(DIR + "manifest.json")
	_shared_rects = manifest.get("static_props", {}).get("rects", {})
	_village_rects = manifest.get("village_props", {}).get("rects", {})
	_build_wall_collisions(cfg)
	_build_props(cfg)
	_build_fixtures(cfg)
	_build_notes(cfg)
	_setup_lights(cfg)
	_wire_exit_door(cfg)
	GameState.set_flag(&"ari_joined")
	super._ready()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _lights.is_empty():
		return
	_light_time += delta
	for i: int in _lights.size():
		var light: PointLight2D = _lights[i]
		if is_instance_valid(light):
			light.energy = 0.68 + 0.06 * sin(_light_time * 6.5 + float(i) * 1.4)


func _paint_floor(cfg: Dictionary) -> void:
	var cols: int = int(cfg["cols"])
	var rows: int = int(cfg["rows"])
	var door_col: int = int(cfg["door_col"])
	for y: int in range(2, rows):
		for x: int in range(0, cols):
			floor_layer.set_cell(Vector2i(x, y), SRC, Vector2i(x % 3, y % 3))
	var hearth: Rect2i = cfg["hearth"]
	if hearth.size.x > 0 and hearth.size.y > 0:
		for y: int in hearth.size.y:
			var hy: int = 0 if y == 0 else (2 if y == hearth.size.y - 1 else 1)
			for x: int in hearth.size.x:
				var hx: int = 0 if x == 0 else (2 if x == hearth.size.x - 1 else 1)
				var tile: Vector2i = HEARTH + Vector2i(hx, hy)
				if hx == 1 and hy == 1 and ((x + y) % 2 == 1):
					tile = HEARTH_FILL
				floor_layer.set_cell(hearth.position + Vector2i(x, y), SRC, tile)
	for x: int in [door_col, door_col + 1]:
		floor_layer.set_cell(Vector2i(x, rows), SRC, Vector2i(x % 3, rows % 3))


func _paint_walls(cfg: Dictionary) -> void:
	var cols: int = int(cfg["cols"])
	var rows: int = int(cfg["rows"])
	var door_col: int = int(cfg["door_col"])
	var bays: Array = cfg["bays"]
	for bay: int in bays.size():
		for y: int in 2:
			for x: int in 2:
				wall_layer.set_cell(Vector2i(bay * 2 + x, y), SRC, bays[bay] + Vector2i(x, y))
	wall_layer.set_cell(Vector2i(-1, -1), SRC, B_NW)
	for x: int in range(0, cols):
		wall_layer.set_cell(Vector2i(x, -1), SRC, B_N)
	wall_layer.set_cell(Vector2i(cols, -1), SRC, B_NE)
	for y: int in range(0, rows):
		wall_layer.set_cell(Vector2i(-1, y), SRC, B_W)
		wall_layer.set_cell(Vector2i(cols, y), SRC, B_E)
	wall_layer.set_cell(Vector2i(-1, rows), SRC, B_SW)
	for x: int in range(0, cols):
		var tile: Vector2i = B_S
		if x == door_col:
			tile = DOOR_L
		elif x == door_col + 1:
			tile = DOOR_R
		wall_layer.set_cell(Vector2i(x, rows), SRC, tile)
	wall_layer.set_cell(Vector2i(cols, rows), SRC, B_SE)
	for y: int in range(-6, rows + 7):
		for x: int in range(-8, cols + 9):
			var cell := Vector2i(x, y)
			if x >= 0 and x < cols and y >= 2 and y < rows:
				continue
			if wall_layer.get_cell_source_id(cell) == -1:
				wall_layer.set_cell(cell, SRC, VOID)


func _build_wall_collisions(cfg: Dictionary) -> void:
	var cols: int = int(cfg["cols"])
	var rows: int = int(cfg["rows"])
	var door_col: int = int(cfg["door_col"])
	var w_px: float = cols * TILE
	var h_px: float = rows * TILE
	var door_x0: float = door_col * TILE
	var door_x1: float = (door_col + 2) * TILE
	var body := StaticBody2D.new()
	body.name = "WallCollision"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var rects: Array[Rect2] = [
		Rect2(-32, -32, w_px + 64, 66),              # north wall (stops at y 34)
		Rect2(-32, 0, 34, h_px + 32),                # west wall
		Rect2(w_px - 2, 0, 34, h_px + 32),           # east wall
		Rect2(-32, h_px, door_x0 + 32, 32),          # south left of door
		Rect2(door_x1, h_px, w_px + 32 - door_x1, 32), # south right of door
		Rect2(door_x0 - 4, h_px + 16, 40, 16),       # backstop behind doorway
	]
	for r: Rect2 in rects:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = r.size
		shape.shape = box
		shape.position = r.get_center()
		body.add_child(shape)


func _sheet_and_rect(source_kind: String, key: String) -> Array:
	var is_village: bool = source_kind == "village"
	var tex: Texture2D = PROPS_VILLAGE if is_village else PROPS_SHARED
	var dict: Dictionary = _village_rects if is_village else _shared_rects
	var v: Array = dict.get(key, [0, 0, 16, 16])
	return [tex, Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))]


func _build_props(cfg: Dictionary) -> void:
	for f: Array in cfg["props"]:
		var sr: Array = _sheet_and_rect(String(f[1]), String(f[2]))
		var prop := AtlasProp.new()
		prop.name = String(f[0])
		prop.atlas = sr[0] as Texture2D
		prop.region = sr[1] as Rect2
		prop.base_size = Vector2(float(f[5]), float(f[6]))
		prop.hit_material = f[7]
		prop.position = Vector2(float(f[3]), float(f[4]))
		add_child(prop, true)
	for f: Array in cfg["flat"]:
		var sr: Array = _sheet_and_rect(String(f[1]), String(f[2]))
		var flat := AtlasProp.new()
		flat.name = String(f[0])
		flat.atlas = sr[0] as Texture2D
		flat.region = sr[1] as Rect2
		flat.base_size = Vector2.ZERO
		flat.flat_on_floor = true
		flat.position = Vector2(float(f[3]), float(f[4]))
		add_child(flat, true)


func _build_fixtures(cfg: Dictionary) -> void:
	for f: Array in cfg["fixtures"]:
		var sheet: Texture2D = load(DIR + String(f[1])) as Texture2D
		var cell := Vector2(sheet.get_width() / 4.0, sheet.get_height())
		var prop := AtlasProp.new()
		prop.name = String(f[0])
		prop.atlas = sheet
		prop.region = Rect2(Vector2.ZERO, cell)
		prop.base_size = Vector2(float(f[4]), float(f[5]))
		prop.hit_material = f[7]
		prop.anim_sheet = sheet
		prop.anim_cols = 4
		prop.anim_fps = float(f[6])
		prop.position = Vector2(float(f[2]), float(f[3]))
		add_child(prop, true)


func _build_notes(cfg: Dictionary) -> void:
	for n: Array in cfg["notes"]:
		var sr: Array = _sheet_and_rect(String(n[1]), String(n[2]))
		var sign := Signpost.new()
		sign.name = String(n[0])
		sign.atlas = sr[0] as Texture2D
		sign.region = sr[1] as Rect2
		sign.base_size = Vector2(14, 10)
		sign.hit_material = n[5]
		var lines := PackedStringArray()
		for line: String in n[6]:
			lines.append(line)
		sign.lines = lines
		sign.position = Vector2(float(n[3]), float(n[4]))
		add_child(sign, true)


func _setup_lights(cfg: Dictionary) -> void:
	var tex: Texture2D = _radial_texture()
	for l: Array in cfg["lights"]:
		var light := PointLight2D.new()
		light.position = Vector2(float(l[0]), float(l[1]))
		light.color = Color(1.0, 0.86, 0.52, 1.0)
		light.energy = float(l[2])
		light.texture_scale = float(l[3])
		light.texture = tex
		add_child(light)
		_lights.append(light)


func _wire_exit_door(cfg: Dictionary) -> void:
	var door: DoorTrigger = get_node_or_null(^"FrontDoor") as DoorTrigger
	if door != null:
		door.target_scene = FIELD_SCENE
		door.target_spawn = cfg["return_spawn"]
		door.arrive_facing = Vector2.DOWN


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
