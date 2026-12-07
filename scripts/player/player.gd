class_name Player
extends CharacterBody2D
## Neo: 8-way movement, 4-way facing, Layered Weapon-Socket rendering and the
## Phase 1 state machine (IDLE, MOVE, ROLL, SLASH, SHIELD_HOLD, SHIELD_PARRY, HURT).
##
## Hit conventions (used by enemies, props and projectiles):
## - Enemy attacks hit `Hurtbox` (layer 3) and call
##   `player.receive_hit(damage, source_position)` on its parent. The return
##   value tells a projectile whether it was BLOCKED or PARRIED (reflect it).
## - Neo's sword (`WeaponHitbox`, layer 4) hits areas/bodies on layers 6 and 8
##   and calls `take_hit(damage: int, source_position: Vector2)` on the area
##   itself, or on its parent if the area has no such method.
## - `interact` calls `interact(player)` on the first area/body (or its parent)
##   on layer 8 in front of Neo.

signal state_changed(old_state: State, new_state: State)
signal facing_changed(facing: Vector2)
signal attack_landed(target: Node)
signal blocked(source_position: Vector2)
signal parried(source_position: Vector2)
signal hurt(damage: int)
signal interacted(target: Node)
signal sat_down(seat: Node)
signal stood_up(seat: Node)
signal slept(seat: Node)
## A body-sheet frame flag from the animation JSON "events" (hit_on,
## iframes_on, speed:1.5, footstep, ...) fired as that frame starts.
signal animation_event(event: String, frame: int)
## A roll hit a wall head-on and Neo bounced back (RT-MOV-04).
signal bounced(contact: Vector2)

enum State { IDLE, MOVE, ROLL, SLASH, SHIELD_HOLD, SHIELD_PARRY, HURT, RECOIL, SIT, SLEEP, BOUNCE }
enum HitResult { IGNORED, HIT, BLOCKED, PARRIED }

## Swing frames where the blade can hit (anchors with a visible slash arc).
const ACTIVE_SWING_VFX_FRAMES: Array[int] = [0, 1, 2]
const DIAGONAL_THRESHOLD: float = 0.3
const PALETTE_FLASH: Shader = preload("res://resources/shaders/palette_flash.gdshader")

## Art and anchor data. The defaults are the 64 px Neo; the 16 px reboot
## test (scenes/player/player_r0.tscn) points these at its own files.
@export_group("Art Data")
@export_file("*.json") var animations_path: String = "res://data/neo_animations.json"
@export_file("*.json") var anchors_path: String = "res://data/neo_socket_anchors.json"
@export var slash_vfx_sheet: Texture2D = preload("res://assets/vfx/vfx_slash_arc.png")
@export var slash_vfx_cell: Vector2i = Vector2i(64, 64)
@export var parry_vfx_sheet: Texture2D = preload("res://assets/vfx/vfx_parry_ring.png")
@export var parry_vfx_cell: Vector2i = Vector2i(48, 48)
@export var shadow_size: Vector2i = Vector2i(20, 7)

@export_group("Movement")
@export var move_speed: float = 140.0
@export var acceleration: float = 1400.0
@export var friction: float = 1800.0

@export_group("Idle")
## An idle frame flagged `hold` in the animation JSON (16 px v2 idle) is
## held for a random time in this range before the blink plays.
@export var idle_hold_min: float = 2.5
@export var idle_hold_max: float = 4.0
## Every Nth hold plays `idle_fidget` instead (0 = never).
@export var idle_fidget_every: int = 3

@export_group("Run")
## Shift / L3 (Settings.run_mode: toggle or hold). Running is free.
@export var run_speed: float = 210.0
## With the Dash unlocked (GameState.has_dash), a run starts with a burst.
@export var dash_speed: float = 330.0
@export var dash_time: float = 0.25
@export var dash_energy_cost: float = 15.0
## Rolling out of a run carries a little extra speed.
@export var roll_run_bonus: float = 1.12

@export_group("Roll")
## Base roll speed. When the roll animation has JSON "events" (16 px Neo),
## its `speed:x` flags scale this per frame, `iframes_on/off` set the
## i-frame window and `ease` starts the hand-over (RT-MOV-03). Without
## events the time-based roll_hold / roll_iframe_time below are used.
@export var roll_speed: float = 260.0
## Share of the roll spent at full speed before it eases toward its exit speed.
@export_range(0.0, 1.0) var roll_hold: float = 0.45
## Exit speed with no direction held, as a share of the roll speed. With a
## direction held, the roll eases toward walk or run speed instead.
@export var roll_end_speed_scale: float = 0.35
## From this share of the roll on, a held direction ends it early (as does
## attack, shield or roll), so Neo flows straight into walking or running.
@export_range(0.0, 1.0) var roll_cancel_point: float = 0.8
@export var roll_iframe_time: float = 0.35
@export var roll_cooldown: float = 0.12
## Rolling head-on into a wall bounces Neo back this far (0 = off).
@export var roll_bounce_distance: float = 0.0
@export var roll_bounce_time: float = 0.25
## How head-on the wall hit must be: -dot(roll direction, wall normal).
@export_range(0.0, 1.0) var roll_bounce_dot: float = 0.7
@export var roll_bounce_shake: float = 1.5

@export_group("Sword")
@export var weapon: WeaponData
@export var max_combo: int = 3
@export var slash_lunge_speed: float = 80.0
## Hitting stone or metal (HitMaterials "recoil") bounces the sword back.
@export var recoil_time: float = 0.14
@export var recoil_push: float = 90.0

@export_group("Shield")
## 0 = Neo plants his feet while shielding and the d-pad only turns him.
## Raise it once a shield-walk animation exists (otherwise he glides).
@export var shield_move_speed: float = 0.0
## Body sprite shift while asleep in bed (when the sheet has `sleep_down`).
@export var sleep_sprite_offset: Vector2 = Vector2(0, -4.0)
@export var parry_window: float = 0.3
## Minimum dot(facing, direction to attacker) for the shield to cover a hit.
@export var shield_cover_dot: float = 0.35

@export_group("Damage")
@export var hurt_time: float = 0.25
@export var invulnerable_time: float = 1.0
@export var hurt_knockback: float = 220.0

var state: State = State.IDLE
## Always one of the four cardinal directions.
var facing: Vector2 = Vector2.DOWN
var input_enabled: bool = true
## The StairSlope Neo is standing on (it sets this), or null.
var stairs: StairSlope = null
## The land level Neo is on (`Level.terrain_height()`: 0 ground, 1 plateau
## top). It keeps its last value on stairs, cliff faces and slopes, so
## enemies only fight Neo on their own level (`Level.height_of()`).
var ground_height: int = 0
var _ledge_tween: Tween
## True while Neo is running (moving with the run toggle on / key held).
var is_running: bool = false
## How close a companion must be to talk to it with `interact`.
var companion_talk_range: float = 90.0

var _input_dir: Vector2 = Vector2.ZERO
var _state_time: float = 0.0
var _roll_dir: Vector2 = Vector2.DOWN
var _roll_cooldown_left: float = 0.0
var _invulnerable_left: float = 0.0
var _knockback_dir: Vector2 = Vector2.ZERO
var _combo_step: int = 0
var _combo_queued: bool = false
var _hit_this_swing: Array[Node] = []
var _anchors: Dictionary = {}
var _cell_size: Vector2 = Vector2(64, 64)
var _pivot_foot: Vector2 = Vector2(32, 61)
var _parry_vfx_playing: bool = false
## Toggle-run state. Static, so it carries through doors into the next
## area: once Shift turns running on, only Shift turns it off.
static var _run_toggled: bool = false
var _dash_left: float = 0.0
var _dust_left: float = 0.0
var _roll_boost: float = 1.0
var _recoil_from: int = 0
var _seat: Node = null
var _pre_sit_pos: Vector2 = Vector2.ZERO
var _sleep_hold: float = 0.0
var _sleep_hold_armed: bool = false
var _base_sprite_offset: Vector2 = Vector2.ZERO
## Hopping off a seat (reverse sit-in) is playing; input waits for it.
var _leaving_seat: bool = false
## Waking up on a bed (reverse sleep-in) is playing.
var _waking: bool = false
var _hop_tween: Tween

## Roll driven by the roll animation's frame events (see roll_speed).
var _roll_events: bool = false
var _roll_speed_scale: float = 1.0
var _roll_iframes: bool = false
var _roll_easing: bool = false
var _roll_ease_at: float = 0.0
var _roll_ease_from: float = 0.0
var _bounce_decel: float = 0.0
## "<animation>:<frame>" whose events last fired, so a frame fires once.
var _last_event_key: String = ""
## Idle hold + blink: time left on the held pose, and holds since IDLE began.
var _idle_hold_left: float = 0.0
var _idle_holds: int = 0

## Hold `interact` this long while seated on a bed to fall asleep.
const SLEEP_HOLD_TIME: float = 0.6

## Speed table stubs for later states (RT-MOV-02, TMC ratios of walk
## speed). Wire each into `_speed_for_state()` when its state exists.
const SPEED_SCALE_CHARGE: float = 0.7
const SPEED_SCALE_TOOL_AIM: float = 0.4
const SPEED_SCALE_WADE: float = 0.8
const SPEED_SCALE_SWIM: float = 0.6

@onready var feet_collision: CollisionShape2D = $FeetCollision

@onready var shadow_sprite: Sprite2D = $ShadowSprite
@onready var back_socket: Node2D = $BackSocket
@onready var sheathed_sprite: Sprite2D = $BackSocket/SheathedSprite
@onready var body_sprite: AnimatedSprite2D = $BodySprite
@onready var hand_socket: Node2D = $HandSocket
@onready var weapon_sprite: Sprite2D = $HandSocket/WeaponSprite
@onready var shield_sprite: Sprite2D = $HandSocket/ShieldSprite
@onready var slash_vfx: AnimatedSprite2D = $HandSocket/SlashArcVFX
@onready var hitbox_pivot: Node2D = $HitboxPivot
@onready var weapon_hitbox: Area2D = $HitboxPivot/WeaponHitbox
@onready var interact_area: Area2D = $HitboxPivot/InteractArea
@onready var hurtbox: Area2D = $Hurtbox


func _ready() -> void:
	add_to_group(&"player")
	# StairSide walls (layer 10) stop Neo climbing onto stairs from the side;
	# a StairSlope switches them off while he's on it.
	collision_mask |= StairSlope.STAIR_SIDE
	_anchors = SpriteSheetLoader.load_json(anchors_path)
	_cell_size = _vec2(_anchors.get("cell_size", [64, 64]))
	_pivot_foot = _vec2(_anchors.get("pivot_foot", [32, 61]))

	body_sprite.sprite_frames = SpriteSheetLoader.build_directional(animations_path)
	body_sprite.centered = true
	_base_sprite_offset = _cell_size / 2.0 - _pivot_foot
	body_sprite.offset = _base_sprite_offset
	var flash_mat := ShaderMaterial.new()
	flash_mat.shader = PALETTE_FLASH
	flash_mat.set_shader_parameter("flash_amount", 0.0)
	body_sprite.material = flash_mat
	body_sprite.frame_changed.connect(_apply_sockets)
	body_sprite.frame_changed.connect(_fire_frame_events)
	_layer_socket(back_socket, -1)
	_layer_socket(hand_socket, 1)
	body_sprite.animation_finished.connect(_on_body_animation_finished)

	_setup_vfx()
	_setup_shadow()
	# Centred sprite: shift so the shield's pivot (grip) sits on the socket.
	var shield_frame: Vector2 = Vector2(32, 32)
	if shield_sprite.texture != null:
		shield_frame = shield_sprite.texture.get_size() / Vector2(shield_sprite.hframes, shield_sprite.vframes)
	shield_sprite.offset = shield_frame / 2.0 - _vec2(_anchors.get("shield_pivot", [16, 16]))
	apply_weapon(weapon)

	GameState.equipment_changed.connect(_on_equipment_changed)
	hitbox_pivot.rotation = facing.angle()
	_change_state(State.IDLE)


func _physics_process(delta: float) -> void:
	_input_dir = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down") if input_enabled else Vector2.ZERO
	_state_time += delta
	_roll_cooldown_left = maxf(_roll_cooldown_left - delta, 0.0)
	_invulnerable_left = maxf(_invulnerable_left - delta, 0.0)
	_update_run(delta)
	if _ledge_tween != null and _ledge_tween.is_running():
		velocity = Vector2.ZERO
		_update_blink()
		return

	match state:
		State.IDLE, State.MOVE:
			_physics_free_move(delta)
		State.ROLL:
			_physics_roll()
		State.SLASH:
			_physics_slash(delta)
		State.SHIELD_PARRY:
			_physics_shield_parry(delta)
		State.SHIELD_HOLD:
			_physics_shield_hold(delta)
		State.HURT:
			_physics_hurt(delta)
		State.RECOIL:
			_physics_recoil(delta)
		State.SIT:
			_physics_sit(delta)
		State.SLEEP:
			velocity = Vector2.ZERO
		State.BOUNCE:
			_physics_bounce(delta)

	if state != State.SIT and state != State.SLEEP:
		var raw: Vector2 = velocity
		var on_stairs: bool = stairs != null and is_instance_valid(stairs)
		if on_stairs:
			velocity = stairs.guide(self, velocity, _input_dir)
		move_and_slide()
		if state == State.ROLL and not on_stairs:
			_check_roll_bounce()
		# On the steps, keep his own (unslanted) velocity for next frame's
		# acceleration, so the slant never builds up into drift.
		if on_stairs and stairs != null:
			velocity = raw
		_update_ground_height()
	_update_blink()


# --------------------------------------------------------------- public API

## Called by enemy attacks and projectiles. See the hit conventions at the top.
func receive_hit(damage: int, source_position: Vector2, knockback: float = -1.0) -> HitResult:
	if GameState.is_dead() or is_invulnerable():
		return HitResult.IGNORED
	# Asleep (fading out, healing, waking): nothing can reach Neo.
	if state == State.SLEEP:
		return HitResult.IGNORED
	# A hit knocks Neo off his seat first, so the seat is freed and his
	# feet collision comes back before the knockback moves him.
	if state == State.SIT:
		stand_up()
	var to_source: Vector2 = global_position.direction_to(source_position)
	var covered: bool = to_source == Vector2.ZERO or facing.dot(to_source) >= shield_cover_dot
	if covered and state == State.SHIELD_PARRY:
		_play_parry_vfx()
		parried.emit(source_position)
		return HitResult.PARRIED
	if covered and state == State.SHIELD_HOLD:
		velocity = -to_source * 60.0
		blocked.emit(source_position)
		return HitResult.BLOCKED

	_knockback_dir = -to_source if to_source != Vector2.ZERO else -facing
	if knockback >= 0.0:
		_knockback_dir *= knockback / hurt_knockback
	_invulnerable_left = invulnerable_time
	GameState.damage(damage)
	hurt.emit(damage)
	_change_state(State.HURT)
	return HitResult.HIT


func is_invulnerable() -> bool:
	return _invulnerable_left > 0.0 or _roll_iframes


func apply_weapon(data: WeaponData) -> void:
	weapon = data
	if weapon == null:
		weapon_sprite.texture = null
		sheathed_sprite.texture = null
		return
	weapon_sprite.texture = weapon.hand_texture
	if weapon.hand_texture != null:
		weapon_sprite.offset = weapon.hand_texture.get_size() / 2.0 - weapon.hilt_pivot
	sheathed_sprite.texture = weapon.sheathed_texture
	slash_vfx.modulate = weapon.vfx_tint
	_apply_sockets()


## Sits Neo on a `Seat` (stool, chair, or bed). Any movement stands him up.
func sit_on(seat: Node) -> void:
	if seat == null or state == State.SIT or state == State.SLEEP:
		return
	_seat = seat
	_pre_sit_pos = global_position
	_sleep_hold = 0.0
	_sleep_hold_armed = not Input.is_action_pressed(&"interact")
	velocity = Vector2.ZERO
	if feet_collision != null:
		feet_collision.set_deferred(&"disabled", true)
	_leaving_seat = false
	var target: Vector2 = seat.call(&"sit_position") if seat.has_method(&"sit_position") else global_position
	var sf: Variant = seat.get(&"sit_facing")
	if sf is Vector2 and (sf as Vector2) != Vector2.ZERO:
		face(sf as Vector2)
	if seat.has_method(&"set_occupant"):
		seat.call(&"set_occupant", self)
	_change_state(State.SIT)
	_hop(global_position, target, false)
	sat_down.emit(seat)


func stand_up() -> void:
	if state != State.SIT and state != State.SLEEP:
		return
	_leaving_seat = false
	if _hop_tween != null:
		_hop_tween.kill()
	body_sprite.speed_scale = 1.0
	var prev_seat: Node = _seat
	_seat = null
	_sleep_hold = 0.0
	global_position = _pre_sit_pos
	if feet_collision != null:
		feet_collision.set_deferred(&"disabled", false)
	if prev_seat != null and is_instance_valid(prev_seat) and prev_seat.has_method(&"set_occupant"):
		prev_seat.call(&"set_occupant", null)
	_change_state(State.IDLE)
	stood_up.emit(prev_seat)


## Sit-in hop: plays the sit transition (reversed when leaving) while Neo
## moves between the floor and the seat on a small parabola.
func _hop(from: Vector2, to: Vector2, leaving: bool) -> void:
	var anim := StringName("sitin_%s" % _dir_name())
	var frames: SpriteFrames = body_sprite.sprite_frames
	if frames == null or not frames.has_animation(anim):
		global_position = to
		if leaving:
			stand_up()
		return
	var time: float = frames.get_frame_count(anim) / frames.get_animation_speed(anim) * (0.85 if leaving else 1.0)
	body_sprite.flip_h = facing.x < 0.0
	if leaving:
		body_sprite.play_backwards(anim)
		body_sprite.speed_scale = 1.15
	else:
		body_sprite.play(anim)
	global_position = from
	if _hop_tween != null:
		_hop_tween.kill()
	_hop_tween = create_tween()
	_hop_tween.tween_method(func(t: float) -> void:
		global_position = from.lerp(to, t)
		body_sprite.offset.y = _base_sprite_offset.y - roundf(sin(t * PI) * 4.0), 0.0, 1.0, time)
	_hop_tween.tween_callback(func() -> void:
		body_sprite.offset.y = _base_sprite_offset.y
		if leaving:
			stand_up())


## Jumps off the side of a stairway to `to` on a small arc (StairSlope calls
## this when Neo pushes straight up or down on the steps).
func ledge_hop(to: Vector2, land_height: int = -1) -> void:
	if _ledge_tween != null and _ledge_tween.is_running():
		return
	if land_height >= 0:
		ground_height = land_height
	var from: Vector2 = global_position
	var dist: float = from.distance_to(to)
	var arc: float = 5.0 + dist * 0.25
	var time: float = clampf(dist / 150.0, 0.16, 0.36)
	stairs = null
	velocity = Vector2.ZERO
	if to.y != from.y:
		face(Vector2(0, signf(to.y - from.y)))
	if feet_collision != null:
		feet_collision.set_deferred(&"disabled", true)
	_ledge_tween = create_tween()
	_ledge_tween.tween_method(func(t: float) -> void:
		global_position = from.lerp(to, t)
		body_sprite.offset.y = _base_sprite_offset.y - roundf(sin(t * PI) * arc), 0.0, 1.0, time)
	_ledge_tween.tween_callback(func() -> void:
		body_sprite.offset.y = _base_sprite_offset.y
		if feet_collision != null:
			feet_collision.set_deferred(&"disabled", false)
		Fx.burst(get_parent(), global_position + Vector2(0, -1), {
			"colors": [Color("#cfa46b"), Color("#ebd4a0")], "amount": 5, "speed": Vector2(10, 25),
			"lifetime": 0.3, "size": Vector2(1, 2)}))


## Hops back down off the seat (movement or a button while seated).
func _hop_off() -> void:
	if _leaving_seat:
		return
	_leaving_seat = true
	_hop(global_position, _pre_sit_pos, true)


func current_seat() -> Node:
	return _seat


## 0..1 while E is held on a bed (drives the seat's hold bar).
func sleep_hold_progress() -> float:
	return clampf(_sleep_hold / SLEEP_HOLD_TIME, 0.0, 1.0) if state == State.SIT else 0.0


## Turns Neo to face a direction (cardinalised). Used by cutscenes and spawns.
func face(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	var new_facing: Vector2 = Vector2(signf(direction.x), 0.0) if absf(direction.x) >= absf(direction.y) else Vector2(0.0, signf(direction.y))
	if new_facing == facing:
		return
	facing = new_facing
	hitbox_pivot.rotation = facing.angle()
	facing_changed.emit(facing)
	_play_state_animation()


# --------------------------------------------------------------- states

func _change_state(new_state: State) -> void:
	var old_state: State = state
	_exit_state(old_state)
	state = new_state
	_state_time = 0.0
	_last_event_key = ""
	_idle_hold_left = 0.0
	_idle_holds = 0
	_enter_state(new_state)
	# Frame 0's events fire even when play() doesn't emit frame_changed.
	_fire_frame_events()
	if old_state != new_state:
		state_changed.emit(old_state, new_state)


func _enter_state(s: State) -> void:
	match s:
		State.ROLL:
			_roll_boost = roll_run_bonus if is_running else 1.0
			_roll_dir = _input_dir.normalized() if _input_dir != Vector2.ZERO else facing
			_update_facing(_roll_dir)
			_roll_speed_scale = 1.0
			_roll_iframes = false
			_roll_easing = false
			_roll_events = SpriteSheetLoader.has_events(body_sprite.sprite_frames, StringName("roll_%s" % _dir_name()))
			if not _roll_events:
				_invulnerable_left = maxf(_invulnerable_left, roll_iframe_time)
		State.BOUNCE:
			var speed: float = 2.0 * roll_bounce_distance / maxf(roll_bounce_time, 0.01)
			velocity = -_roll_dir * speed
			_bounce_decel = speed / maxf(roll_bounce_time, 0.01)
		State.SLASH:
			_combo_step += 1
			_combo_queued = false
			_hit_this_swing.clear()
			_update_facing(_input_dir)
			velocity = facing * slash_lunge_speed
		State.SHIELD_PARRY, State.SHIELD_HOLD:
			velocity = Vector2.ZERO
		State.HURT:
			velocity = _knockback_dir * hurt_knockback
			_combo_step = 0
		State.RECOIL:
			velocity = -facing * recoil_push
			_combo_step = 0
			_combo_queued = false
		State.SIT:
			velocity = Vector2.ZERO
			var has_sit: bool = body_sprite.sprite_frames != null and body_sprite.sprite_frames.has_animation(&"sit_down")
			body_sprite.offset = _base_sprite_offset + (Vector2.ZERO if has_sit else Vector2(0, 4.0))
			# Seats seen from behind (back-view benches) draw over Neo.
			var seat_z: Variant = _seat.get(&"occupant_z") if _seat != null and is_instance_valid(_seat) else null
			z_index = int(seat_z) if seat_z != null else 1
		State.SLEEP:
			velocity = Vector2.ZERO
			var has_sleep: bool = body_sprite.sprite_frames != null and body_sprite.sprite_frames.has_animation(&"sleep_down")
			body_sprite.offset = _base_sprite_offset + (sleep_sprite_offset if has_sleep else Vector2(0, 6.0))
			z_index = 1
	_play_state_animation(true)
	if s == State.RECOIL:
		# The arm swings back the way it came.
		body_sprite.play_backwards(body_sprite.animation)
		body_sprite.set_frame_and_progress(_recoil_from, 0.0)
		_apply_sockets()


func _exit_state(s: State) -> void:
	match s:
		State.ROLL:
			_roll_cooldown_left = roll_cooldown
			_roll_iframes = false
		State.HURT:
			body_sprite.self_modulate = Color.WHITE
			var hurt_mat := body_sprite.material as ShaderMaterial
			if hurt_mat != null:
				hurt_mat.set_shader_parameter("flash_amount", 0.0)
		State.SIT, State.SLEEP:
			body_sprite.offset = _base_sprite_offset
			z_index = 0


func _physics_free_move(delta: float) -> void:
	if _try_start_action():
		return
	if _input_dir != Vector2.ZERO:
		var speed: float = _speed_for_state()
		velocity = velocity.move_toward(_input_dir * speed, acceleration * (2.0 if _dash_left > 0.0 else 1.0) * delta)
		_update_facing(_input_dir)
		if state != State.MOVE:
			_change_state(State.MOVE)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		if state != State.IDLE:
			_change_state(State.IDLE)
		elif _idle_hold_left > 0.0:
			_idle_hold_left -= delta
			if _idle_hold_left <= 0.0:
				body_sprite.play()


## Idle frame flagged `hold`: pause on the pose for a random while (the
## blink frames follow), and every Nth time play the fidget instead.
func _idle_hold() -> void:
	_idle_holds += 1
	var fidget := StringName("idle_fidget_%s" % _dir_name())
	if idle_fidget_every > 0 and _idle_holds % idle_fidget_every == 0 \
			and body_sprite.sprite_frames.has_animation(fidget):
		body_sprite.play(fidget)
		return
	_idle_hold_left = randf_range(idle_hold_min, idle_hold_max)
	body_sprite.pause()


## The fidget finished: back to the idle pose, which holds again.
func _end_idle_fidget() -> void:
	_play_state_animation(true)
	_last_event_key = ""
	_fire_frame_events()


func _physics_roll() -> void:
	if _roll_events:
		_physics_roll_events()
		return
	var duration: float = _animation_length(&"roll")
	var t: float = clampf(_state_time / duration, 0.0, 1.0) if duration > 0.0 else 1.0
	var start_speed: float = roll_speed * _roll_boost
	# Full speed, then ease toward walk/run speed (direction held) or a stop,
	# so there's no slow-down dip before Neo moves on.
	var exit_speed: float = _move_target_speed() if _input_dir != Vector2.ZERO else start_speed * roll_end_speed_scale
	velocity = _roll_dir * lerpf(start_speed, exit_speed, smoothstep(roll_hold, 1.0, t))
	if t < roll_cancel_point:
		return
	if _try_start_action():
		return
	if _input_dir != Vector2.ZERO:
		_roll_into_move()


## RT-MOV-03: the roll animation's frame events set the speed (`speed:x`
## times roll_speed) until `ease`, then the roll eases toward walk/run speed
## (direction held) or a near stop, and may hand over to the next action.
func _physics_roll_events() -> void:
	var base: float = roll_speed * _roll_boost
	if not _roll_easing:
		velocity = _roll_dir * base * _roll_speed_scale
		return
	var duration: float = _animation_length(&"roll")
	var span: float = maxf(duration - _roll_ease_at, 0.001)
	var t: float = clampf((_state_time - _roll_ease_at) / span, 0.0, 1.0)
	var exit_speed: float = _move_target_speed() if _input_dir != Vector2.ZERO else base * roll_end_speed_scale
	velocity = _roll_dir * lerpf(_roll_ease_from, exit_speed, smoothstep(0.0, 1.0, t))
	if _try_start_action():
		return
	if _input_dir != Vector2.ZERO:
		_roll_into_move()


## Applies one roll frame event (see `_fire_frame_events`).
func _roll_event(event: String) -> void:
	if event == "iframes_on":
		_roll_iframes = true
	elif event == "iframes_off":
		_roll_iframes = false
	elif event == "ease":
		_roll_easing = true
		_roll_ease_at = _state_time
		_roll_ease_from = roll_speed * _roll_boost * _roll_speed_scale
	elif event.begins_with("speed:"):
		_roll_speed_scale = event.get_slice(":", 1).to_float()


## RT-MOV-04: a roll that meets a wall head-on bounces Neo back about a tile.
## Grazing a wall, enemies and fences-at-an-angle just slide as before.
func _check_roll_bounce() -> void:
	if roll_bounce_distance <= 0.0:
		return
	for i: int in get_slide_collision_count():
		var hit: KinematicCollision2D = get_slide_collision(i)
		var col: Object = hit.get_collider()
		if col is Node and (col as Node).is_in_group(&"enemy"):
			continue
		if -hit.get_normal().dot(_roll_dir) >= roll_bounce_dot:
			_start_bounce(hit.get_position())
			return


func _start_bounce(contact: Vector2) -> void:
	_change_state(State.BOUNCE)
	Fx.burst(get_parent(), contact + Vector2(0, -2), {
		"amount": 6, "speed": Vector2(15.0, 35.0), "direction": -_roll_dir + Vector2.UP * 0.5,
		"spread": 70.0, "lifetime": 0.35, "size": Vector2(1, 2), "damping": 60.0,
		"colors": footstep_colors(),
	})
	Fx.impact(get_parent(), contact + Vector2(0, -6), "star")
	Fx.shake(get_tree(), roll_bounce_shake, 0.12)
	bounced.emit(contact)


func _physics_bounce(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, _bounce_decel * delta)
	if _state_time >= roll_bounce_time:
		_change_state(State.IDLE)


## Ends a roll straight into walking or running in the held direction,
## keeping the roll's speed if it's still faster.
func _roll_into_move() -> void:
	var carry: float = maxf(velocity.length(), _move_target_speed())
	_change_state(State.MOVE)
	velocity = _input_dir.normalized() * carry


func _move_target_speed() -> float:
	if is_running:
		return dash_speed if _dash_left > 0.0 else run_speed
	return move_speed


## RT-MOV-02: one table for how fast Neo may move in each state. Later
## states use the SPEED_SCALE_* stubs above (charge, tool aim, wade, swim).
func _speed_for_state() -> float:
	match state:
		State.IDLE, State.MOVE:
			return _move_target_speed()
		State.SHIELD_HOLD:
			return shield_move_speed
		State.ROLL:
			return roll_speed * _roll_boost * _roll_speed_scale
	return 0.0


func _physics_slash(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * 0.5 * delta)
	if _just_pressed(&"attack") and _combo_step < max_combo:
		_combo_queued = true
	if _swing_hit_active():
		_process_weapon_hits()
	# Late roll-cancel out of the settle frames.
	if body_sprite.frame >= 3 and _just_pressed(&"roll") and _roll_cooldown_left <= 0.0:
		_combo_step = 0
		_change_state(State.ROLL)


func _physics_shield_parry(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	if _state_time < parry_window:
		return
	if _pressed(&"shield") and GameState.has_shield:
		_change_state(State.SHIELD_HOLD)
	else:
		_change_state(State.IDLE)


func _physics_shield_hold(delta: float) -> void:
	if not _pressed(&"shield") or not GameState.has_shield:
		_change_state(State.IDLE)
		return
	if _just_pressed(&"roll") and _roll_cooldown_left <= 0.0:
		_change_state(State.ROLL)
		return
	if shield_move_speed <= 0.0:
		# Feet planted: direction input just turns the shield toward the threat.
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		if _input_dir != Vector2.ZERO:
			face(_input_dir)
	else:
		# Strafe: facing stays locked while the shield is up.
		velocity = velocity.move_toward(_input_dir * _speed_for_state(), acceleration * delta)
	# Switch between the planted guard and the shield-walk sheet (if any).
	if _state_animation_base() != StringName(String(body_sprite.animation).rsplit("_", true, 1)[0]):
		_play_state_animation(true)


func _physics_recoil(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * 0.5 * delta)
	if _state_time >= recoil_time:
		_change_state(State.IDLE)


func _physics_hurt(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * 0.6 * delta)
	var hurt_mat := body_sprite.material as ShaderMaterial
	if hurt_mat != null:
		hurt_mat.set_shader_parameter("flash_amount", 1.0 if int(_state_time * 18.0) % 2 == 0 else 0.0)
	if _state_time >= hurt_time and not GameState.is_dead():
		_change_state(State.IDLE)


func _physics_sit(delta: float) -> void:
	velocity = Vector2.ZERO
	if _dialogue_blocks():
		_sleep_hold = 0.0
		return
	if _leaving_seat:
		return
	if _input_dir != Vector2.ZERO or _just_pressed(&"roll") or _just_pressed(&"attack"):
		_hop_off()
		return
	var is_bed: bool = _seat != null and is_instance_valid(_seat) and int(_seat.get(&"kind")) == Seat.Kind.BED
	if not is_bed:
		return
	if not _sleep_hold_armed:
		if not _pressed(&"interact"):
			_sleep_hold_armed = true
		return
	if _pressed(&"interact"):
		_sleep_hold += delta
		if _sleep_hold >= SLEEP_HOLD_TIME:
			_start_sleep()
	else:
		_sleep_hold = 0.0


func _start_sleep() -> void:
	var bed: Node = _seat
	_sleep_hold = 0.0
	input_enabled = false
	_waking = false
	_change_state(State.SLEEP)
	var lie: float = _play_once(&"sleepin_down", false)
	_do_sleep(bed, lie)


## Plays a one-shot animation (backwards if asked) and returns its length.
func _play_once(anim: StringName, backwards: bool) -> float:
	var frames: SpriteFrames = body_sprite.sprite_frames
	if frames == null or not frames.has_animation(anim):
		return 0.0
	body_sprite.flip_h = false
	if backwards:
		body_sprite.play_backwards(anim)
	else:
		body_sprite.play(anim)
	return SpriteSheetLoader.animation_length(frames, anim)


func _do_sleep(bed: Node, lie_time: float = 0.0) -> void:
	# Lie down (sleep-in), doze a moment, then fade.
	await get_tree().create_timer(lie_time + 0.45).timeout
	await SceneTransition.fade_out()
	GameState.heal_full()
	# Hook for future save & morning day/night clock advancement.
	slept.emit(bed)
	if bed != null and is_instance_valid(bed) and bed.has_signal(&"slept"):
		bed.emit_signal(&"slept", self)
	await get_tree().create_timer(0.18).timeout
	await SceneTransition.fade_in()
	await get_tree().create_timer(0.5).timeout
	if state != State.SLEEP:
		input_enabled = true
		return
	# Wake: sit back up (reverse sleep-in), then hop off the bed.
	_waking = true
	var wake: float = _play_once(&"sleepin_down", true)
	await get_tree().create_timer(wake + 0.1).timeout
	_waking = false
	input_enabled = true
	if state == State.SLEEP:
		_change_state(State.SIT)
		_hop_off()


func _try_start_action() -> bool:
	if _just_pressed(&"roll") and _roll_cooldown_left <= 0.0:
		_change_state(State.ROLL)
		return true
	if _just_pressed(&"attack") and GameState.has_sword and weapon != null:
		_combo_step = 0
		_change_state(State.SLASH)
		return true
	if GameState.has_shield:
		if _just_pressed(&"shield"):
			_change_state(State.SHIELD_PARRY)
			return true
		if _pressed(&"shield"):
			_change_state(State.SHIELD_HOLD)
			return true
	if _just_pressed(&"interact"):
		return _try_interact()
	return false


func _on_body_animation_finished() -> void:
	var anim: String = String(body_sprite.animation)
	if state == State.SIT and anim.begins_with("sitin") and not _leaving_seat:
		_play_state_animation(true)
		return
	if state == State.SLEEP and anim.begins_with("sleepin") and body_sprite.speed_scale > 0.0 and not _waking:
		_play_state_animation(true)
		return
	match state:
		State.IDLE:
			if anim.begins_with("idle_fidget"):
				_end_idle_fidget()
		State.ROLL:
			if _input_dir != Vector2.ZERO:
				_roll_into_move()
			else:
				_change_state(State.IDLE)
		State.RECOIL:
			_change_state(State.IDLE)
		State.SLASH:
			if _combo_queued and _combo_step < max_combo:
				_change_state(State.SLASH)
			else:
				_combo_step = 0
				_change_state(State.IDLE)


# --------------------------------------------------------------- running

func _update_run(delta: float) -> void:
	var was: bool = is_running
	var blocked: bool = not input_enabled or _dialogue_blocks() or state in [State.SLASH, State.SHIELD_HOLD, State.SHIELD_PARRY, State.HURT, State.RECOIL, State.SIT, State.SLEEP, State.BOUNCE]
	# Toggle mode: Shift is the only thing that switches running on or off.
	# Stopping, attacking, blocking, rolling, talking and doors just pause it;
	# Neo runs again as soon as he moves.
	if Settings.run_mode == Settings.RunMode.TOGGLE and _just_pressed(&"run") and not _dialogue_blocks():
		_run_toggled = not _run_toggled
	var wants: bool = _pressed(&"run") if Settings.run_mode == Settings.RunMode.HOLD else _run_toggled
	is_running = wants and not blocked and _input_dir != Vector2.ZERO
	if is_running and not was and GameState.has_dash and GameState.spend_energy(dash_energy_cost):
		_dash_left = dash_time
		_kick_dust(6, 40.0)
	_dash_left = maxf(_dash_left - delta, 0.0) if is_running else 0.0
	if is_running != was and state == State.MOVE:
		var frame: int = body_sprite.frame
		var progress: float = body_sprite.frame_progress
		_play_state_animation(true)
		body_sprite.set_frame_and_progress(frame, progress)
	if state == State.MOVE and velocity.length() > 35.0:
		_dust_left -= delta
		if _dust_left <= 0.0:
			if is_running and velocity.length() > move_speed:
				_dust_left = 0.13
				_kick_dust(3, 22.0)
			else:
				_dust_left = 0.30
				_kick_dust(randi_range(1, 2), 11.0, 0.24)


## Little puffs behind Neo's feet (walk steps, run steps, dash start).
func _kick_dust(amount: int, speed: float, life: float = 0.35) -> void:
	var back: Vector2 = -velocity.normalized() if velocity != Vector2.ZERO else -facing
	Fx.burst(get_parent(), global_position + Vector2(randf_range(-3.0, 3.0), -1.0), {
		"amount": amount, "speed": Vector2(speed * 0.4, speed), "direction": back + Vector2.UP * 0.6,
		"spread": 55.0, "lifetime": life, "size": Vector2(1, 2), "damping": 60.0,
		"colors": footstep_colors(),
	})


## Ground material under Neo's feet from the active TileMapLayer's `ground` custom data.
func ground_material() -> StringName:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return &""
	for layer_name: NodePath in [^"Features", ^"Floor", ^"Ground"]:
		var layer: TileMapLayer = scene.get_node_or_null(layer_name) as TileMapLayer
		if layer == null or layer.tile_set == null:
			continue
		var cell: Vector2i = layer.local_to_map(layer.to_local(global_position))
		var data: TileData = layer.get_cell_tile_data(cell)
		if data != null:
			var val: Variant = data.get_custom_data("ground")
			if val is String and String(val) != "":
				return StringName(String(val))
	return &""


## Dust / grass fleck colours for the ground under Neo.
func footstep_colors() -> Array:
	match ground_material():
		&"grass":
			return [Color("#6ab845"), Color("#498f34"), Color("#9ed458")]
		&"dirt":
			return [Color("#d6b370"), Color("#b38e52"), Color("#e8cc92")]
		&"wood":
			return [Color("#c9a06a"), Color("#9e7848"), Color("#e0be8c")]
		&"stone":
			return [Color("#a5aab5"), Color("#7d8290"), Color("#cfd4de")]
		_:
			return [Color("#c9b48c"), Color("#a8916b"), Color("#e2d3b0")]


# --------------------------------------------------------------- combat & interaction

func _swing_hit_active() -> bool:
	var anchor: Dictionary = _swing_anchor(body_sprite.frame)
	return int(anchor.get("vfx_frame", -1)) in ACTIVE_SWING_VFX_FRAMES


func _process_weapon_hits() -> void:
	var damage: int = weapon.damage + (weapon.final_combo_bonus if _combo_step >= max_combo else 0)
	var candidates: Array[Node] = []
	candidates.append_array(weapon_hitbox.get_overlapping_areas())
	candidates.append_array(weapon_hitbox.get_overlapping_bodies())
	for candidate: Node in candidates:
		var target: Node = _hit_target(candidate, &"take_hit")
		if target == null or target == self or target in _hit_this_swing:
			continue
		if _behind_fence(target) or not _on_my_level(target):
			continue
		_hit_this_swing.append(target)
		target.call(&"take_hit", damage, global_position)
		attack_landed.emit(target)
		var material: StringName = target.call(&"get_hit_material") if target.has_method(&"get_hit_material") else &""
		if HitMaterials.recoils(material):
			_recoil_from = body_sprite.frame
			_change_state(State.RECOIL)
			return


func _update_ground_height() -> void:
	var lv: Level = get_tree().current_scene as Level
	if lv == null:
		return
	var h: int = lv.terrain_height(global_position)
	if h >= 0:
		ground_height = h


## Enemies on another land level (a Peapod up on a plateau while Neo stands
## at the foot of its cliff) are out of the sword's reach.
func _on_my_level(target: Node) -> bool:
	var lv: Level = get_tree().current_scene as Level
	var own: Node = target.get_parent() if target is HitSurface else target
	if lv == null or not (own is Node2D) or not own.is_in_group(&"enemy"):
		return true
	return lv.height_of(own as Node2D) == ground_height


## True when a fence stands between Neo and the target: the blade stops at
## the fence (which takes the hit itself) instead of reaching through it.
func _behind_fence(target: Node) -> bool:
	if not (target is Node2D):
		return false
	var own: Node = target.get_parent() if target is HitSurface else target
	if own != null and own.is_in_group(&"fence"):
		return false
	var to: Vector2 = (target as Node2D).global_position
	if target is HitSurface:
		to = (target as HitSurface).impact_point(global_position)
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var exclude: Array[RID] = [get_rid()]
	var from: Vector2 = global_position + Vector2(0, -3)
	for i: int in 6:
		var q := PhysicsRayQueryParameters2D.create(from, to, 1, exclude)
		var hit: Dictionary = space.intersect_ray(q)
		if hit.is_empty():
			return false
		var col: Object = hit.get("collider")
		if col is Node and (col as Node).is_in_group(&"fence") and col != own:
			return true
		exclude.append(hit.get("rid"))
	return false


func _try_interact() -> bool:
	var candidates: Array[Node] = []
	candidates.append_array(interact_area.get_overlapping_areas())
	candidates.append_array(interact_area.get_overlapping_bodies())
	var best: Node = null
	var best_priority: int = -1
	var best_dist: float = INF
	for candidate: Node in candidates:
		var target: Node = _hit_target(candidate, &"interact")
		if target == null:
			continue
		var priority: int = 1 if target is Seat else 2
		var dist: float = global_position.distance_squared_to((candidate as Node2D).global_position)
		if priority > best_priority or (priority == best_priority and dist < best_dist):
			best = target
			best_priority = priority
			best_dist = dist
	if best == null:
		best = _nearest_companion()
	if best == null:
		return false
	best.call(&"interact", self)
	interacted.emit(best)
	return true


## Companions (Ari) float beside Neo rather than in front of him, so they
## answer `interact` whenever nothing else is in reach.
func _nearest_companion() -> Node:
	var best: Node = null
	var best_dist: float = companion_talk_range * companion_talk_range
	for node: Node in get_tree().get_nodes_in_group(&"companion"):
		if not node.has_method(&"interact") or not node is Node2D:
			continue
		var dist: float = global_position.distance_squared_to((node as Node2D).global_position)
		if dist <= best_dist:
			best = node
			best_dist = dist
	return best


func _hit_target(node: Node, method: StringName) -> Node:
	if node.has_method(method):
		return node
	var parent: Node = node.get_parent()
	if parent != null and parent.has_method(method):
		return parent
	return null


# --------------------------------------------------------------- facing & animation

## Zelda-style: on a diagonal, keep the current facing if it is one of the two
## pressed directions, so strafing along a wall does not flicker the sprite.
func _update_facing(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	var diagonal: bool = absf(dir.x) > DIAGONAL_THRESHOLD and absf(dir.y) > DIAGONAL_THRESHOLD
	if diagonal:
		if facing.x != 0.0 and signf(dir.x) == facing.x:
			return
		if facing.y != 0.0 and signf(dir.y) == facing.y:
			return
	face(dir)


func _dir_name() -> String:
	if facing.y < 0.0:
		return "up"
	if facing.y > 0.0:
		return "down"
	return "right"


func _state_animation_base() -> StringName:
	match state:
		State.MOVE:
			return &"run" if is_running else &"walk"
		State.ROLL:
			return &"roll"
		State.SLASH, State.RECOIL:
			return &"swing"
		State.SHIELD_HOLD:
			if shield_move_speed > 0.0 and _input_dir != Vector2.ZERO and body_sprite.sprite_frames != null 					and body_sprite.sprite_frames.has_animation(StringName("shield_walk_%s" % _dir_name())):
				return &"shield_walk"
			return &"block"
		State.SHIELD_PARRY:
			return &"parry"
		State.SIT:
			var sit_anim := StringName("sit_%s" % _dir_name())
			return &"sit" if body_sprite.sprite_frames != null and body_sprite.sprite_frames.has_animation(sit_anim) else &"idle"
		State.SLEEP:
			return &"sleep" if body_sprite.sprite_frames != null and body_sprite.sprite_frames.has_animation(&"sleep_down") else &"idle"
		State.HURT:
			var hurt_anim := StringName("hurt_%s" % _dir_name())
			return &"hurt" if body_sprite.sprite_frames != null and body_sprite.sprite_frames.has_animation(hurt_anim) else &"idle"
	return &"idle"


func _play_state_animation(restart: bool = false) -> void:
	var base: StringName = _state_animation_base()
	var dir_key: String = "down" if base == &"sleep" else _dir_name()
	var anim: StringName = StringName("%s_%s" % [base, dir_key])
	body_sprite.flip_h = facing.x < 0.0 and base != &"sleep"
	if restart or not body_sprite.is_playing() or not _same_base(body_sprite.animation, anim):
		body_sprite.stop()
		body_sprite.play(anim)
	elif body_sprite.animation != anim:
		# Same action, new direction: keep the cycle position (walk turns).
		var frame: int = body_sprite.frame
		var progress: float = body_sprite.frame_progress
		body_sprite.play(anim)
		body_sprite.set_frame_and_progress(frame, progress)
	# States borrowing the idle pose (hurt, bounce) hold it still: no blinks.
	if base == &"idle" and state != State.IDLE:
		body_sprite.pause()
	if state == State.HURT:
		body_sprite.self_modulate = Color.WHITE
		var hurt_mat := body_sprite.material as ShaderMaterial
		if hurt_mat != null:
			hurt_mat.set_shader_parameter("flash_amount", 1.0)
	_apply_sockets()


func _same_base(a: StringName, b: StringName) -> bool:
	return String(a).get_slice("_", 0) == String(b).get_slice("_", 0)


func _animation_length(base: StringName) -> float:
	var anim: StringName = StringName("%s_%s" % [base, _dir_name()])
	return SpriteSheetLoader.animation_length(body_sprite.sprite_frames, anim)


## Fires the JSON "events" of the body sheet's current frame, once per frame.
## Roll flags drive the roll; every flag is also re-emitted as `animation_event`
## (hit_on / hit_off / footstep listeners hook in there).
func _fire_frame_events() -> void:
	if body_sprite == null or body_sprite.sprite_frames == null:
		return
	var anim: StringName = body_sprite.animation
	var frame: int = body_sprite.frame
	var key: String = "%s:%d" % [anim, frame]
	if key == _last_event_key:
		return
	_last_event_key = key
	for event: String in SpriteSheetLoader.frame_events(body_sprite.sprite_frames, anim, frame):
		if state == State.ROLL and String(anim).begins_with("roll"):
			_roll_event(event)
		elif state == State.IDLE and event == "hold" and String(anim).begins_with("idle_"):
			_idle_hold()
		elif event == "footstep" and state == State.MOVE and (is_running or _dash_left > 0.0):
			_kick_dust(2, 18.0, 0.26)
		animation_event.emit(event, frame)


# --------------------------------------------------------------- layered sockets

## Positions BackSocket / HandSocket / VFX for the current body frame using
## `data/neo_socket_anchors.json`. Left reuses the right anchors mirrored.
func _apply_sockets() -> void:
	if _anchors.is_empty():
		return
	var dir: String = _dir_name()
	var flip: bool = facing.x < 0.0
	var mirror: float = -1.0 if flip else 1.0
	var frame: int = body_sprite.frame

	# Sheathed sword on the back.
	# Per-direction "visible" in the anchors JSON: the scabbard reads well on
	# the cape (facing up) but pokes out as stray fragments from the front/side.
	var back: Dictionary = _anchors["walk_back_socket"][dir]
	var show_sheathed: bool = GameState.has_sword and weapon != null \
		and state not in [State.SLASH, State.ROLL, State.RECOIL] and bool(back.get("visible", true))
	sheathed_sprite.visible = show_sheathed
	if show_sheathed:
		var dy: float = 0.0
		if state == State.MOVE:
			var bob: Array = back.get("body_dy", [])
			if not bob.is_empty():
				dy = float(bob[frame % bob.size()])
		back_socket.position = _cell_to_local(float(back["x"]), float(back["y"]) + dy, flip)
		back_socket.rotation_degrees = float(back.get("rot_deg", 0.0)) * mirror
		_layer_socket(back_socket, int(back.get("z_index", -1)))
		sheathed_sprite.flip_h = flip

	weapon_sprite.visible = false
	shield_sprite.visible = false
	if not _parry_vfx_playing:
		slash_vfx.visible = false

	if state == State.SLASH or state == State.RECOIL:
		var hand: Dictionary = _swing_anchor(frame)
		if hand.is_empty():
			return
		hand_socket.position = _cell_to_local(float(hand["x"]), float(hand["y"]), flip)
		_layer_socket(hand_socket, int(hand.get("z_index", 1)))
		weapon_sprite.visible = true
		weapon_sprite.flip_h = flip
		weapon_sprite.rotation_degrees = float(hand["rot_deg"]) * mirror
		var vfx_frame: int = int(hand.get("vfx_frame", -1))
		if vfx_frame >= 0 and state == State.SLASH:
			var vfx_xy: Array = hand.get("vfx_xy", [32, 32])
			slash_vfx.visible = true
			slash_vfx.animation = &"slash"
			slash_vfx.frame = vfx_frame
			slash_vfx.position = _cell_to_local(float(vfx_xy[0]), float(vfx_xy[1]), flip) - hand_socket.position
			slash_vfx.rotation_degrees = float(hand.get("vfx_rot", 0.0)) * mirror
			slash_vfx.flip_h = flip
			slash_vfx.flip_v = bool(hand.get("vfx_flip_v", false))
	elif state == State.SHIELD_HOLD or state == State.SHIELD_PARRY:
		var idx: int = 1 if state == State.SHIELD_PARRY else 0
		var shield: Dictionary = _anchors["block_shield_socket"][dir][idx]
		hand_socket.position = _cell_to_local(float(shield["x"]), float(shield["y"]), flip)
		_layer_socket(hand_socket, int(shield.get("z_index", 1)))
		shield_sprite.visible = true
		shield_sprite.frame = int(shield.get("frame", 0))
		shield_sprite.flip_h = flip


## Puts a socket in front of (z > 0) or behind (z <= 0) Neo's body by
## draw order inside the Player, never by z_index: a z_index lifts the sword
## above every Y-sorted prop, so it showed through the forge and trees.
func _layer_socket(socket: Node2D, z: int) -> void:
	socket.z_index = 0
	var body_idx: int = body_sprite.get_index()
	var idx: int = socket.get_index()
	if (z > 0 and idx < body_idx) or (z <= 0 and idx > body_idx):
		move_child(socket, body_idx)


func _swing_anchor(frame: int) -> Dictionary:
	var list: Array = _anchors.get("swing_hand_socket", {}).get(_dir_name(), [])
	if list.is_empty():
		return {}
	return list[clampi(frame, 0, list.size() - 1)]


## Converts a pixel inside a 64x64 cell to a position relative to Neo's feet.
func _cell_to_local(x: float, y: float, flip: bool) -> Vector2:
	var px: float = _cell_size.x - x if flip else x
	return Vector2(px - _pivot_foot.x, y - _pivot_foot.y)


# --------------------------------------------------------------- visuals setup

func _setup_vfx() -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(frames, &"slash", slash_vfx_sheet, slash_vfx_cell, 4, 0, 15.0, false)
	SpriteSheetLoader.add_grid_animation(frames, &"parry", parry_vfx_sheet, parry_vfx_cell, 4, 0, 16.0, false)
	slash_vfx.sprite_frames = frames
	slash_vfx.animation = &"slash"
	slash_vfx.visible = false
	slash_vfx.animation_finished.connect(_on_vfx_finished)


func _play_parry_vfx() -> void:
	_parry_vfx_playing = true
	slash_vfx.visible = true
	slash_vfx.position = Vector2.ZERO
	slash_vfx.rotation = 0.0
	slash_vfx.flip_h = false
	slash_vfx.flip_v = false
	slash_vfx.modulate = Color.WHITE
	slash_vfx.play(&"parry")


func _on_vfx_finished() -> void:
	if slash_vfx.animation == &"parry":
		_parry_vfx_playing = false
		slash_vfx.visible = false
		slash_vfx.modulate = weapon.vfx_tint if weapon != null else Color.WHITE


func _setup_shadow() -> void:
	var w: int = shadow_size.x
	var h: int = shadow_size.y
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var shadow_color := Color("#181822", 0.35)
	for y: int in h:
		for x: int in w:
			var nx: float = (x + 0.5 - w / 2.0) / (w / 2.0)
			var ny: float = (y + 0.5 - h / 2.0) / (h / 2.0)
			if nx * nx + ny * ny <= 1.0:
				img.set_pixel(x, y, shadow_color)
	shadow_sprite.texture = ImageTexture.create_from_image(img)
	shadow_sprite.position = Vector2(0, -1)


func _update_blink() -> void:
	var blinking: bool = _invulnerable_left > 0.0 and state != State.ROLL
	modulate.a = (0.35 if fmod(_invulnerable_left, 0.12) < 0.06 else 1.0) if blinking else 1.0


func _on_equipment_changed(_item: StringName, _owned: bool) -> void:
	_apply_sockets()


# --------------------------------------------------------------- helpers

func _just_pressed(action: StringName) -> bool:
	return input_enabled and not _dialogue_blocks() and Input.is_action_just_pressed(action)


## The key press that closes a conversation must not also swing or interact.
func _dialogue_blocks() -> bool:
	var dialogue: Node = get_node_or_null(^"/root/Dialogue")
	return dialogue != null and bool(dialogue.call(&"blocks_input"))


func _pressed(action: StringName) -> bool:
	return input_enabled and Input.is_action_pressed(action)


func _vec2(value: Variant) -> Vector2:
	var arr: Array = value
	return Vector2(float(arr[0]), float(arr[1]))
