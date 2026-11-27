extends Level
## Preview of the code-drawn 16 px water and interior doors (F6 this scene).
## A pond with the lively water tiles and WaterLife, plus a strip of
## interior wall showing the front and side doors opening both ways.
## Swimming isn't in yet: here Neo can walk on the water, splashing in and
## leaving a wake, so the effects can be seen.

const TILE: int = 16
const W_TILES: int = 26
const H_TILES: int = 14
const INTERIOR_TEX: Texture2D = preload("res://assets/tilesets/interior_16px/interior_tileset_16px.png")
const FRONT_DOOR_TEX: Texture2D = preload("res://assets/tilesets/interior_16px/door_interior_front_5f.png")
const SIDE_DOOR_TEX: Texture2D = preload("res://assets/tilesets/interior_16px/door_interior_side_5f.png")

## Pond vertices (tiles), like vibe_test: corner (x, y) is water inside a rect.
const WATER_VERTS: Array[Rect2i] = [
	Rect2i(3, 3, 9, 7),
	Rect2i(5, 2, 5, 1),
	Rect2i(2, 5, 1, 3),
	Rect2i(6, 10, 4, 1),
	Rect2i(12, 4, 1, 4),
]
## Interior showcase: wall face rows, floor below, a side wall with a gap.
const ROOM: Rect2i = Rect2i(16, 2, 9, 10)
const FRONT_DOOR_COL: int = 18      # door spans columns 18-19 of the wall face
const SIDE_WALL_COL: int = 22
const SIDE_GAP_ROWS: Vector2i = Vector2i(6, 8)   # rows 6-7 are the doorway

@onready var ground: TileMapLayer = $Ground
@onready var interior: TileMapLayer = $Interior
@onready var water_life: WaterLife = $WaterLife

var _player: Player
var _in_water: bool = false
var _wake: AnimatedSprite2D


func _ready() -> void:
	ground.tile_set = _build_tileset()
	interior.tile_set = ground.tile_set
	_paint_pond()
	_paint_room()
	_build_bounds()
	_build_doors()
	super._ready()
	_player = get_tree().get_first_node_in_group(&"player") as Player


func _physics_process(_delta: float) -> void:
	if _player == null:
		return
	var feet: Vector2 = _player.global_position
	var wet: bool = water_life.is_open_water(water_life.to_local(feet))
	if wet and not _in_water:
		WaterLife.splash(self, to_local(feet))
		_wake = WaterLife.make_wake()
		_player.add_child(_wake)
		_wake.position = Vector2(0, -1)
	elif not wet and _in_water:
		WaterLife.ripple(self, to_local(feet))
		if is_instance_valid(_wake):
			_wake.queue_free()
	_in_water = wet
	if is_instance_valid(_wake):
		_wake.speed_scale = 1.6 if _player.velocity.length() > 1.0 else 0.6


# --------------------------------------------------------------- tiles

func _build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "ground")
	ts.set_custom_data_layer_type(0, TYPE_STRING)
	# Source 0: water_lively_16.png (animated, see WaterLife.add_lively_source).
	WaterLife.add_lively_source(ts, 0)
	# Source 1: the 16 px interior tileset (floor and wall face).
	var inner := TileSetAtlasSource.new()
	inner.texture = INTERIOR_TEX
	inner.texture_region_size = Vector2i(TILE, TILE)
	ts.add_source(inner, 1)
	for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1),
			Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 0), Vector2i(4, 0),
			Vector2i(3, 1), Vector2i(4, 1)]:
		inner.create_tile(c)
		inner.get_tile_data(c, 0).set_custom_data("ground", "wood")
	return ts


func _corner_index(cell: Vector2i) -> int:
	var idx: int = 0
	var corners: Array[Vector2i] = [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]
	for i: int in 4:
		for r: Rect2i in WATER_VERTS:
			if r.has_point(corners[i]):
				idx |= 1 << i
				break
	return idx


func _paint_pond() -> void:
	for y: int in H_TILES:
		for x: int in W_TILES:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, 0, WaterLife.tile_for(_corner_index(cell), cell))


func _paint_room() -> void:
	for y: int in range(ROOM.position.y, ROOM.end.y):
		for x: int in range(ROOM.position.x, ROOM.end.x):
			var cell := Vector2i(x, y)
			var ry: int = y - ROOM.position.y
			if ry < 2:
				interior.set_cell(cell, 1, Vector2i(3 + (x - ROOM.position.x) % 2, ry))
			else:
				interior.set_cell(cell, 1, Vector2i((x - ROOM.position.x) % 3, (ry - 2) % 3))
	# The side wall: a cutaway wall top (dark) with a doorway gap.
	for y: int in range(ROOM.position.y + 2, ROOM.end.y):
		if y >= SIDE_GAP_ROWS.x and y < SIDE_GAP_ROWS.y:
			continue
		var top := ColorRect.new()
		top.color = Color("1b1926")
		top.position = Vector2(SIDE_WALL_COL * TILE, y * TILE)
		top.size = Vector2(TILE, TILE)
		top.z_index = -9
		add_child(top)


func _build_bounds() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	add_child(body)
	var w: float = W_TILES * TILE
	var h: float = H_TILES * TILE
	for r: Rect2 in [Rect2(-16, -16, w + 32, 16), Rect2(-16, h, w + 32, 16), Rect2(-16, 0, 16, h), Rect2(w, 0, 16, h),
			# The interior wall face and the side wall (with its doorway open).
			Rect2(ROOM.position.x * TILE, ROOM.position.y * TILE, ROOM.size.x * TILE, 2 * TILE),
			Rect2(SIDE_WALL_COL * TILE, (ROOM.position.y + 2) * TILE, TILE, (SIDE_GAP_ROWS.x - ROOM.position.y - 2) * TILE),
			Rect2(SIDE_WALL_COL * TILE, SIDE_GAP_ROWS.y * TILE, TILE, (ROOM.end.y - SIDE_GAP_ROWS.y) * TILE)]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = r.size
		shape.shape = box
		shape.position = r.get_center()
		body.add_child(shape)


# --------------------------------------------------------------- doors

func _door_frames(tex: Texture2D, cell: Vector2i) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	for row: int in 2:
		var anim: StringName = [&"row0", &"row1"][row]
		sf.add_animation(anim)
		sf.set_animation_speed(anim, 12.0)
		sf.set_animation_loop(anim, false)
		for i: int in 5:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * cell.x, row * cell.y, cell.x, cell.y)
			sf.add_frame(anim, at)
	return sf


func _build_doors() -> void:
	# Front door: cell 32x48, pivot (16, 36) on the wall's floor line.
	var front := AnimatedSprite2D.new()
	front.sprite_frames = _door_frames(FRONT_DOOR_TEX, Vector2i(32, 48))
	front.centered = false
	front.position = Vector2((FRONT_DOOR_COL + 1) * TILE - 16, (ROOM.position.y + 2) * TILE - 36)
	front.z_index = -8
	add_child(front)
	_cycle(front)
	# Side door: cell 64x64, its gap (x 24..40, y 30..62) on the wall's doorway.
	var side := AnimatedSprite2D.new()
	side.sprite_frames = _door_frames(SIDE_DOOR_TEX, Vector2i(64, 64))
	side.centered = false
	side.position = Vector2(SIDE_WALL_COL * TILE - 24, SIDE_GAP_ROWS.x * TILE - 30)
	side.z_index = -8
	add_child(side)
	_cycle(side)


## Opens one way, closes, opens the other way, closes, forever.
func _cycle(door: AnimatedSprite2D) -> void:
	while is_inside_tree():
		for anim: StringName in [&"row0", &"row1"]:
			door.play(anim)
			await door.animation_finished
			await get_tree().create_timer(1.2).timeout
			door.play_backwards(anim)
			await door.animation_finished
			await get_tree().create_timer(0.8).timeout
