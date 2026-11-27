class_name BuildingDoor
extends Node2D
## A house door that swings open when Neo walks up and closes when he
## leaves (assets/tilesets/buildings_16px/arthurs_house_door_16px.png:
## 5 frames per row, row 0 opens inward, row 1 outward). The origin is the
## top-left of the door cell, so place it at the house's `door_sprite_offset`.
## The scene change itself is a separate DoorTrigger in the doorway.

@export var sheet: Texture2D = preload("res://assets/tilesets/buildings_16px/arthurs_house_door_16px.png")
@export var cell: Vector2i = Vector2i(28, 36)
@export var frames: int = 5
@export var row: int = 0
@export var fps: float = 12.0
## Sensor in front of the door (local rect) that opens it.
@export var sensor_rect: Rect2 = Rect2(0, 22, 28, 30)

var is_open: bool = false
var _sprite: AnimatedSprite2D
var _inside: int = 0


func _ready() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "Sprite"
	_sprite.centered = false
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(sf, &"open", sheet, cell, frames, row, fps, false)
	_sprite.sprite_frames = sf
	_sprite.animation = &"open"
	_sprite.frame = 0
	add_child(_sprite)
	var area := Area2D.new()
	area.name = "Sensor"
	area.collision_layer = 0
	area.collision_mask = 2  # Player body
	area.monitorable = false
	var cs := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = sensor_rect.size
	cs.shape = box
	cs.position = sensor_rect.get_center()
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_inside += 1
	if not is_open:
		is_open = true
		_sprite.play(&"open")


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_inside = maxi(_inside - 1, 0)
	if _inside == 0 and is_open:
		is_open = false
		_sprite.play_backwards(&"open")
