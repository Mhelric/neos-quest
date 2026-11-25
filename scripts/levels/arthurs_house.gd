@tool
extends Level
## Arthur's blacksmith house (Phase 1, step 3). Neo starts here, opens the
## Equipment Chest for his sword and shield, then leaves by the south door.
##
## The floor/wall tiles are painted from code only while the TileMapLayers are
## empty, so you can repaint them by hand in the editor and your version wins.
## Wall collisions and the forge light are built at runtime.

const TILES_X: int = 12          # room width in tiles (384 px)
const TILES_Y: int = 8           # room height in tiles (256 px), rows 0-1 are the north wall
const TILE: int = 32
const DOOR_X: int = 5            # left door jamb column; the opening is x 176-208
const SRC: int = 0

# Atlas coords in arthurs_interior_tileset_32x32.png (see the manifest).
const WALL_PLAIN: Vector2i = Vector2i(3, 0)
const WALL_VARIANT: Vector2i = Vector2i(5, 0)
const WALL_WINDOW: Vector2i = Vector2i(7, 0)
const HEARTH: Vector2i = Vector2i(9, 0)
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

## One entry per 64 px wall bay, west to east.
const WALL_BAYS: Array[Vector2i] = [WALL_PLAIN, WALL_WINDOW, WALL_VARIANT, WALL_PLAIN, WALL_VARIANT, WALL_WINDOW]

@export var forge_flicker: bool = true

var _forge_light: PointLight2D
var _light_time: float = 0.0

@onready var floor_layer: TileMapLayer = $Floor
@onready var wall_layer: TileMapLayer = $Walls


func _ready() -> void:
	if floor_layer.get_used_cells().is_empty():
		_paint_floor()
	if wall_layer.get_used_cells().is_empty():
		_paint_walls()
	_setup_forge_light()
	if Engine.is_editor_hint():
		return
	_setup_forge_fire()
	_build_wall_collisions()
	_setup_seats()
	super._ready()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not forge_flicker or _forge_light == null:
		return
	_light_time += delta
	_forge_light.energy = 0.95 + 0.08 * sin(_light_time * 7.0) + 0.05 * sin(_light_time * 17.3)


func _paint_floor() -> void:
	for y: int in TILES_Y:
		for x: int in TILES_X:
			floor_layer.set_cell(Vector2i(x, y), SRC, Vector2i(x % 3, y % 3))
	# Cobblestone hearth pad under the forge (3x3, top-left corner).
	for y: int in 3:
		for x: int in 3:
			floor_layer.set_cell(Vector2i(x, y + 2), SRC, HEARTH + Vector2i(x, y))
	# Floor shows through the open half of the door jambs.
	floor_layer.set_cell(Vector2i(DOOR_X, TILES_Y), SRC, Vector2i(DOOR_X % 3, TILES_Y % 3))
	floor_layer.set_cell(Vector2i(DOOR_X + 1, TILES_Y), SRC, Vector2i((DOOR_X + 1) % 3, TILES_Y % 3))


func _paint_walls() -> void:
	# North wall bays (2x2 tiles each).
	for bay: int in WALL_BAYS.size():
		var origin: Vector2i = WALL_BAYS[bay]
		for y: int in 2:
			for x: int in 2:
				wall_layer.set_cell(Vector2i(bay * 2 + x, y), SRC, origin + Vector2i(x, y))
	# Cutaway frame around the room.
	wall_layer.set_cell(Vector2i(-1, -1), SRC, B_NW)
	wall_layer.set_cell(Vector2i(TILES_X, -1), SRC, B_NE)
	wall_layer.set_cell(Vector2i(-1, TILES_Y), SRC, B_SW)
	wall_layer.set_cell(Vector2i(TILES_X, TILES_Y), SRC, B_SE)
	for x: int in TILES_X:
		wall_layer.set_cell(Vector2i(x, -1), SRC, B_N)
		var south: Vector2i = B_S
		if x == DOOR_X:
			south = DOOR_L
		elif x == DOOR_X + 1:
			south = DOOR_R
		wall_layer.set_cell(Vector2i(x, TILES_Y), SRC, south)
	for y: int in TILES_Y:
		wall_layer.set_cell(Vector2i(-1, y), SRC, B_W)
		wall_layer.set_cell(Vector2i(TILES_X, y), SRC, B_E)
	# Dark void around the house so the rest of the screen isn't empty.
	for y: int in range(-6, TILES_Y + 6):
		for x: int in range(-10, TILES_X + 10):
			var cell := Vector2i(x, y)
			if x >= -1 and x <= TILES_X and y >= -1 and y <= TILES_Y:
				continue
			wall_layer.set_cell(cell, SRC, VOID)


func _build_wall_collisions() -> void:
	var w: float = TILES_X * TILE
	var h: float = TILES_Y * TILE
	var door_left: float = DOOR_X * TILE + 16.0
	var door_right: float = door_left + 32.0
	var body := StaticBody2D.new()
	body.name = "WallCollision"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var rects: Array[Rect2] = [
		Rect2(-64, -64, w + 128, 64 + 68),              # north wall (feet stop at y 68)
		Rect2(-64, 0, 66, h + 64),                       # west
		Rect2(w - 2, 0, 66, h + 64),                     # east
		Rect2(-64, h, door_left + 64, 64),               # south, left of the door
		Rect2(door_right, h, w - door_right + 64, 64),   # south, right of the door
		Rect2(door_left - 16, h + 30, 64, 34),           # behind the door trigger
	]
	for rect: Rect2 in rects:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.get_center()
		body.add_child(shape)
	# The sword clacks off the plaster north wall and the oak side walls.
	HitSurface.make(self, Rect2(0, 0, w, 76), &"plaster")
	HitSurface.make(self, Rect2(-16, 0, 18, h), &"wood")
	HitSurface.make(self, Rect2(w - 2, 0, 18, h), &"wood")
	HitSurface.make(self, Rect2(0, h, door_left, 16), &"wood")
	HitSurface.make(self, Rect2(door_right, h, w - door_right, 16), &"wood")


func _setup_forge_light() -> void:
	_forge_light = get_node_or_null(^"ForgeLight") as PointLight2D
	if _forge_light == null or _forge_light.texture != null:
		return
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
	_forge_light.texture = tex


func _setup_forge_fire() -> void:
	var forge: Node2D = get_node_or_null(^"Forge") as Node2D
	if forge == null or forge.get_node_or_null(^"ForgeFire") != null:
		return
	# Inside the stone firebox arch above the logs (covers the static painted flame).
	FireEffect.make(forge, "ForgeFire", Vector2(-11.0, -25.0), Vector2(24.0, 17.0), _forge_light, 0.95, true)


func _setup_seats() -> void:
	var stool_l: Node2D = get_node_or_null(^"StoolLeft") as Node2D
	if stool_l != null:
		Seat.make(stool_l, "StoolLeftSeat", Vector2.ZERO, Seat.Kind.CHAIR,
			Vector2(0, -10), Vector2.RIGHT, Vector2(36, 32), Vector2(0, -10),
			"house_sit_stool", Vector2(38, -22))
	var stool_r: Node2D = get_node_or_null(^"StoolRight") as Node2D
	if stool_r != null:
		Seat.make(stool_r, "StoolRightSeat", Vector2.ZERO, Seat.Kind.CHAIR,
			Vector2(0, -10), Vector2.LEFT, Vector2(36, 32), Vector2(0, -10),
			"house_sit_stool", Vector2(-38, -22))
	var bed: Node2D = get_node_or_null(^"Bed") as Node2D
	if bed != null:
		Seat.make(bed, "BedSeat", Vector2.ZERO, Seat.Kind.BED,
			Vector2(-12, -26), Vector2.LEFT, Vector2(68, 80), Vector2(0, -34),
			"house_sit_bed", Vector2(18, 4))
