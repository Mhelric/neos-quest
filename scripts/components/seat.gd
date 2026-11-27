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
## Neo's z_index while seated: 1 draws him over the furniture; 0 lets
## y-sort decide, so a bench seen from behind (backrest towards the camera)
## covers his legs when he sits just above its origin.
@export var occupant_z: int = 1
## Optional Ari dialogue id played once per area when Neo sits here.
@export var react_talk_id: String = ""
## World offset where Ari perches while Neo is seated here.
@export var ari_perch_offset: Vector2 = Vector2(20, -18)
## Size of the layer-8 interaction area around the furniture.
@export var interact_size: Vector2 = Vector2(36, 32)
@export var interact_offset: Vector2 = Vector2(0, -12)
## How far above Neo's feet the "Hold E: Sleep" prompt floats (64 px Neo: 68, 16 px Neo: 34).
@export var prompt_rise: float = 68.0

var _prompt: SeatPrompt
var _idle_prompt_pos: Vector2 = Vector2.ZERO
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
			_prompt.sleep = true
			_prompt.progress = _occupant.sleep_hold_progress()
			_prompt.position = to_local(_occupant.global_position) + Vector2(0, -prompt_rise)
			_prompt.visible = not Dialogue.is_talking()
		else:
			_prompt.visible = false
		return
	var near_player: bool = false
	for body: Node2D in get_overlapping_bodies():
		if body.is_in_group(&"player"):
			near_player = true
			break
	_prompt.text = "[E] Sit"
	_prompt.sleep = false
	_prompt.progress = 0.0
	_prompt.position = _idle_prompt_pos
	_prompt.visible = near_player and not Dialogue.is_talking()


func interact(player: Player) -> void:
	if player.state == Player.State.SIT or player.state == Player.State.SLEEP:
		return
	player.sit_on(self)


func sit_position() -> Vector2:
	return global_position + sit_offset


func ari_perch_position() -> Vector2:
	return global_position + ari_perch_offset


## Optional part of the furniture drawn over Neo while he sits (the seat edge
## and front legs of a side-view bench), shown only while occupied.
var front_overlay: CanvasItem


func set_occupant(player: Player) -> void:
	_occupant = player
	if front_overlay != null and is_instance_valid(front_overlay):
		front_overlay.visible = player != null
	if player != null:
		sat.emit(player)
	else:
		stood_up.emit(player)


func is_prompt_visible() -> bool:
	return _prompt != null and _prompt.visible


func get_prompt_text() -> String:
	return _prompt.text if _prompt != null else ""


func _setup_prompt() -> void:
	_idle_prompt_pos = Vector2(0, interact_offset.y - interact_size.y * 0.5 - minf(10.0, prompt_rise * 0.15))
	_prompt = SeatPrompt.new()
	_prompt.name = "SeatPrompt"
	_prompt.visible = false
	_prompt.z_index = 20
	_prompt.position = _idle_prompt_pos
	add_child(_prompt)


## The same 16x16 [E] key icon the chest uses (pixel-crisp at any zoom).
## On a bed it adds a little moon and a bar that fills while E is held.
class SeatPrompt extends Node2D:
	const ICONS: Texture2D = preload("res://assets/ui/hud_prompt_icons_16x16.png")
	## What the prompt means (for tests / accessibility); not drawn.
	var text: String = ""
	var sleep: bool = false:
		set(value):
			if sleep != value:
				sleep = value
				queue_redraw()
	var progress: float = 0.0:
		set(value):
			value = clampf(value, 0.0, 1.0)
			if not is_equal_approx(progress, value):
				progress = value
				queue_redraw()
	var _icon: Sprite2D

	func _ready() -> void:
		_icon = Sprite2D.new()
		var tex := AtlasTexture.new()
		tex.atlas = ICONS
		tex.region = Rect2(0, 0, 16, 16)
		_icon.texture = tex
		add_child(_icon)

	func _process(_delta: float) -> void:
		# Same gentle bob as the chest prompt.
		if _icon != null:
			_icon.position = Vector2(-6 if sleep else 0, round(sin(Time.get_ticks_msec() / 250.0)))

	func _draw() -> void:
		if not sleep:
			return
		var ink := Color("#181822")
		var moon := Color("#ffe08a")
		# Crescent moon right of the key: a 7x7 disc minus an offset disc.
		var c := Vector2(8, -4)
		for y: int in range(-3, 4):
			for x: int in range(-3, 4):
				var pt := Vector2(x, y)
				if pt.length() <= 3.2 and (pt - Vector2(1.6, -1.2)).length() > 2.4:
					draw_rect(Rect2(c + pt, Vector2(1, 1)), moon)
		# Hold bar under the key.
		var bar := Rect2(-14, 10, 22, 4)
		draw_rect(bar, ink)
		draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(20, 2)), Color("#3a3550"))
		var w: int = int(round(20.0 * progress))
		if w > 0:
			draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(w, 2)), moon)
