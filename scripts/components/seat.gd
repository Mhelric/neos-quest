class_name Seat
extends Area2D
## Interactable stool, chair or bed (layer 8). Pressing `interact` sits Neo
## down; any movement stands him up. On a BED, holding `interact` (~0.6 s)
## while seated fades out, heals Neo to full, emits `slept` (for future save
## and day/night morning clock hooks), and fades back in.

signal sat(player: Player)
signal stood_up(player: Player)
signal slept(player: Player)

enum Kind { CHAIR, BED }

@export var kind: Kind = Kind.CHAIR
## Offset from this node's position to where Neo's feet sit.
@export var sit_offset: Vector2 = Vector2(0, -10)
## Cardinal direction Neo faces while seated.
@export var sit_facing: Vector2 = Vector2.DOWN
## Optional Ari dialogue id played once per area when Neo sits here.
@export var react_talk_id: String = ""
## World offset where Ari perches while Neo is seated here.
@export var ari_perch_offset: Vector2 = Vector2(20, -18)
## Size of the layer-8 interaction area around the furniture.
@export var interact_size: Vector2 = Vector2(36, 32)
@export var interact_offset: Vector2 = Vector2(0, -12)

var _prompt: Label
var _occupant: Player


static func make(parent: Node, node_name: String, pos: Vector2, seat_kind: Kind,
		offset: Vector2, facing: Vector2, area_size: Vector2, area_offset: Vector2,
		talk_id: String = "", perch: Vector2 = Vector2(20, -18)) -> Seat:
	var s := Seat.new()
	s.name = node_name
	s.position = pos
	s.kind = seat_kind
	s.sit_offset = offset
	s.sit_facing = facing
	s.interact_size = area_size
	s.interact_offset = area_offset
	s.react_talk_id = talk_id
	s.ari_perch_offset = perch
	parent.add_child(s, true)
	return s


func _ready() -> void:
	collision_layer = 128  # Layer 8: Interactables
	collision_mask = 2     # Layer 2: Player body (for nearby prompt)
	monitoring = true
	monitorable = true
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = interact_size
	cs.shape = rect
	cs.position = interact_offset
	add_child(cs)
	_setup_prompt()


func _process(_delta: float) -> void:
	if _prompt == null:
		return
	if _occupant != null and is_instance_valid(_occupant):
		if kind == Kind.BED and _occupant.state == Player.State.SIT:
			_prompt.text = "Hold E: Sleep"
			_prompt.visible = true
		else:
			_prompt.visible = false
		return
	var near_player: bool = false
	for body: Node2D in get_overlapping_bodies():
		if body.is_in_group(&"player"):
			near_player = true
			break
	if near_player and not Dialogue.is_talking():
		_prompt.text = "[E] Sit"
		_prompt.visible = true
	else:
		_prompt.visible = false


func interact(player: Player) -> void:
	if player.state == Player.State.SIT or player.state == Player.State.SLEEP:
		return
	player.sit_on(self)


func sit_position() -> Vector2:
	return global_position + sit_offset


func ari_perch_position() -> Vector2:
	return global_position + ari_perch_offset


func set_occupant(player: Player) -> void:
	_occupant = player
	if player != null:
		sat.emit(player)
	else:
		stood_up.emit(player)


func is_prompt_visible() -> bool:
	return _prompt != null and _prompt.visible


func get_prompt_text() -> String:
	return _prompt.text if _prompt != null else ""


func _setup_prompt() -> void:
	_prompt = Label.new()
	_prompt.name = "SeatPrompt"
	_prompt.visible = false
	_prompt.z_index = 20
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override(&"font_size", 7)
	_prompt.add_theme_color_override(&"font_color", Color("#fff6d6"))
	_prompt.add_theme_color_override(&"font_outline_color", Color("#181822"))
	_prompt.add_theme_constant_override(&"outline_size", 2)
	_prompt.position = Vector2(-36, interact_offset.y - interact_size.y * 0.5 - 20.0)
	_prompt.size = Vector2(72, 12)
	add_child(_prompt)
