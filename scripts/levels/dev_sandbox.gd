extends Level
## Developer test yard for the player controller. Stands in for the
## Blacksmith Yard until step 5: the doormat at the top leads back into
## Arthur's House. Paints a fenced grass yard and shows a debug readout.

@export var start_with_sword: bool = true
@export var start_with_shield: bool = true
@export var size_in_tiles: Vector2i = Vector2i(22, 13)

const TILE: int = 32
const PROPS: Texture2D = preload("res://assets/tilesets/arthurs_yard_props.png")
const ANIM_OAK_TREE: Texture2D = preload("res://assets/tilesets/animated/oak_tree_sway_4f.png")
const ANIM_PINE_SAPLING: Texture2D = preload("res://assets/tilesets/animated/pine_sapling_sway_4f.png")
const ANIM_TALL_GRASS: Texture2D = preload("res://assets/tilesets/animated/tall_grass_sway_4f.png")
const ANIM_BUSH: Texture2D = preload("res://assets/tilesets/animated/berry_bush_sway_4f.png")
const ANIM_WILDFLOWERS: Texture2D = preload("res://assets/tilesets/animated/wildflowers_sway_4f.png")
const FENCE_H: Rect2 = Rect2(8, 277, 56, 27)
const FENCE_V: Rect2 = Rect2(156, 258, 15, 46)
const BOULDER: Rect2 = Rect2(278, 266, 38, 38)
const TALL_GRASS: Rect2 = Rect2(8, 165, 38, 41)
const TALL_GRASS_CUT: Rect2 = Rect2(54, 189, 28, 17)
const BUSH: Rect2 = Rect2(96, 167, 40, 39)
const BUSH_CUT: Rect2 = Rect2(144, 170, 36, 36)
const CRATE: Rect2 = Rect2(192, 168, 30, 38)
const CRATE_BROKEN: Rect2 = Rect2(230, 177, 37, 29)
const POT: Rect2 = Rect2(280, 173, 27, 33)
const POT_BROKEN: Rect2 = Rect2(316, 180, 38, 26)
const OAK_TREE: Rect2 = Rect2(172, 24, 100, 118)
const PINE_SAPLING: Rect2 = Rect2(288, 80, 38, 58)
const WILDFLOWERS: Rect2 = Rect2(402, 275, 28, 29)

var _fence_sprites: Array[Sprite2D] = []

@onready var ground: TileMapLayer = $Ground
@onready var features: TileMapLayer = $Features
@onready var player: Player = $Player
@onready var debug_label: Label = $DebugLayer/DebugLabel


func _ready() -> void:
	# Fresh state only when the sandbox is run directly (F6), not when Neo
	# walks in from Arthur's House.
	if SceneTransition.last_spawn_id == &"":
		GameState.new_game()
		GameState.has_sword = start_with_sword
		GameState.has_shield = start_with_shield
	_paint_ground()
	_build_fence()
	_add_boulder(Vector2(5.5 * TILE, 9 * TILE))
	_add_boulder(Vector2(16.5 * TILE, 4 * TILE))
	_add_breakables()
	_add_foliage()
	super._ready()


func _process(_delta: float) -> void:
	debug_label.text = "State: %s   Facing: %s   HP: %d/%d   %s\n%s" % [
		Player.State.keys()[player.state], _facing_name(player.facing),
		GameState.health, GameState.max_health(),
		"(invulnerable)" if player.is_invulnerable() else "",
		"Move WASD/Arrows | Shift run | J/LMB slash (x3 combo) | K/RMB shield (tap = parry) | Space roll | E talk to Ari | Esc settings | F1 test hit | F2 Ari joins",
	]


func _unhandled_input(event: InputEvent) -> void:
	# F1: simulate an attack from 40px in front of Neo to test block/parry/hurt.
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F1:
		var result: Player.HitResult = player.receive_hit(1, player.global_position + player.facing * 40.0)
		print("Test hit -> ", Player.HitResult.keys()[result])
		if GameState.is_dead():
			GameState.heal_full()
	# F2: skip ahead to Ari joining.
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F2:
		var intro: AriIntroEvent = get_node_or_null(^"AriIntroEvent") as AriIntroEvent
		if intro != null:
			intro.start()


func _paint_ground() -> void:
	for y: int in size_in_tiles.y:
		for x: int in size_in_tiles.x:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(x % 3, y % 3))
	# Feathered grass-edged dirt path on Features layer over the meadow grass.
	features.set_cell(Vector2i(10, 1), 0, Vector2i(3, 0))
	features.set_cell(Vector2i(11, 1), 0, Vector2i(5, 0))
	features.set_cell(Vector2i(10, 2), 0, Vector2i(3, 1))
	features.set_cell(Vector2i(11, 2), 0, Vector2i(5, 1))
	features.set_cell(Vector2i(10, 3), 0, Vector2i(3, 1))
	features.set_cell(Vector2i(11, 3), 0, Vector2i(5, 1))
	features.set_cell(Vector2i(10, 4), 0, Vector2i(3, 2))
	features.set_cell(Vector2i(11, 4), 0, Vector2i(5, 2))


func _build_fence() -> void:
	var w: float = size_in_tiles.x * TILE
	var h: float = size_in_tiles.y * TILE
	var x: float = 0.0
	while x < w:
		_add_prop(FENCE_H, Vector2(x + FENCE_H.size.x / 2.0, 16.0))
		_add_prop(FENCE_H, Vector2(x + FENCE_H.size.x / 2.0, h))
		x += FENCE_H.size.x
	var y: float = 16.0 + FENCE_V.size.y
	while y < h:
		_add_prop(FENCE_V, Vector2(8.0, y))
		_add_prop(FENCE_V, Vector2(w - 8.0, y))
		y += FENCE_V.size.y - 4.0
	# Invisible walls along the fence line.
	var walls := StaticBody2D.new()
	walls.name = "Bounds"
	walls.collision_layer = 1
	walls.collision_mask = 0
	add_child(walls)
	# Fence rails the sword can hit (the nearest fence piece wobbles).
	for rect: Rect2 in [Rect2(0, -12, w, 30), Rect2(0, h - 27, w, 30), Rect2(0, 0, 16, h), Rect2(w - 16, 0, 16, h)]:
		var surface: HitSurface = HitSurface.make(self, rect, &"wood")
		surface.pick_visual = _nearest_fence
	for rect: Rect2 in [Rect2(0, 0, w, 20), Rect2(0, h - 8, w, 16), Rect2(0, 0, 16, h), Rect2(w - 16, 0, 16, h)]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.get_center()
		walls.add_child(shape)


## Tall grass (top right), pots and crates (top left), berry bushes (bottom
## right): all breakable, with drops from data/drop_tables.json.
func _add_breakables() -> void:
	for gy: int in 3:
		for gx: int in 4:
			var pos := Vector2(592 + gx * 24 + (gy % 2) * 12, 180 + gy * 20)
			var g: Breakable = Breakable.make(self, "TallGrass", PROPS, TALL_GRASS, TALL_GRASS_CUT, &"grass", pos, Vector2.ZERO, 1, &"grass")
			g.anim_sheet = ANIM_TALL_GRASS
			g.anim_cols = 4
			g.anim_fps = 4.4
			g.sway = true
			g.sway_amount = 1.1
			g.bend_on_touch = true
	for pos: Vector2 in [Vector2(52, 92), Vector2(82, 88)]:
		Breakable.make(self, "Pot", PROPS, POT, POT_BROKEN, &"ceramic", pos, Vector2(20, 10), 1, &"pot")
	for pos: Vector2 in [Vector2(52, 134), Vector2(86, 132)]:
		Breakable.make(self, "Crate", PROPS, CRATE, CRATE_BROKEN, &"wood", pos, Vector2(26, 12), 2, &"crate")
	for pos: Vector2 in [Vector2(628, 380), Vector2(662, 362)]:
		var b: Breakable = Breakable.make(self, "Bush", PROPS, BUSH, BUSH_CUT, &"foliage", pos, Vector2(30, 12), 1, &"bush")
		b.anim_sheet = ANIM_BUSH
		b.anim_cols = 4
		b.anim_fps = 3.8
		b.sway = true
		b.sway_amount = 1.0


## Frame-animated trees and bendable wildflowers to make the yard feel alive.
func _add_foliage() -> void:
	_make_sway_prop("OakTree", OAK_TREE, Vector2(164, 122), Vector2(30, 14), &"wood", 1.8, false, ANIM_OAK_TREE, 3.6)
	_make_sway_prop("PineSapling", PINE_SAPLING, Vector2(486, 98), Vector2(18, 10), &"foliage", 1.5, false, ANIM_PINE_SAPLING, 4.0)
	_make_sway_prop("PineSapling2", PINE_SAPLING, Vector2(54, 260), Vector2(18, 10), &"foliage", 1.5, false, ANIM_PINE_SAPLING, 4.0)
	for i: int in 4:
		var pos: Vector2 = [Vector2(296, 118), Vector2(414, 120), Vector2(308, 316), Vector2(448, 340)][i]
		_make_sway_prop("Wildflowers%d" % (i + 1), WILDFLOWERS, pos, Vector2.ZERO, &"", 1.0, true, ANIM_WILDFLOWERS, 4.6)


func _make_sway_prop(node_name: String, region: Rect2, pos: Vector2, base: Vector2,
		mat: StringName, amount: float, bendable: bool, sheet: Texture2D = null, fps: float = 4.0) -> AtlasProp:
	var p := AtlasProp.new()
	p.name = node_name
	p.atlas = PROPS
	p.region = region
	p.base_size = base
	p.hit_material = mat
	p.anim_sheet = sheet
	p.anim_cols = 4
	p.anim_fps = fps
	p.sway = true
	p.sway_amount = amount
	p.bend_on_touch = bendable
	p.position = pos
	add_child(p, true)
	return p


func _add_boulder(pos: Vector2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(30, 14)
	shape.shape = box
	shape.position = Vector2(0, -7)
	body.add_child(shape)
	var sprite: Sprite2D = _make_sprite(BOULDER)
	body.add_child(sprite)
	add_child(body)
	HitSurface.make(body, Rect2(-15, -32, 30, 32), &"stone", sprite)


func _add_prop(region: Rect2, foot_pos: Vector2) -> void:
	var sprite: Sprite2D = _make_sprite(region)
	sprite.position = foot_pos
	add_child(sprite)
	_fence_sprites.append(sprite)


func _nearest_fence(point: Vector2) -> CanvasItem:
	var best: Sprite2D = null
	for f: Sprite2D in _fence_sprites:
		if best == null or f.global_position.distance_squared_to(point) < best.global_position.distance_squared_to(point):
			best = f
	return best


## Sprite whose origin is the bottom-centre of the region (for Y-sorting).
func _make_sprite(region: Rect2) -> Sprite2D:
	var atlas := AtlasTexture.new()
	atlas.atlas = PROPS
	atlas.region = region
	var sprite := Sprite2D.new()
	sprite.texture = atlas
	sprite.centered = false
	sprite.offset = Vector2(-region.size.x / 2.0, -region.size.y)
	return sprite


func _facing_name(f: Vector2) -> String:
	if f == Vector2.UP:
		return "up"
	if f == Vector2.DOWN:
		return "down"
	return "left" if f == Vector2.LEFT else "right"
