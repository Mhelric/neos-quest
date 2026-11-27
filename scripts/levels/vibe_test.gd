@tool
extends Level
## R0 vibe test for the 16 px reboot (docs/reboot_plan.md): one small meadow
## at the new scale (320x180 view, 16 px tiles, 32x32 chibi Neo) with a dirt
## road, a pond, a cliff, trees, bushes and tall grass to cut, and rocks that
## bounce the sword. Placeholder art only (assets/r0_placeholder/).
##
## Ground is painted from code while the layer is empty. Dirt and water use
## corner matching: each tile picks one of 16 variants from which of its 4
## corners (vertices) are dirt or water.

const TILE: int = 16
const W_TILES: int = 32
const H_TILES: int = 22
const SRC: int = 0
const PROPS: Texture2D = preload("res://assets/r0_placeholder/props_16.png")
const PROPS_JSON: String = "res://assets/r0_placeholder/props.json"

## Dirt vertices (corner points, not tiles). A run of dirt vertices from a
## to b shows as dirt from about a - 0.5 to b + 0.5 tiles.
const DIRT_VERTS: Array[Rect2i] = [
	Rect2i(0, 12, 16, 2),   # road from the west edge
	Rect2i(9, 8, 7, 7),     # clearing
	Rect2i(15, 9, 9, 2),    # path east under the cliff
	Rect2i(12, 14, 2, 5),   # path south toward the grass patch
]
const WATER_VERTS: Array[Rect2i] = [
	Rect2i(18, 14, 8, 5),
	Rect2i(20, 13, 4, 1),
	Rect2i(17, 15, 1, 3),
	Rect2i(21, 19, 3, 1),
]
## Cliff plateau top (tiles); its 2-row rock face hangs below it.
const PLATEAU: Rect2i = Rect2i(21, 2, 8, 4)
const FACE_ROWS: int = 2

## [kind, x, y] foot positions in px.
const TREES: Array = [
	["oak", 10, 30], ["pine", 34, 22], ["oak", 60, 34], ["pine", 88, 24], ["blossom", 116, 32],
	["oak", 146, 28], ["pine", 172, 22], ["oak", 200, 34], ["pine", 228, 24], ["oak", 258, 30],
	["pine", 290, 26], ["oak", 318, 34],
	["pine", 372, 58], ["pine", 428, 50], ["blossom", 456, 82],
	["oak", 500, 40], ["pine", 504, 120], ["oak", 498, 168], ["pine", 506, 214], ["oak", 500, 262], ["pine", 504, 306],
	["oak", 12, 350], ["pine", 44, 344], ["oak", 76, 352], ["pine", 108, 346], ["oak", 142, 352],
	["blossom", 186, 350], ["pine", 222, 344], ["oak", 256, 352], ["pine", 290, 346], ["oak", 326, 352],
	["pine", 362, 344], ["oak", 398, 352], ["blossom", 434, 348], ["oak", 470, 352],
	["pine", 8, 76], ["oak", 6, 124], ["pine", 10, 168], ["oak", 6, 262], ["pine", 10, 306],
	["blossom", 96, 126], ["oak", 64, 214], ["pine", 330, 190],
]
const BUSHES: Array[Vector2] = [
	Vector2(110, 150), Vector2(98, 160), Vector2(252, 128), Vector2(266, 138),
	Vector2(176, 246), Vector2(192, 252), Vector2(240, 210), Vector2(412, 192),
]
const ROCKS: Array = [["rock_big", 326, 134], ["rock_small", 452, 140], ["rock_small", 232, 300], ["rock_big", 104, 300]]
## Tall grass patch (south-west): top-left of the patch, columns x rows.
const GRASS_PATCH: Rect2 = Rect2(30, 236, 6, 4)

## Arthur's house (assets/tilesets/buildings_16px/manifest.json): its foot
## line sits at HOUSE_FOOT, facing the clearing. The image's foot point is
## (72, 102); the door cell's top-left is (30, 72).
const HOUSE_TEX: Texture2D = preload("res://assets/tilesets/buildings_16px/arthurs_house_16px.png")
const HOUSE_FOOT: Vector2 = Vector2(204, 112)
const HOUSE_IMAGE_FOOT: Vector2 = Vector2(72, 102)
const HOUSE_SCENE: String = "res://scenes/levels/arthurs_house_16.tscn"

## Sandbox only: Ari tags along when the vibe test is started directly.
@export var ari_in_sandbox: bool = true


func _ready() -> void:
	var ground: TileMapLayer = get_node_or_null(^"Ground") as TileMapLayer
	if ground != null and ground.get_used_cells().is_empty():
		_paint_ground(ground)
	if Engine.is_editor_hint():
		return
	if ground != null:
		_paint_lively_water(ground)
	_build_props()
	_build_house()
	_build_bounds()
	_build_water_and_cliff_collision()
	var started_here: bool = SceneTransition.last_spawn_id == &""
	if started_here:
		# Straight into the sandbox: sword in hand, shield still in the chest.
		GameState.has_sword = true
		GameState.has_shield = false
		if ari_in_sandbox:
			GameState.set_flag(&"ari_joined")
	super._ready()


# --------------------------------------------------------------- ground

func _paint_ground(layer: TileMapLayer) -> void:
	for y: int in H_TILES:
		for x: int in W_TILES:
			var cell := Vector2i(x, y)
			var water: int = _corner_index(cell, WATER_VERTS)
			var dirt: int = _corner_index(cell, DIRT_VERTS)
			if water == 15:
				layer.set_cell(cell, SRC, Vector2i(0, 5))
			elif water > 0:
				layer.set_cell(cell, SRC, Vector2i(water % 8, 3 + water / 8))
			elif dirt > 0:
				layer.set_cell(cell, SRC, Vector2i(dirt % 8, 1 + dirt / 8))
			else:
				layer.set_cell(cell, SRC, Vector2i(_grass_variant(cell), 0))
	for y: int in range(PLATEAU.position.y, PLATEAU.end.y + FACE_ROWS):
		for x: int in range(PLATEAU.position.x, PLATEAU.end.x):
			var c: int = 0 if x == PLATEAU.position.x else (2 if x == PLATEAU.end.x - 1 else 1)
			var atlas: Vector2i
			if y < PLATEAU.end.y:
				var r: int = 0 if y == PLATEAU.position.y else (2 if y == PLATEAU.end.y - 1 else 1)
				atlas = Vector2i(c, 6 + r)
			else:
				atlas = Vector2i(c, 9 + (y - PLATEAU.end.y))
			layer.set_cell(Vector2i(x, y), SRC, atlas)


## Swaps the pond to the code-drawn lively water (assets/tilesets/water_16px/)
## and brings it to life with a WaterLife node. Runtime only: the editor keeps
## the placeholder water so r0_overworld.tres is never touched.
func _paint_lively_water(layer: TileMapLayer) -> void:
	var ts: TileSet = layer.tile_set.duplicate() as TileSet
	var src: int = WaterLife.add_lively_source(ts)
	layer.tile_set = ts
	for y: int in H_TILES:
		for x: int in W_TILES:
			var cell := Vector2i(x, y)
			var idx: int = _corner_index(cell, WATER_VERTS)
			if idx > 0:
				layer.set_cell(cell, src, WaterLife.tile_for(idx, cell))
	if get_node_or_null(^"WaterLife") != null:
		return
	var life := WaterLife.new()
	life.name = "WaterLife"
	life.lily_pads = 4
	life.leaves = 3
	life.fish = 2
	add_child(life)
	life.layer_path = life.get_path_to(layer)


## Which of the cell's 4 corners lie in `verts`: TL | TR<<1 | BL<<2 | BR<<3.
func _corner_index(cell: Vector2i, verts: Array[Rect2i]) -> int:
	var idx: int = 0
	var corners: Array[Vector2i] = [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]
	for i: int in 4:
		for r: Rect2i in verts:
			if r.has_point(corners[i]):
				idx |= 1 << i
				break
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


# --------------------------------------------------------------- props

func _build_props() -> void:
	var regions: Dictionary = SpriteSheetLoader.load_json(PROPS_JSON)
	for t: Array in TREES:
		var kind: String = t[0]
		var prop := AtlasProp.new()
		prop.name = "Tree"
		prop.atlas = PROPS
		prop.region = _rect(regions[kind])
		prop.base_size = Vector2(6, 4) if kind == "pine" else Vector2(8, 5)
		prop.base_offset_y = 1.0
		prop.hit_material = &"foliage"
		prop.position = Vector2(t[1], t[2])
		add_child(prop, true)
		prop.sway_amount = 0.8
		prop.sway = true
	for p: Vector2 in BUSHES:
		Breakable.make(self, "Bush", PROPS, _rect(regions["bush"]), _rect(regions["bush_cut"]), &"foliage", p, Vector2(10, 5))
	for r: Array in ROCKS:
		var rock := AtlasProp.new()
		rock.name = "Rock"
		rock.atlas = PROPS
		rock.region = _rect(regions[r[0]])
		rock.base_size = Vector2(18, 7) if r[0] == "rock_big" else Vector2(11, 5)
		rock.base_offset_y = 1.0
		rock.hit_material = &"stone"
		rock.position = Vector2(r[1], r[2])
		add_child(rock, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for gy: int in int(GRASS_PATCH.size.y):
		for gx: int in int(GRASS_PATCH.size.x):
			var pos: Vector2 = GRASS_PATCH.position + Vector2(gx * 14 + rng.randi_range(-2, 2) + (gy % 2) * 7, gy * 12 + rng.randi_range(-1, 1))
			# No base: Neo walks through tall grass (it bends and rustles) and cuts it.
			var tuft: Breakable = Breakable.make(self, "TallGrass", PROPS, _rect(regions["grass"]), _rect(regions["grass_cut"]), &"grass", pos, Vector2.ZERO)
			tuft.bend_on_touch = true


func _rect(v: Array) -> Rect2:
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))


# --------------------------------------------------------------- house

## Arthur's house with its swinging door; walking into the doorway enters
## arthurs_house_16.tscn (spawn `from_yard`). Coming back out lands on the
## `from_house` marker in front of the door.
func _build_house() -> void:
	var house := StaticBody2D.new()
	house.name = "ArthursHouse"
	house.collision_layer = 1
	house.collision_mask = 0
	house.position = HOUSE_FOOT
	add_child(house)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = HOUSE_TEX
	sprite.centered = false
	sprite.offset = -HOUSE_IMAGE_FOOT
	house.add_child(sprite)
	# Wall base (image rect x 16-136, y 70-100) with the doorway (x 34-54) left open.
	for r: Rect2 in [Rect2(16, 70, 18, 30), Rect2(54, 70, 82, 30), Rect2(34, 70, 20, 18)]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = r.size
		shape.shape = box
		shape.position = r.get_center() - HOUSE_IMAGE_FOOT
		house.add_child(shape)
	var door := BuildingDoor.new()
	door.name = "Door"
	door.position = Vector2(30, 72) - HOUSE_IMAGE_FOOT
	house.add_child(door)
	var trigger := DoorTrigger.new()
	trigger.name = "FrontDoor"
	trigger.target_scene = HOUSE_SCENE
	trigger.target_spawn = &"from_yard"
	trigger.arrive_facing = Vector2.UP
	trigger.position = Vector2(44, 95) - HOUSE_IMAGE_FOOT
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 10)
	cs.shape = rect
	trigger.add_child(cs)
	house.add_child(trigger)


# --------------------------------------------------------------- collision

func _build_bounds() -> void:
	var w: float = W_TILES * TILE
	var h: float = H_TILES * TILE
	_wall(Rect2(-16, -16, w + 32, 40))        # north (behind the tree line)
	_wall(Rect2(-16, h - 12, w + 32, 28))     # south
	_wall(Rect2(-16, -16, 26, h + 32))        # west
	_wall(Rect2(w - 10, -16, 26, h + 32))     # east


func _build_water_and_cliff_collision() -> void:
	for y: int in H_TILES:
		for x: int in W_TILES:
			var idx: int = _corner_index(Vector2i(x, y), WATER_VERTS)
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
	var top: Vector2 = Vector2(PLATEAU.position) * TILE
	var size: Vector2 = Vector2(PLATEAU.size.x, PLATEAU.size.y + FACE_ROWS) * TILE
	_wall(Rect2(top, size - Vector2(0, 4)))


func _wall(r: Rect2) -> void:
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
