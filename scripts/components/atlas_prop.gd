@tool
class_name AtlasProp
extends StaticBody2D
## A furniture/decoration prop cut from an atlas PNG (rects are listed in
## docs/phase1_assets_manifest.md). The node's origin is the prop's FOOT
## (bottom-centre), so props Y-sort correctly against Neo. Move them freely
## in the editor; the sprite and the collision box rebuild themselves.

@export var atlas: Texture2D:
	set(value):
		atlas = value
		_rebuild()
@export var region: Rect2 = Rect2(0, 0, 32, 32):
	set(value):
		region = value
		_rebuild()
## Collision box at the prop's base (width, height). Zero size = walk-through.
@export var base_size: Vector2 = Vector2(24, 10):
	set(value):
		base_size = value
		_rebuild()
## Raise the box above the foot, e.g. for a bed whose base is its whole body.
@export var base_offset_y: float = 0.0:
	set(value):
		base_offset_y = value
		_rebuild()
## Draw under everything else (rugs, doormats).
@export var flat_on_floor: bool = false:
	set(value):
		flat_on_floor = value
		_rebuild()

var _sprite: Sprite2D
var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite"
		add_child(_sprite, false, Node.INTERNAL_MODE_FRONT)
	if _shape == null:
		_shape = CollisionShape2D.new()
		_shape.name = "Base"
		add_child(_shape, false, Node.INTERNAL_MODE_FRONT)
	var tex := AtlasTexture.new()
	tex.atlas = atlas
	tex.region = region
	_sprite.texture = tex
	_sprite.centered = false
	_sprite.offset = Vector2(-region.size.x / 2.0, -region.size.y)
	z_index = -5 if flat_on_floor else 0
	var solid: bool = base_size.x > 0.0 and base_size.y > 0.0 and not flat_on_floor
	_shape.disabled = not solid
	if solid:
		var box := RectangleShape2D.new()
		box.size = base_size
		_shape.shape = box
		_shape.position = Vector2(0, -base_size.y / 2.0 - base_offset_y)
