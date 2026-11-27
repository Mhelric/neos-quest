class_name InteriorSideDoor
extends Node2D
## A door in a cutaway side wall (16 px wide wall top with a 32 px gap),
## seen from above: assets/tilesets/interior_16px/door_interior_side_5f.png,
## 5 frames per row (closed, 25, 50, 70, 90 degrees), row 0 swings east,
## row 1 swings west. It opens away from Neo as he walks up and closes behind
## him once he has gone.
##
## The origin is the gap's top-left corner (the hinge end), so place the node
## there. It y-sorts with Neo from that line.

const SHEET: Texture2D = preload("res://assets/tilesets/interior_16px/door_interior_side_5f.png")
const CELL: Vector2i = Vector2i(64, 64)
## Where the gap's top-left sits inside a cell (doors_manifest.json).
const GAP_IN_CELL: Vector2 = Vector2(24, 30)
const FRAMES: int = 5

@export var gap_size: Vector2 = Vector2(16, 32)
## How far either side of the wall the sensor reaches.
@export var reach: float = 26.0
@export var fps: float = 12.0

var is_open: bool = false
var _sprite: AnimatedSprite2D
var _inside: int = 0
var _row: StringName = &"east"


func _ready() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "Sprite"
	_sprite.centered = false
	_sprite.position = -GAP_IN_CELL
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(sf, &"east", SHEET, CELL, FRAMES, 0, fps, false)
	SpriteSheetLoader.add_grid_animation(sf, &"west", SHEET, CELL, FRAMES, 1, fps, false)
	_sprite.sprite_frames = sf
	_sprite.animation = &"east"
	_sprite.frame = 0
	add_child(_sprite)
	var area := Area2D.new()
	area.name = "Sensor"
	area.collision_layer = 0
	area.collision_mask = 2  # Player body
	area.monitorable = false
	var cs := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(gap_size.x + reach * 2.0, gap_size.y + 6.0)
	cs.shape = box
	cs.position = gap_size / 2.0 + Vector2(0, 1)
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_inside += 1
	if is_open:
		return
	is_open = true
	# Swing away from Neo; a door still closing keeps its way round.
	var closing: bool = _sprite.is_playing() or _sprite.frame > 0
	if not closing:
		var from_west: bool = to_local(body.global_position).x < gap_size.x / 2.0
		_row = &"east" if from_west else &"west"
	_sprite.play(_row)


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_inside = maxi(_inside - 1, 0)
	if _inside == 0 and is_open:
		is_open = false
		_sprite.play_backwards(_row)
