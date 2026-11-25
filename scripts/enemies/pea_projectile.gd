class_name PeaProjectile
extends Area2D
## Seed spat by a Peapod. Flies straight at mid-air `height` (the shadow
## stays on the ground). On Neo's hurtbox it follows the hit conventions:
## PARRIED -> flies back at the shooter `reflect_speed_scale` times faster and
## can hit enemies; BLOCKED/HIT -> pops; IGNORED (rolling) -> passes through.

const SHEET: Texture2D = preload("res://assets/sprites/enemies/pea_projectile_16x16.png")
const MASK_NORMAL: int = 1 | 4      # World + PlayerHurtbox
const MASK_REFLECTED: int = 1 | 32  # World + EnemyHurtbox
const REFLECT_HEIGHT: float = 22.0

@export var speed: float = 130.0
@export var damage: int = 1
@export var reflect_speed_scale: float = 1.8
@export var max_lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
var is_reflected: bool = false
## Node that fired this pea; a parried pea homes back to it.
var shooter: Node2D
## Pixels above the ground the pea flies at (sprite offset; shadow at 0).
var height: float = 20.0

var _life: float = 0.0
var _done: bool = false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var shadow: Sprite2D = $Shadow
@onready var shape: CollisionShape2D = $CollisionShape2D


static func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(frames, &"fly", SHEET, Vector2i(16, 16), 4, 0, 12.0, true)
	SpriteSheetLoader.add_grid_animation(frames, &"reflected", SHEET, Vector2i(16, 16), 4, 1, 12.0, true)
	return frames


static var _frames: SpriteFrames


func _ready() -> void:
	if _frames == null:
		_frames = _build_frames()
	collision_layer = 64  # layer 7: EnemyAttack
	collision_mask = MASK_NORMAL
	monitorable = false
	sprite.sprite_frames = _frames
	sprite.play(&"fly")
	sprite.position = Vector2(0, -height)
	shape.position = Vector2(0, -height)
	shadow.texture = ShadowTexture.get_ellipse(Vector2i(8, 4))
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


## Call after adding to the tree (or before; values are read every frame).
func launch(from_ground: Vector2, dir: Vector2, fly_height: float, by: Node2D) -> void:
	global_position = from_ground
	direction = dir.normalized()
	height = fly_height
	shooter = by
	if is_inside_tree():
		sprite.position = Vector2(0, -height)
		shape.position = Vector2(0, -height)


func _physics_process(delta: float) -> void:
	if _done:
		return
	_life += delta
	if _life >= max_lifetime:
		_pop()
		return
	if is_reflected and is_instance_valid(shooter):
		# Home in on the shooter and drop to its body height so it can't miss.
		height = move_toward(height, REFLECT_HEIGHT, 160.0 * delta)
		sprite.position.y = -height
		shape.position.y = -height
		var to_target: Vector2 = shooter.global_position - global_position
		if to_target.length() < 6.0:
			_hit_reflect_target(shooter)
			return
		direction = direction.slerp(to_target.normalized(), minf(1.0, delta * 8.0)).normalized()
	global_position += direction * speed * delta


func reflect() -> void:
	is_reflected = true
	speed *= reflect_speed_scale
	collision_layer = 8  # layer 4: PlayerWeapon
	collision_mask = MASK_REFLECTED
	_life = 0.0
	if is_instance_valid(shooter):
		direction = global_position.direction_to(shooter.global_position)
	else:
		direction = -direction
	sprite.play(&"reflected")


func _on_area_entered(area: Area2D) -> void:
	if _done:
		return
	if is_reflected:
		var target: Node = area if area.has_method(&"take_reflected_hit") or area.has_method(&"take_hit") else area.get_parent()
		_hit_reflect_target(target)
		return
	var owner_node: Node = area.get_parent()
	if owner_node == null or not owner_node.has_method(&"receive_hit"):
		return
	# Source is where the pea comes from, so the shield-facing check is fair.
	var source: Vector2 = global_position - direction * 24.0
	var result: int = owner_node.call(&"receive_hit", damage, source)
	match result:
		Player.HitResult.PARRIED:
			reflect()
		Player.HitResult.BLOCKED, Player.HitResult.HIT:
			_pop()
		_:
			pass  # IGNORED: rolling / invulnerable, keep flying.


func _hit_reflect_target(target: Node) -> void:
	if target == null or _done:
		return
	if target.has_method(&"take_reflected_hit"):
		target.call(&"take_reflected_hit", damage, global_position - direction * 24.0)
	elif target.has_method(&"take_hit"):
		target.call(&"take_hit", damage, global_position - direction * 24.0)
	else:
		return
	_pop()


func _on_body_entered(_body: Node2D) -> void:
	_pop()


func _pop() -> void:
	if _done:
		return
	_done = true
	set_deferred(&"monitoring", false)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.6, 1.6), 0.08)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.12)
	tween.tween_callback(queue_free)
