extends Level
## The "perfect screen" (reboot plan 14.4, task C5): one 20x11 meadow screen on
## OverworldTerrain with the v2 tile kit. Landmark: the waterfall. Two height
## levels: a chest terrace Neo can see but not reach (west) and a terrace with
## front stairs and an [E] ledge hop (east). Secrets: a cracked wall and a
## tall grass clump. Run it with F6.

const HEIGHTS: PackedStringArray = [
	"11111111110111111110",
	"11111111110111111110",
	"00000000000111111110",
	"00000000000000000000",
	"00000000000000000000",
	"00000000000000000000",
	"00000000000000000000",
	"00000000000000000000",
	"00000000000000000000",
	"000000000000000000TT",
	"00000000000000000TTT",
	"00000000000000000TTT",
]
const SURFACES: PackedStringArray = [
	"....................",
	"....................",
	"....................",
	"....................",
	"....~~..............",
	"...~~~~......dd.....",
	"...~~~~....dddd.....",
	"...........ddd......",
	".........ddddddddddd",
	"dddddddddd..........",
	"....................",
	"....................",
]
## X is the centre of the 3-wide cracked wall under the chest terrace.
const FEATURES: PackedStringArray = [
	"....................",
	"....WW..X...........",
	".............SSS....",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
]
const DECALS: Dictionary = {
	Vector2i(1, 7): "daisy", Vector2i(2, 7): "blossom", Vector2i(11, 10): "daisy",
	Vector2i(12, 10): "blossom", Vector2i(16, 6): "daisy", Vector2i(2, 10): "clover",
	Vector2i(10, 3): "clover", Vector2i(11, 5): "pebbles", Vector2i(15, 10): "pebbles",
	Vector2i(9, 11): "dig_spot",
}
const TREES: Array = [["pine", Vector2(26, 94)], ["oak", Vector2(266, 120)]]
const ROCKS: Array = [["rock_big", Vector2(168, 76)], ["rock_small", Vector2(300, 108)]]
## Tall grass clump (second secret): its tufts roll the "grass" drop table.
const GRASS_ORIGIN: Vector2 = Vector2(30, 180)
const HEAD_ROOM: float = 20.0
## On the west terrace: no stairs lead there, a promise for a later tool.
const CHEST_POS: Vector2 = Vector2(136, 24)
const PROPS: Texture2D = preload("res://assets/r0_placeholder/props_16.png")

var terrain: OverworldTerrain
var ambient: Ambient


func _ready() -> void:
	terrain = OverworldTerrain.new()
	terrain.name = "Terrain"
	add_child(terrain)
	terrain.build(HEIGHTS, SURFACES, FEATURES, DECALS)
	_add_water_life()
	_add_props()
	_add_ambient()
	_add_bounds()
	if SceneTransition.last_spawn_id == &"":
		GameState.has_sword = true
	super._ready()


func terrain_height(pos: Vector2) -> int:
	return terrain.height_at(pos)


func _add_water_life() -> void:
	var life := WaterLife.new()
	life.name = "WaterLife"
	life.lily_pads = 5
	life.leaves = 2
	life.fish = 3
	life.reed_chance = 0.3
	life.reed_min_water = 1
	for fall: Dictionary in terrain.falls:
		life.keep_clear.append(fall["clear"])
	life.keep_clear.append_array(terrain.bridges)
	add_child(life)
	life.layer_path = life.get_path_to(terrain.ground)


## Butterflies over the flowers, two birds, leaves under the oak, glints on the
## pond and rustles in the tall grass (A5 art).
func _add_ambient() -> void:
	ambient = Ambient.new()
	ambient.name = "Ambient"
	ambient.butterfly_homes.assign([Vector2(28, 108), Vector2(200, 160)])
	ambient.bird_spots.assign([Vector2(144, 102), Vector2(248, 176)])
	ambient.leaf_sources.assign([Vector2(266, 96)])
	ambient.water_points.assign([Vector2(60, 92), Vector2(104, 98), Vector2(80, 102)])
	for row: int in 2:
		for i: int in 5:
			ambient.grass_points.append(GRASS_ORIGIN + Vector2(i * 12 + row * 6, row * 7))
	add_child(ambient)


func _add_props() -> void:
	for t: Array in TREES:
		var tree := CanopyTree.new()
		tree.name = "Tree"
		tree.kind = t[0]
		tree.position = t[1]
		add_child(tree, true)
	var rocks: Texture2D = load(OverworldTerrain.OW + "rocks_set_16px.png") as Texture2D
	var regions: Dictionary = SpriteSheetLoader.load_json(
			OverworldTerrain.OW + "manifest.json")["rocks_set"]["regions"]
	for r: Array in ROCKS:
		var rock := AtlasProp.new()
		rock.name = "Rock"
		rock.atlas = rocks
		rock.region = _rect(regions[r[0]])
		rock.base_size = Vector2(18, 7) if r[0] == "rock_big" else Vector2(11, 5)
		rock.base_offset_y = 1.0
		rock.hit_material = &"stone"
		rock.position = r[1]
		add_child(rock, true)
	var props: Dictionary = SpriteSheetLoader.load_json("res://assets/r0_placeholder/props.json")
	var sway: Texture2D = load(OverworldTerrain.OW + "anim_tall_grass_4f.png") as Texture2D
	for row: int in 2:
		for i: int in 5:
			var pos: Vector2 = GRASS_ORIGIN + Vector2(i * 12 + row * 6, row * 7)
			var tuft: Breakable = Breakable.make(self, "TallGrass", PROPS, _rect(props["grass"]),
					_rect(props["grass_cut"]), &"grass", pos, Vector2.ZERO, 1, &"grass")
			tuft.bend_on_touch = true
			tuft.anim_fps = 4.0
			tuft.anim_sheet = sway
	var chest := OverworldChest.new()
	chest.name = "HookChest"
	chest.flag = &"perfect_screen_chest"
	chest.sols = 50
	chest.position = CHEST_POS
	add_child(chest)
	# The cracked wall can be inspected from the grass below it.
	var crack := Signpost.new()
	crack.name = "CrackedHint"
	crack.atlas = PROPS
	crack.region = Rect2(0, 0, 1, 1)
	crack.base_size = Vector2.ZERO
	crack.lines = PackedStringArray(["This rock is cracked. Something heavy could break it."])
	crack.position = Vector2(136, 66)
	add_child(crack)
	crack.get_sprite().visible = false


func _add_bounds() -> void:
	var r: Rect2 = room_rect
	var body := StaticBody2D.new()
	body.name = "Bounds"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	# The top wall reaches lower: Neo's feet are his origin, so this keeps all
	# of him on screen up on the terraces.
	for wall: Rect2 in [Rect2(-16, -16, r.size.x + 32, 16 + HEAD_ROOM), Rect2(-16, r.size.y - 3, r.size.x + 32, 16),
			Rect2(-16, -16, 20, r.size.y + 32), Rect2(r.size.x - 4, -16, 20, r.size.y + 32)]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = wall.size
		shape.shape = box
		shape.position = wall.get_center()
		body.add_child(shape)


func _rect(v: Array) -> Rect2:
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))
