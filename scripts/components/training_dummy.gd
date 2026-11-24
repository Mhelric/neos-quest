class_name TrainingDummy
extends StaticBody2D
## Arthur's slashable practice dummy. Wobbles and flashes when hit; never breaks.

signal hit_taken(damage: int, total_hits: int)

@export var wobble_degrees: float = 12.0

var total_hits: int = 0

@onready var sprite: Sprite2D = $Sprite2D

var _tween: Tween


func take_hit(damage: int, source_position: Vector2) -> void:
	total_hits += 1
	hit_taken.emit(damage, total_hits)
	var side: float = signf(global_position.x - source_position.x)
	if side == 0.0:
		side = 1.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	sprite.rotation = 0.0
	sprite.self_modulate = Color(2.0, 2.0, 2.0)
	_tween = create_tween()
	_tween.tween_property(sprite, "rotation_degrees", wobble_degrees * side, 0.06)
	_tween.parallel().tween_property(sprite, "self_modulate", Color.WHITE, 0.15)
	_tween.tween_property(sprite, "rotation_degrees", -wobble_degrees * 0.5 * side, 0.1)
	_tween.tween_property(sprite, "rotation_degrees", 0.0, 0.12)
