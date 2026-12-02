class_name FenceGate
extends StaticBody2D
## A two-leaf picket gate, two tiles wide
## (assets/tilesets/overworld_16px/anim_garden_gate_double_5f.png: 40x48
## cells, 5 frames closed -> open; row 0 swings the leaves north, row 1
## south). As Neo walks up the leaves swing apart, away from him, and they
## close again behind him. Closed, it blocks like the fence; open, only the
## swung leaves block. The origin is the gate's foot line, centred on the gap
## (cell (20, 32)), so it Y-sorts with Neo like the fence posts.

const SHEET: Texture2D = preload("res://assets/tilesets/overworld_16px/anim_garden_gate_double_5f.png")
const CELL: Vector2i = Vector2i(40, 48)
const FRAMES: int = 5

## The art sheet (the map maker passes the v3 one).
@export var sheet: Texture2D = SHEET
@export var reach: float = 22.0
@export var fps: float = 14.0

var is_open: bool = false
var _sprite: Sprite2D
var _closed: CollisionShape2D
var _leaves: Array[CollisionShape2D] = []
var _inside: int = 0
## 0: leaves swing north, 1: south.
var _row: int = 0
var _frame: float = 0.0
var _target: int = 0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	add_to_group(&"fence")
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = sheet
	_sprite.centered = false
	_sprite.offset = Vector2(-20, -32)
	_sprite.region_enabled = true
	add_child(_sprite)
	_closed = _box(Vector2(32, 6), Vector2(0, -3))
	for x: float in [-15.0, 15.0]:
		var leaf: CollisionShape2D = _box(Vector2(4, 14), Vector2(x, -10))
		leaf.disabled = true
		_leaves.append(leaf)
	var area := Area2D.new()
	area.name = "Sensor"
	area.collision_layer = 0
	area.collision_mask = 2  # Player body
	area.monitorable = false
	var cs := CollisionShape2D.new()
	var sensor := RectangleShape2D.new()
	sensor.size = Vector2(28, reach * 2.0)
	cs.shape = sensor
	cs.position = Vector2(0, -3)
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	HitSurface.make(self, Rect2(-16, -14, 32, 14), &"wood", _sprite)
	_show()


func _box(size: Vector2, pos: Vector2) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = size
	cs.shape = box
	cs.position = pos
	add_child(cs)
	return cs


func _process(delta: float) -> void:
	var prev: int = int(_frame)
	_frame = move_toward(_frame, float(_target), fps * delta)
	if int(_frame) != prev:
		_show()


func _show() -> void:
	var f: int = clampi(int(_frame), 0, FRAMES - 1)
	_sprite.region_rect = Rect2(f * CELL.x, _row * CELL.y, CELL.x, CELL.y)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_inside += 1
	if is_open:
		return
	is_open = true
	if int(_frame) == 0:
		_row = 1 if body.global_position.y < global_position.y - 3.0 else 0
	_target = FRAMES - 1
	_closed.set_deferred(&"disabled", true)
	for leaf: CollisionShape2D in _leaves:
		leaf.position.y = 10.0 if _row == 1 else -10.0
		leaf.set_deferred(&"disabled", false)


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_inside = maxi(_inside - 1, 0)
	if _inside == 0 and is_open:
		is_open = false
		_target = 0
		_closed.set_deferred(&"disabled", false)
		for leaf: CollisionShape2D in _leaves:
			leaf.set_deferred(&"disabled", true)
