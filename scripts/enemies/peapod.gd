class_name Peapod
extends CharacterBody2D
## Corrupted seed-spitter (Phase 1, step 4). Scuttles on four vine legs to
## keep mid-range distance from Neo, plants its feet (WINDUP, the puffed
## cheeks are the parry cue) and spits a PeaProjectile. Peas only fly in
## straight lines (up/down/left/right), so it first lines itself up with Neo's
## row or column. A parried pea stuns it; stunned Peapods take double sword
## damage. On death it breaks apart into pixels (PixelDissolve).
##
## Animations come from `data/peapod_animations.json`; tune behaviour with
## the exports below.

signal defeated
signal stunned

enum State { IDLE, WANDER, SCUTTLE, WINDUP, SPIT, STUNNED, HURT, DEAD }

const ANIMATIONS_PATH: String = "res://data/peapod_animations.json"
const PEA_SCENE: PackedScene = preload("res://scenes/enemies/pea_projectile.tscn")

@export_group("Health")
@export var max_health: int = 4
@export var stunned_damage_scale: int = 2
@export var hurt_time: float = 0.22
@export var hurt_knockback: float = 170.0

@export_group("Movement")
@export var scuttle_speed: float = 62.0
@export var wander_speed: float = 28.0
@export var aggro_range: float = 190.0
## Neo further than this (after aggro) makes it calm down and wander.
@export var leash_range: float = 280.0
@export var preferred_min: float = 80.0
@export var preferred_max: float = 130.0
@export var home_radius: float = 90.0

@export_group("Spit")
@export var spit_cooldown: float = 1.9
@export var first_spit_delay: float = 0.9
## How long the puffed-cheek frame is held before firing (parry cue).
@export var windup_hold: float = 0.5
@export var pea_damage: int = 1
@export var pea_speed: float = 115.0
## Max time it stays planted after spitting while its pea is still flying.
@export var watch_pea_time: float = 2.2
## How close (px) to Neo's row/column it must be before it spits.
@export var align_tolerance: float = 5.0
## Gives up lining up after this long and tries again a bit later.
@export var align_give_up: float = 2.5

@export_group("Stun & contact")
@export var stun_time: float = 2.6
@export var contact_damage: int = 1
@export var death_time: float = 0.8

var state: State = State.IDLE
var health: int = 0
var facing: Vector2 = Vector2.DOWN

var _target: Node2D
var _home: Vector2
var _state_time: float = 0.0
var _spit_timer: float = 0.0
var _hold_left: float = 0.0
var _wander_dir: Vector2 = Vector2.ZERO
var _strafe_sign: float = 1.0
var _strafe_time: float = 0.0
var _fired: bool = false
var _align_time: float = 0.0
var _shot_dir: Vector2 = Vector2.DOWN
var _pea: PeaProjectile
var _spit_done: bool = false
var _muzzle: Dictionary = {}
var _flash_tween: Tween

@onready var body_sprite: AnimatedSprite2D = $BodySprite
@onready var shadow_sprite: Sprite2D = $ShadowSprite
@onready var hurtbox: Area2D = $Hurtbox
@onready var contact_hitbox: Area2D = $ContactHitbox
@onready var feet_collision: CollisionShape2D = $FeetCollision


func _ready() -> void:
	health = max_health
	_home = global_position
	body_sprite.sprite_frames = SpriteSheetLoader.build_directional(ANIMATIONS_PATH)
	body_sprite.frame_changed.connect(_on_frame_changed)
	body_sprite.animation_finished.connect(_on_animation_finished)
	var config: Dictionary = SpriteSheetLoader.load_json(ANIMATIONS_PATH)
	_muzzle = config.get("muzzle", {})
	shadow_sprite.texture = ShadowTexture.get_ellipse(Vector2i(30, 8))
	shadow_sprite.position = Vector2(0, -2)
	_strafe_sign = 1.0 if randf() < 0.5 else -1.0
	_change_state(State.IDLE)


func _physics_process(delta: float) -> void:
	_state_time += delta
	_spit_timer = maxf(0.0, _spit_timer - delta)
	if _target == null or not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group(&"player") as Node2D

	match state:
		State.IDLE:
			_tick_idle()
		State.WANDER:
			_tick_wander()
		State.SCUTTLE:
			_tick_scuttle(delta)
		State.WINDUP:
			_tick_windup(delta)
		State.SPIT:
			velocity = Vector2.ZERO
			# Stays planted watching its pea, so a parried pea can come back.
			if _spit_done and not _watching_pea():
				_change_state(State.SCUTTLE)
		State.STUNNED:
			velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
			if _state_time >= stun_time:
				_change_state(State.SCUTTLE)
		State.HURT:
			velocity = velocity.move_toward(Vector2.ZERO, 900.0 * delta)
			if _state_time >= hurt_time:
				_change_state(State.SCUTTLE)
		State.DEAD:
			velocity = Vector2.ZERO
			return

	move_and_slide()
	_check_contact()


# ------------------------------------------------------------------ states

func _tick_idle() -> void:
	velocity = Vector2.ZERO
	if _sees_target():
		_change_state(State.SCUTTLE)
	elif _state_time >= 1.6:
		var away: Vector2 = _home - global_position
		if away.length() > home_radius * 0.6:
			_wander_dir = away.normalized()
		else:
			_wander_dir = Vector2.from_angle(randf() * TAU)
		_change_state(State.WANDER)


func _tick_wander() -> void:
	velocity = _wander_dir * wander_speed
	_set_facing(_wander_dir)
	if _sees_target():
		_change_state(State.SCUTTLE)
	elif _state_time >= 0.9 or get_slide_collision_count() > 0:
		_change_state(State.IDLE)


func _tick_scuttle(delta: float) -> void:
	if _target == null:
		_change_state(State.IDLE)
		return
	var to_target: Vector2 = _target.global_position - global_position
	var dist: float = to_target.length()
	if dist > leash_range or _target_is_dead():
		_change_state(State.IDLE)
		return
	var dir: Vector2 = to_target / maxf(dist, 0.001)
	_set_facing(dir)

	_strafe_time -= delta
	if _strafe_time <= 0.0 or get_slide_collision_count() > 0:
		_strafe_sign = -_strafe_sign
		_strafe_time = randf_range(0.8, 1.6)
	var strafe: Vector2 = dir.orthogonal() * _strafe_sign
	var move: Vector2
	if dist < preferred_min:
		move = -dir + strafe * 0.35       # back off
	elif dist > preferred_max:
		move = dir + strafe * 0.25        # close in
	else:
		move = strafe                     # circle at mid-range
	velocity = move.normalized() * scuttle_speed
	body_sprite.speed_scale = 1.0

	if _spit_timer <= 0.0 and dist <= preferred_max * 1.4:
		_line_up(to_target, delta)
	else:
		_align_time = 0.0


## Moves sideways onto Neo's row or column, then spits straight along it.
func _line_up(to_target: Vector2, delta: float) -> void:
	var horizontal: bool = absf(to_target.x) >= absf(to_target.y)
	var along: float = absf(to_target.x) if horizontal else absf(to_target.y)
	var offset: float = to_target.y if horizontal else to_target.x
	var axis: Vector2 = Vector2(signf(to_target.x), 0) if horizontal else Vector2(0, signf(to_target.y))
	if absf(offset) <= align_tolerance and along >= preferred_min * 0.5:
		_shot_dir = axis
		_align_time = 0.0
		_change_state(State.WINDUP)
		return
	_align_time += delta
	if _align_time >= align_give_up:
		_align_time = 0.0
		_spit_timer = 0.6
		return
	var side: Vector2 = Vector2(0, signf(offset)) if horizontal else Vector2(signf(offset), 0)
	var side_speed: float = minf(scuttle_speed, absf(offset) * 10.0)
	var keep: Vector2 = Vector2.ZERO
	if along < preferred_min * 0.8:
		keep = -axis * scuttle_speed * 0.5
	velocity = side * side_speed + keep
	_set_facing(axis, false)


func _tick_windup(delta: float) -> void:
	velocity = Vector2.ZERO
	# Spit frames 0 (inhale) and 1 (peak puff); hold frame 1 as the parry cue.
	if body_sprite.frame >= 1:
		if _hold_left == windup_hold:
			body_sprite.pause()
		_hold_left -= delta
		if _hold_left <= 0.0:
			_change_state(State.SPIT)


func _change_state(next: State) -> void:
	var previous: State = state
	state = next
	_state_time = 0.0
	body_sprite.speed_scale = 1.0
	contact_hitbox.set_deferred(&"monitoring", next != State.STUNNED and next != State.DEAD)
	match next:
		State.IDLE:
			_play(&"idle")
		State.WANDER:
			_play(&"scuttle")
		State.SCUTTLE:
			if previous == State.IDLE or previous == State.WANDER:
				_spit_timer = maxf(_spit_timer, first_spit_delay)
			_play(&"scuttle")
		State.WINDUP:
			facing = _shot_dir
			_hold_left = windup_hold
			_fired = false
			_play(&"spit", true)
		State.SPIT:
			_spit_done = false
			body_sprite.play()
		State.STUNNED:
			_play(&"stunned", true)
		State.HURT:
			_play(&"idle")
		State.DEAD:
			_die()


# ------------------------------------------------------------------ combat

## Neo's sword (layer 6 hurtbox). Double damage while stunned.
func take_hit(damage: int, source_position: Vector2) -> void:
	if state == State.DEAD:
		return
	var was_stunned: bool = state == State.STUNNED
	var amount: int = damage * (stunned_damage_scale if was_stunned else 1)
	health -= amount
	_flash()
	if health <= 0:
		_change_state(State.DEAD)
		return
	velocity = source_position.direction_to(global_position) * hurt_knockback
	if was_stunned:
		return  # stay dizzy; the knockback still applies
	_spit_timer = maxf(_spit_timer, 0.8)
	_change_state(State.HURT)


## A parried pea came back: stunned and lightly hurt.
func take_reflected_hit(damage: int, source_position: Vector2) -> void:
	if state == State.DEAD:
		return
	health -= damage
	_flash()
	if health <= 0:
		_change_state(State.DEAD)
		return
	velocity = source_position.direction_to(global_position) * hurt_knockback * 0.5
	_change_state(State.STUNNED)
	stunned.emit()


func is_defeated() -> bool:
	return state == State.DEAD


func is_stunned() -> bool:
	return state == State.STUNNED


func _check_contact() -> void:
	if not contact_hitbox.monitoring:
		return
	for area: Area2D in contact_hitbox.get_overlapping_areas():
		var target: Node = area.get_parent()
		if target != null and target.has_method(&"receive_hit"):
			var result: int = target.call(&"receive_hit", contact_damage, global_position)
			if result == Player.HitResult.BLOCKED or result == Player.HitResult.PARRIED:
				velocity = (global_position - (target as Node2D).global_position).normalized() * hurt_knockback
				_change_state(State.HURT)
			return


func _spawn_pea() -> void:
	if _fired:
		return
	_fired = true
	var dir_name: String = _dir_name(facing)
	var m: Array = _muzzle.get(dir_name, [0, -20])
	var muzzle := Vector2(float(m[0]), float(m[1]))
	if facing == Vector2.LEFT:
		muzzle.x = -muzzle.x
	var ground_start: Vector2 = global_position + Vector2(muzzle.x, 0.0)
	var aim: Vector2 = facing  # always a straight line
	var pea: PeaProjectile = PEA_SCENE.instantiate() as PeaProjectile
	pea.speed = pea_speed
	pea.damage = pea_damage
	get_parent().add_child(pea)
	pea.launch(ground_start, aim, -muzzle.y, self)
	_pea = pea
	_spit_timer = spit_cooldown


func _die() -> void:
	feet_collision.set_deferred(&"disabled", true)
	hurtbox.set_deferred(&"monitorable", false)
	contact_hitbox.set_deferred(&"monitoring", false)
	body_sprite.pause()
	defeated.emit()
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	body_sprite.self_modulate = Color.WHITE
	var tween: Tween = PixelDissolve.play(body_sprite, death_time)
	tween.parallel().tween_property(shadow_sprite, "modulate:a", 0.0, death_time)
	tween.tween_callback(queue_free)


func _flash() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	body_sprite.self_modulate = Color(2.2, 2.2, 2.2)
	_flash_tween = create_tween()
	_flash_tween.tween_property(body_sprite, "self_modulate", Color.WHITE, 0.15)


# ------------------------------------------------------------------ helpers

func _sees_target() -> bool:
	return _target != null and not _target_is_dead() \
		and global_position.distance_to(_target.global_position) <= aggro_range


func _target_is_dead() -> bool:
	return GameState.is_dead()


## Cardinal facing (Zelda-style). `sticky` keeps the old facing on near-diagonals.
func _set_facing(dir: Vector2, sticky: bool = true) -> void:
	if dir == Vector2.ZERO:
		return
	var card: Vector2
	if absf(dir.x) > absf(dir.y):
		card = Vector2(signf(dir.x), 0)
	else:
		card = Vector2(0, signf(dir.y))
	if sticky and card != facing and absf(absf(dir.x) - absf(dir.y)) < 0.25 * dir.length():
		return
	if card != facing:
		facing = card
		_play(_base_anim(), false)


func _base_anim() -> StringName:
	var anim: String = String(body_sprite.animation)
	return StringName(anim.substr(0, anim.rfind("_")))


func _play(base: StringName, restart: bool = false) -> void:
	var anim := StringName("%s_%s" % [base, _dir_name(facing)])
	body_sprite.flip_h = facing == Vector2.LEFT
	if body_sprite.animation == anim and not restart:
		if not body_sprite.is_playing() and state != State.WINDUP:
			body_sprite.play()
		return
	var frame: int = body_sprite.frame
	var progress: float = body_sprite.frame_progress
	body_sprite.play(anim)
	if not restart and base != &"spit":
		body_sprite.set_frame_and_progress(frame % maxi(1, body_sprite.sprite_frames.get_frame_count(anim)), progress)


func _dir_name(dir: Vector2) -> String:
	if dir == Vector2.UP:
		return "up"
	if dir == Vector2.DOWN:
		return "down"
	return "right"


func _on_frame_changed() -> void:
	if state == State.SPIT and body_sprite.frame >= 2:
		_spawn_pea()


## True while its pea is still on the way to Neo or coming back reflected.
func _watching_pea() -> bool:
	if _state_time >= watch_pea_time or not is_instance_valid(_pea) or _pea._done:
		return false
	if _pea.is_reflected or _target == null:
		return true
	var pea_dist: float = global_position.distance_to(_pea.global_position)
	return pea_dist < global_position.distance_to(_target.global_position) + 24.0


func _on_animation_finished() -> void:
	if state == State.SPIT:
		_spit_done = true
		_play(&"idle")
