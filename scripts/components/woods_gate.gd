class_name WoodsGate
extends Node2D
## The double rail gate across the Whispering Woods road
## (assets/tilesets/overworld_16px/anim_woods_gate_side_5f.png: 40x56 cells,
## 5 frames closed -> open; row 0 the north leaf, hinged at cell (8, 30), row
## 1 the south leaf, hinged at cell (8, 54)). Seen from the side, the closed
## leaves meet in the middle of the 3-tile gateway; opened, they swing east
## into the woods. Each leaf is its own Y-sorted sprite so Neo walks between
## them. The origin is the north hinge; the south hinge is 48 px below.

const SHEET: Texture2D = preload("res://assets/tilesets/overworld_16px/anim_woods_gate_side_5f.png")
const CELL: Vector2i = Vector2i(40, 56)
const FRAMES: int = 5
const SPAN: float = 48.0

## The art sheet (the map maker passes the v3 one).
@export var sheet: Texture2D = SHEET
@export var fps: float = 9.0

var is_open: bool = false
var _leaves: Array[Sprite2D] = []
var _closed: StaticBody2D
var _open_body: StaticBody2D
var _frame: float = 0.0
var _target: int = 0


func _ready() -> void:
	y_sort_enabled = true
	for row: int in 2:
		var leaf := Sprite2D.new()
		leaf.name = "NorthLeaf" if row == 0 else "SouthLeaf"
		leaf.texture = sheet
		leaf.centered = false
		leaf.region_enabled = true
		add_child(leaf)
		_leaves.append(leaf)
	_closed = _body("Closed", [Rect2(-4, 0, 8, SPAN)])
	_open_body = _body("OpenLeaves", [Rect2(2, -4, 22, 5), Rect2(2, SPAN - 1, 22, 5)])
	_open_body.process_mode = Node.PROCESS_MODE_DISABLED
	_show()


func _body(node_name: String, rects: Array[Rect2]) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 0
	for r: Rect2 in rects:
		var cs := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = r.size
		cs.shape = box
		cs.position = r.get_center()
		body.add_child(cs)
	add_child(body)
	return body


## Swings both leaves open (or snaps them open with `animate` false).
func open(animate: bool = true) -> void:
	if is_open:
		return
	is_open = true
	_target = FRAMES - 1
	if not animate:
		_frame = float(_target)
		_show()
	_closed.queue_free()
	_open_body.process_mode = Node.PROCESS_MODE_INHERIT
	if animate:
		Fx.burst(get_parent(), global_position + Vector2(0, SPAN / 2.0), {"amount": 8})


func _process(delta: float) -> void:
	var prev: int = int(_frame)
	_frame = move_toward(_frame, float(_target), fps * delta)
	if int(_frame) != prev:
		_show()


func _show() -> void:
	var f: int = clampi(int(_frame), 0, FRAMES - 1)
	var opened: bool = f >= 3
	for row: int in 2:
		var leaf: Sprite2D = _leaves[row]
		leaf.region_rect = Rect2(f * CELL.x, row * CELL.y, CELL.x, CELL.y)
		# Sort each leaf at its lowest point: closed, the north leaf reaches
		# down to the middle of the gateway; open, it lies along its hinge row.
		var hinge := Vector2(0, 0 if row == 0 else SPAN)
		var hinge_cell := Vector2(8, 30 if row == 0 else 54)
		var sort_y: float = hinge.y + (SPAN / 2.0 if row == 0 and not opened else 1.0)
		leaf.position = Vector2(0, sort_y)
		leaf.offset = hinge - hinge_cell - leaf.position
