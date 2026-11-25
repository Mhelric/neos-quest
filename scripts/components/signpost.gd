@tool
class_name Signpost
extends AtlasProp
## A readable wooden sign. Neo presses `interact` in front of it to read
## `lines` in a speech bubble (paused). Shows the [!] inspect icon when Neo
## is close. Uses the yard props atlas `signpost` rect by default.

const PROMPTS: Texture2D = preload("res://assets/ui/hud_prompt_icons_16x16.png")
const SHOW_RANGE: float = 44.0

## What the sign says, one bubble per entry.
@export var lines: PackedStringArray = PackedStringArray()

var _prompt: Sprite2D


static func make_sign(parent: Node, node_name: String, tex: Texture2D, rect: Rect2, pos: Vector2, text: PackedStringArray) -> Signpost:
	var s := Signpost.new()
	s.name = node_name
	s.atlas = tex
	s.region = rect
	s.base_size = Vector2(12, 8)
	s.hit_material = &"wood"
	s.lines = text
	s.position = pos
	parent.add_child(s, true)
	return s


func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():
		return
	_prompt = Sprite2D.new()
	var tex := AtlasTexture.new()
	tex.atlas = PROMPTS
	tex.region = Rect2(48, 0, 16, 16)  # [!] inspect bubble
	_prompt.texture = tex
	_prompt.position = Vector2(0, -region.size.y - 10.0)
	_prompt.z_index = 20
	_prompt.visible = false
	add_child(_prompt)
	set_process(true)  # AtlasProp sleeps by default (foliage only wakes on touch)


func _process(_delta: float) -> void:
	if _prompt == null:
		return
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	var near: bool = player != null and player.global_position.distance_to(global_position) < SHOW_RANGE
	_prompt.visible = near and not Dialogue.is_talking()
	_prompt.position.y = -region.size.y - 10.0 + round(sin(Time.get_ticks_msec() / 250.0))


func interact(_player: Node) -> void:
	if lines.is_empty() or Dialogue.is_talking():
		return
	var talk: Array = []
	for t: String in lines:
		talk.append({"text": t})
	Dialogue.talk(self, talk, "signpost")
