class_name InteriorSideDoor
extends Node2D
## A door in a cutaway side wall (16 px wide wall top with a 32 px gap),
## seen from above: assets/tilesets/interior_16px/door_interior_side_5f.png,
## 5 frames per row (closed, 25, 50, 70, 90 degrees), row 0 swings east,
## row 1 swings west. It opens away from Neo as he walks up and closes behind
## him once he has gone.
##
## The origin is the gap's top-left corner, so place the node there. The two
## half-leaves are drawn as separate sprites that y-sort on their own hinge
## line (the top leaf behind Neo, the bottom leaf in front of his feet), and
## once open each leaf is solid where it rests against the wall, so Neo walks
## between them instead of over them.

const SHEET: Texture2D = preload("res://assets/tilesets/interior_16px/door_interior_side_5f.png")
const CELL: Vector2i = Vector2i(64, 64)
## Where the gap's top-left sits inside a cell (doors_manifest.json).
const GAP_IN_CELL: Vector2 = Vector2(24, 30)
const FRAMES: int = 5
## Cell row where the top leaf's picture ends and the bottom leaf's begins.
const SPLIT_Y: int = 46
## Hinge x inside the gap and leaf length (doors_manifest.json: hinges, leaf).
const HINGE_X: float = 8.0
const LEAF_LEN: float = 15.0

@export var gap_size: Vector2 = Vector2(16, 32)
## How far either side of the wall the sensor reaches.
@export var reach: float = 26.0
@export var fps: float = 12.0

var is_open: bool = false
var _top: Sprite2D
var _bottom: Sprite2D
var _bottom_pivot: Node2D
var _blocker: StaticBody2D
var _inside: int = 0
var _row: int = 0  # 0 = east, 1 = west
var _frame: float = 0.0
var _target: float = 0.0


func _ready() -> void:
	y_sort_enabled = true
	_top = _leaf_sprite(Rect2(0, 0, CELL.x, SPLIT_Y))
	_top.name = "TopLeaf"
	_top.offset = -GAP_IN_CELL
	add_child(_top)
	# The bottom leaf sorts on the gap's bottom line.
	_bottom_pivot = Node2D.new()
	_bottom_pivot.name = "BottomLeaf"
	_bottom_pivot.position = Vector2(0, gap_size.y)
	add_child(_bottom_pivot)
	_bottom = _leaf_sprite(Rect2(0, SPLIT_Y, CELL.x, CELL.y - SPLIT_Y))
	_bottom.offset = -GAP_IN_CELL + Vector2(0, SPLIT_Y - gap_size.y)
	_bottom_pivot.add_child(_bottom)
	_apply_frame()

	_blocker = StaticBody2D.new()
	_blocker.name = "OpenLeaves"
	_blocker.collision_layer = 1
	_blocker.collision_mask = 0
	for y: float in [1.0, gap_size.y - 2.0]:
		var cs := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(LEAF_LEN, 5)
		cs.shape = box
		cs.position = Vector2(HINGE_X + LEAF_LEN / 2.0, y)
		cs.disabled = true
		_blocker.add_child(cs)
	add_child(_blocker)

	var area := Area2D.new()
	area.name = "Sensor"
	area.collision_layer = 0
	area.collision_mask = 2  # Player body
	area.monitorable = false
	var cs2 := CollisionShape2D.new()
	var box2 := RectangleShape2D.new()
	box2.size = Vector2(gap_size.x + reach * 2.0, gap_size.y + 6.0)
	cs2.shape = box2
	cs2.position = gap_size / 2.0 + Vector2(0, 1)
	area.add_child(cs2)
	add_child(area)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)


func _leaf_sprite(part: Rect2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = SHEET
	s.centered = false
	s.region_enabled = true
	s.set_meta(&"part", part)
	return s


func _process(delta: float) -> void:
	if not is_equal_approx(_frame, _target):
		_frame = move_toward(_frame, _target, fps * delta)
		_apply_frame()


func _apply_frame() -> void:
	var f: int = clampi(int(_frame + 0.001), 0, FRAMES - 1)
	for s: Sprite2D in [_top, _bottom]:
		var part: Rect2 = s.get_meta(&"part")
		s.region_rect = Rect2(f * CELL.x + part.position.x, _row * CELL.y + part.position.y, part.size.x, part.size.y)
	# Solid only while the leaves rest open against the wall.
	var solid: bool = f >= FRAMES - 2
	if _blocker != null:
		for cs: CollisionShape2D in _blocker.get_children():
			cs.set_deferred(&"disabled", not solid)
			cs.position.x = (HINGE_X + LEAF_LEN / 2.0) if _row == 0 else (HINGE_X - LEAF_LEN / 2.0)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_inside += 1
	if is_open:
		return
	is_open = true
	# Swing away from Neo; a door still closing keeps its way round.
	if _frame <= 0.0:
		var from_west: bool = to_local(body.global_position).x < gap_size.x / 2.0
		_row = 0 if from_west else 1
	_target = FRAMES - 1


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_inside = maxi(_inside - 1, 0)
	if _inside == 0 and is_open:
		is_open = false
		_target = 0.0
