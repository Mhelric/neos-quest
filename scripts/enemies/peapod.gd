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

## Sprite sheets (data/peapod_animations.json is the 64 px Peapod; the 16 px
## variants use data/peapod_r0_<variant>_animations.json).
@export_file("*.json") var animations_path: String = ANIMATIONS_PATH
@export var shadow_size: Vector2i = Vector2i(30, 8)
## Optional pea sheet for this Peapod (4 frames per row); empty = the default pea.
@export var pea_sheet: Texture2D
@export var pea_row: int = 0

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
## How fast it speeds up / slows down (px/s^2): no instant direction snaps.
@export var acceleration: float = 520.0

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
var _wander_goal: Vector2
var _idle_wait: float = 1.2
var _blocked_time: float = 0.0
var _lost_time: float = 0.0
var home_height: int = 0

@onready var body_sprite: AnimatedSprite2D = $BodySprite
@onready var shadow_sprite: Sprite2D = $ShadowSprite
@onready var hurtbox: Area2D = $Hurtbox
@onready var contact_hitbox: Area2D = $ContactHitbox
@onready var feet_collision: CollisionShape2D = $FeetCollision


func _ready() -> void:
	health = max_health
	_home = global_position
	_wander_goal = _home
	_idle_wait = randf_range(0.6, 1.6)
	var level: Level = get_tree().current_scene as Level
	home_height = level.terrain_height(_home) if level != null else 0
	body_sprite.sprite_frames = SpriteSheetLoader.build_directional(animations_path)
	body_sprite.frame_changed.connect(_on_frame_changed)
	body_sprite.animation_finished.connect(_on_animation_finished)
	var config: Dictionary = SpriteSheetLoader.load_json(animations_path)
	_muzzle = config.get("muzzle", {})
	shadow_sprite.texture = ShadowTexture.get_ellipse(shadow_size)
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
	_steer(Vector2.ZERO, 0.0, get_physics_process_delta_time())
	if _sees_target():
		_change_state(State.SCUTTLE)
	elif _state_time >= _idle_wait:
		_wander_goal = _pick_wander_goal()
		_change_state(State.WANDER)


func _tick_wander() -> void:
	var delta: float = get_physics_process_delta_time()
	var to_goal: Vector2 = _wander_goal - global_position
	if _sees_target():
		_change_state(State.SCUTTLE)
		return
	if to_goal.length() < 4.0 or _state_time >= 2.5 or _blocked_time > 0.4:
		_idle_wait = randf_range(0.8, 2.0)
		_change_state(State.IDLE)
		return
	_steer(to_goal, wander_speed, delta)
	_set_facing(velocity)


func _tick_scuttle(delta: float) -> void:
	if _target == null:
		_change_state(State.IDLE)
		return
	var to_target: Vector2 = _target.global_position - global_position
	var dist: float = to_target.length()
	if _can_see(_target):
		_lost_time = 0.0
	else:
		_lost_time += delta
	if _target_is_dead() or (dist > leash_range and _lost_time > 1.2) or _lost_time > 3.0:
		_wander_goal = _home
		_change_state(State.WANDER)
		return
	var dir: Vector2 = to_target / maxf(dist, 0.001)
	_set_facing(dir)

	_strafe_time -= delta
	if _strafe_time <= 0.0:
		_strafe_sign = -_strafe_sign
		_strafe_time = randf_range(1.0, 2.2)
	if _spit_timer <= 0.0 and dist <= preferred_max * 1.6:
		if _line_up(to_target, delta):
			return
	else:
		_align_time = 0.0
	var strafe: Vector2 = dir.orthogonal() * _strafe_sign
	var move: Vector2
	if dist < preferred_min:
		move = -dir + strafe * 0.4         # back off
	elif dist > preferred_max:
		move = dir + strafe * 0.3          # close in
	else:
		move = strafe + dir * 0.1          # circle at mid-range
	# Stay near its own patch: drift home when it strays far.
	var from_home: Vector2 = global_position - _home
	if from_home.length() > home_radius * 1.6:
		move += -from_home.normalized() * 0.8
	_steer(move, scuttle_speed, delta)
	if _blocked_time > 0.25:
		_strafe_sign = -_strafe_sign
		_blocked_time = 0.0


## Walks to a firing spot on Neo's row or column (whichever is closer and
## reachable on its own ground, with a clear line), then plants and spits
## straight along it. Returns false when there's no good spot right now.
func _line_up(to_target: Vector2, delta: float) -> bool:
	var best: Dictionary = {}
	for horizontal: bool in [true, false]:
		var along: float = absf(to_target.x) if horizontal else absf(to_target.y)
		var side: float = -signf(to_target.x) if horizontal else -signf(to_target.y)
		if side == 0.0:
			side = 1.0
		var d: float = clampf(along, preferred_min, preferred_max)
		var spot: Vector2 = _target.global_position + (Vector2(side * d, 0) if horizontal else Vector2(0, side * d))
		if not _walkable(spot) or not _clear_line(spot + Vector2(0, -4), _target.global_position + Vector2(0, -4)):
			continue
		var cost: float = global_position.distance_to(spot)
		if best.is_empty() or cost < float(best["cost"]):
			best = {"spot": spot, "cost": cost, "axis": (Vector2(-side, 0) if horizontal else Vector2(0, -side)), "horizontal": horizontal}
	if best.is_empty():
		_align_time = 0.0
		return false
	var spot2: Vector2 = best["spot"]
	var axis: Vector2 = best["axis"]
	var horiz: bool = best["horizontal"]
	var off: Vector2 = spot2 - global_position
	var lateral: float = absf(off.y) if horiz else absf(off.x)
	var along2: float = absf(to_target.x) if horiz else absf(to_target.y)
	if lateral <= align_tolerance and along2 >= preferred_min * 0.5:
		_shot_dir = axis
		_align_time = 0.0
		_change_state(State.WINDUP)
		return true
	_align_time += delta
	if _align_time >= align_give_up:
		_align_time = 0.0
		_spit_timer = 0.7
		return false
	# Mostly slide sideways onto the line, only drifting along it.
	var want: Vector2 = Vector2(off.x * 0.35, off.y) if horiz else Vector2(off.x, off.y * 0.35)
	_steer(want, scuttle_speed * (1.0 if want.length() > 12.0 else 0.65), delta)
	_set_facing(axis, false)
	return true


## Smooth steering with simple obstacle and ledge avoidance: tries the wanted
## direction, then fans out up to 110 degrees each way, and eases velocity.
func _steer(desired: Vector2, speed: float, delta: float) -> void:
	if desired == Vector2.ZERO or speed <= 0.0:
		velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
		return
	var dir: Vector2 = desired.normalized()
	var chosen: Vector2 = Vector2.ZERO
	for a: float in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9]:
		var cand: Vector2 = dir.rotated(a * _strafe_sign)
		if _walkable(global_position + cand * 10.0) and not test_move(global_transform, cand * 6.0):
			chosen = cand
			break
	if chosen == Vector2.ZERO:
		_blocked_time += delta
		velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
		return
	_blocked_time = maxf(0.0, _blocked_time - delta)
	# Keep a little space from other Peapods.
	for other: Node in get_tree().get_nodes_in_group(&"enemy"):
		if other != self and other is Node2D:
			var away: Vector2 = global_position - (other as Node2D).global_position
			if away.length() < 22.0 and away != Vector2.ZERO:
				chosen += away.normalized() * (22.0 - away.length()) / 22.0
	velocity = velocity.move_toward(chosen.normalized() * speed, acceleration * delta)


## Same height as its home (plateau top or ground), never stairs or cliffs.
func _walkable(pos: Vector2) -> bool:
	var level: Level = get_tree().current_scene as Level
	if level == null:
		return true
	return level.terrain_height(pos) == home_height


func _pick_wander_goal() -> Vector2:
	for i: int in 8:
		var goal: Vector2 = _home + Vector2.from_angle(randf() * TAU) * randf_range(home_radius * 0.2, home_radius * 0.8)
		if _walkable(goal):
			return goal
	return _home


## Line of sight that ignores characters. Cliffs, walls and fences block it.
func _clear_line(from: Vector2, to: Vector2) -> bool:
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var exclude: Array[RID] = [get_rid()]
	for i: int in 6:
		var q := PhysicsRayQueryParameters2D.create(from, to, 1, exclude)
		var hit: Dictionary = space.intersect_ray(q)
		if hit.is_empty():
			return true
		var col: Object = hit.get("collider")
		if col is CharacterBody2D:
			exclude.append(hit.get("rid"))
			continue
		return false
	return true


## Only targets on its own land level (a plateau Peapod ignores Neo on the
## ground below, and the other way round), with a clear line to them.
func _can_see(t: Node2D) -> bool:
	return _on_my_level(t) and _clear_line(global_position + Vector2(0, -4), t.global_position + Vector2(0, -4))


func _on_my_level(t: Node2D) -> bool:
	var level: Level = get_tree().current_scene as Level
	return level == null or level.height_of(t) == home_height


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
	if _target != null and not _on_my_level(_target):
		return  # Neo is up on a plateau (or below one): out of reach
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
	if pea_sheet != null:
		pea.sheet_override = pea_sheet
		pea.sheet_row = pea_row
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
		and global_position.distance_to(_target.global_position) <= aggro_range \
		and _can_see(_target)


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
