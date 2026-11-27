class_name ArthurNPC
extends StaticBody2D
## Arthur, Neo's blacksmith father, at his anvil (16 px build). He loops the
## forge-hammer swing facing `work_facing`; on the strike frame sparks fly
## off the anvil and the forge light pulses. Press `interact` next to him:
## he stops, turns to Neo with a little speech bubble, then goes back to work.
## (Real lines arrive with the 16 px dialogue box in R2.)
##
## The origin is his feet. Body on layer 1 so Neo walks around him; the
## InteractArea child is on layer 8.

signal struck

@export_file("*.json") var animations_path: String = "res://data/arthur_r0_animations.json"
@export var cell_size: Vector2 = Vector2(32, 32)
@export var pivot_foot: Vector2 = Vector2(16, 30)
## Direction he works in (the anvil sits this way).
@export var work_facing: Vector2 = Vector2.RIGHT
## Hammer frame that lands on the anvil.
@export var strike_frame: int = 3
## Where the hammer hits, from his feet while facing right (mirrored for left).
@export var spark_offset: Vector2 = Vector2(17, -12)
## Seconds he stays turned toward Neo after a chat.
@export var talk_time: float = 2.4
## Optional light that flares on every strike (the forge glow).
@export var strike_light: NodePath

var is_talking: bool = false
var _facing: Vector2 = Vector2.RIGHT
var _talk_left: float = 0.0
var _light: PointLight2D
var _light_base: float = 0.0

var bubble: SpeechBubble

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group(&"npc")
	sprite.sprite_frames = SpriteSheetLoader.build_directional(animations_path)
	sprite.centered = true
	sprite.offset = cell_size / 2.0 - pivot_foot
	sprite.frame_changed.connect(_on_frame_changed)
	_light = get_node_or_null(strike_light) as PointLight2D
	if _light != null:
		_light_base = _light.energy
	bubble = SpeechBubble.new()
	bubble.name = "SpeechBubble"
	bubble.visible = false
	add_child(bubble)
	_work()


func _process(delta: float) -> void:
	if not is_talking:
		return
	_talk_left -= delta
	if _talk_left <= 0.0:
		is_talking = false
		bubble.visible = false
		_work()


func interact(player: Node) -> void:
	if not player is Node2D:
		return
	is_talking = true
	_talk_left = talk_time
	var to_neo: Vector2 = (player as Node2D).global_position - global_position
	_set_facing(to_neo)
	_play(&"idle")
	bubble.visible = true


## Current animation base name (idle / walk / hammer), for tests.
func current_action() -> String:
	return String(sprite.animation).rsplit("_", true, 1)[0]


func _work() -> void:
	_set_facing(work_facing)
	_play(&"hammer")


func _set_facing(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	if absf(dir.x) >= absf(dir.y):
		_facing = Vector2(signf(dir.x), 0.0)
	else:
		_facing = Vector2(0.0, signf(dir.y))


func _play(base: StringName) -> void:
	var dir: String = "right" if _facing.x != 0.0 else ("up" if _facing.y < 0.0 else "down")
	sprite.flip_h = _facing.x < 0.0
	sprite.play(StringName("%s_%s" % [base, dir]))


func _on_frame_changed() -> void:
	if is_talking or current_action() != "hammer" or sprite.frame != strike_frame:
		return
	var off: Vector2 = spark_offset
	if _facing.x < 0.0:
		off.x = -off.x
	Fx.burst(get_parent(), global_position + off, {
		"colors": [Color("#ffe08a"), Color("#ffb347"), Color("#fff6d0")],
		"amount": 7,
		"speed": Vector2(25, 60),
		"direction": Vector2(0.4 * signf(off.x), -1.0),
		"spread": 70.0,
		"gravity": 140.0,
		"lifetime": 0.35,
		"size": Vector2(1, 1),
	})
	if _light != null:
		var tween: Tween = _light.create_tween()
		_light.energy = _light_base + 0.35
		tween.tween_property(_light, "energy", _light_base, 0.18)
	struck.emit()


## Tiny pixel speech bubble ("...") over Arthur's head.
class SpeechBubble extends Node2D:
	func _ready() -> void:
		z_index = 20

	func _process(_delta: float) -> void:
		if visible:
			position.y = -38.0 + round(sin(Time.get_ticks_msec() / 220.0) * 0.6)

	func _draw() -> void:
		var ink := Color("#1b1926")
		var paper := Color("#fdf6e3")
		# 13x9 bubble with a 1 px outline and a little tail.
		draw_rect(Rect2(-7, -5, 15, 9), ink)
		draw_rect(Rect2(-6, -4, 13, 7), paper)
		draw_rect(Rect2(-6, -6, 13, 1), ink)
		draw_rect(Rect2(-6, 4, 13, 1), ink)
		draw_rect(Rect2(-1, 4, 3, 1), paper)
		draw_rect(Rect2(0, 5, 2, 1), ink)
		draw_rect(Rect2(-1, 5, 1, 1), ink)
		draw_rect(Rect2(0, 6, 1, 1), ink)
		for i: int in 3:
			draw_rect(Rect2(-4 + i * 4, 0, 2, 2), ink)
