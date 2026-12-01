class_name CanopyTree
extends Node2D
## A single tree split in two (reboot plan 14.2): the trunk y-sorts in the
## world, the swaying crown draws on the canopy layer above Neo. The crown
## fades to 60 % while Neo is under it. The origin is the trunk's foot.

const DIR: String = "res://assets/tilesets/overworld_16px/"
const SPECS: Dictionary = {
	"oak": {"cell": Vector2i(32, 40), "pivot": Vector2(16, 36), "base": Vector2(10, 6)},
	"pine": {"cell": Vector2i(24, 40), "pivot": Vector2(12, 37), "base": Vector2(8, 5)},
}
const FADE_ALPHA: float = 0.6
const CANOPY_Z: int = 5

@export_enum("oak", "pine") var kind: String = "oak"

var crown: AnimatedSprite2D


func _ready() -> void:
	var spec: Dictionary = SPECS[kind]
	var cell: Vector2i = spec["cell"]
	var pivot: Vector2 = spec["pivot"]
	var trunk := Sprite2D.new()
	trunk.name = "Trunk"
	trunk.texture = load(DIR + kind + "_trunk_v2.png") as Texture2D
	trunk.centered = false
	trunk.offset = -pivot
	add_child(trunk)
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = spec["base"]
	shape.shape = box
	shape.position = Vector2(0, -box.size.y / 2.0 + 1.0)
	body.add_child(shape)
	add_child(body)
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(sf, &"sway", load(DIR + kind + "_crown_v2_4f.png") as Texture2D,
			cell, 4, 0, 3.0, true)
	crown = AnimatedSprite2D.new()
	crown.name = "Crown"
	crown.sprite_frames = sf
	crown.centered = false
	crown.offset = -pivot
	crown.z_as_relative = false
	crown.z_index = CANOPY_Z
	add_child(crown)
	crown.play(&"sway")


func _process(delta: float) -> void:
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	var alpha: float = FADE_ALPHA if player != null and is_under(player.global_position) else 1.0
	crown.modulate.a = move_toward(crown.modulate.a, alpha, delta * 4.0)


## True when feet at `pos` are behind the tree and Neo's body overlaps the crown.
func is_under(pos: Vector2) -> bool:
	var spec: Dictionary = SPECS[kind]
	var rect := Rect2(global_position - (spec["pivot"] as Vector2), Vector2(spec["cell"]))
	return pos.y < global_position.y and rect.grow(-3.0).has_point(pos + Vector2(0, -10))
