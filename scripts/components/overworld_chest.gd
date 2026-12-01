class_name OverworldChest
extends StaticBody2D
## A field treasure chest (assets/tilesets/overworld_16px/anim_chest_open_4f.png,
## 4 frames 20x20, closed -> open) with a bobbing arrow over it until it's
## opened (anim_indicator_arrow_down_4f.png). Interact opens it and pays out
## `sols`; `flag` keeps it open for good (GameState). The origin is its foot.

signal opened

const SHEET: Texture2D = preload("res://assets/tilesets/overworld_16px/anim_chest_open_4f.png")
const ARROW: Texture2D = preload("res://assets/tilesets/overworld_16px/anim_indicator_arrow_down_4f.png")

@export var flag: StringName = &""
@export var sols: int = 20

var is_open: bool = false
var _sprite: AnimatedSprite2D
var _arrow: AnimatedSprite2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(16, 8)
	shape.shape = box
	shape.position = Vector2(0, -4)
	add_child(shape)
	# Neo's interact sensor looks for areas on layer 8 (Interactables).
	var area := Area2D.new()
	area.name = "InteractZone"
	area.collision_layer = 128
	area.collision_mask = 0
	area.monitoring = false
	var zone := CollisionShape2D.new()
	var zone_box := RectangleShape2D.new()
	zone_box.size = Vector2(20, 16)
	zone.shape = zone_box
	zone.position = Vector2(0, -6)
	area.add_child(zone)
	add_child(area)
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "Sprite"
	_sprite.centered = false
	_sprite.offset = Vector2(-10, -19)
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	# At 10 fps the durations are 80, 60, 60 and 140 ms.
	SpriteSheetLoader.add_grid_animation(sf, &"open", SHEET, Vector2i(20, 20), 4, 0, 10.0, false,
			[], [0.8, 0.6, 0.6, 1.4])
	_sprite.sprite_frames = sf
	_sprite.animation = &"open"
	add_child(_sprite)
	_arrow = AnimatedSprite2D.new()
	_arrow.name = "Arrow"
	_arrow.centered = false
	_arrow.offset = Vector2(-8, -13)
	_arrow.position = Vector2(0, -22)
	_arrow.z_index = 2
	var af := SpriteFrames.new()
	af.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(af, &"bob", ARROW, Vector2i(16, 16), 4, 0, 6.0, true)
	_arrow.sprite_frames = af
	_arrow.play(&"bob")
	add_child(_arrow)
	if flag != &"" and GameState.has_flag(flag):
		is_open = true
		_sprite.frame = 3
		_arrow.visible = false
	else:
		_sprite.frame = 0


func interact(_player: Node) -> void:
	if is_open:
		return
	is_open = true
	_arrow.visible = false
	_sprite.play(&"open")
	if flag != &"":
		GameState.set_flag(flag)
	Fx.burst(get_parent(), global_position + Vector2(0, -12), {"colors": [Color("#ffd75e"), Color("#fff4c2")], "amount": 14, "speed": Vector2(20, 45)})
	if sols > 0:
		Pickup.spawn(get_parent(), global_position + Vector2(0, 10), &"sol", sols)
	opened.emit()
