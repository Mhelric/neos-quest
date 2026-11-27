class_name AriCompanion
extends Node2D
## Ari, the Whisp companion. Floats over Neo's shoulder (on the side away
## from where he faces), talks when Neo presses `interact` near her and
## comments on what happens around them ("barks").
##
## The origin is the ground point under her; the sprite hovers above it so
## she Y-sorts like everything else and keeps a shadow on the floor.
## Her lines live in data/dialogue/ari.json (see DialogueBook).

signal arrived

const DIALOGUE_PATH: String = "res://data/dialogue/ari.json"
const SPEAKER_ID: String = "ari"
## Her sprite's z_index: above everything in the world (prompts use 20).
const ABOVE_ALL_Z: int = 30

enum Mode { FOLLOW, SCRIPTED }

@export_file("*.json") var animations_path: String = "res://data/ari_whisp_animations.json"
## Scales her shoulder-follow offsets (1 = 64 px Neo, about 0.5 for the 16 px Neo).
@export var follow_scale: float = 1.0
@export var shadow_size: Vector2i = Vector2i(16, 5)
## Off for the 16 px build until the pixel dialogue box exists (R2): the
## 1080p bubbles would cover the 320x180 view. She reacts with a mood instead.
@export var speech_enabled: bool = true
@export var hover_height: float = 30.0
@export var bob_amount: float = 2.5
@export var follow_sharpness: float = 4.0
@export var dash_distance: float = 140.0
@export var bark_cooldown: float = 8.0
@export var idle_bark_time: float = 20.0
@export var enemy_near_range: float = 200.0
@export var prop_near_range: float = 72.0
## Soft light around Ari (stronger in dark rooms thanks to CanvasModulate).
@export var glow_energy: float = 0.3

var mode: Mode = Mode.FOLLOW
var book: DialogueBook = DialogueBook.new(DIALOGUE_PATH, "ari")

var _player: Player
var _dir: String = "down"
var _anim: String = "idle"
var _mood_anim: String = ""
var _bob_time: float = 0.0
var _last_pos: Vector2
var _bark_left: float = 0.0
var _still_time: float = 0.0
var _scan_left: float = 0.0
var _fly_target: Vector2
var _fly_speed: float = 0.0
var _hop: float = 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var shadow: Sprite2D = $Shadow
@onready var glow: PointLight2D = $Glow


func _ready() -> void:
	add_to_group(&"companion")
	# She flies: always drawn over every prop, tree, wall and character (her
	# shadow stays on the ground).
	sprite.z_index = ABOVE_ALL_Z
	sprite.sprite_frames = SpriteSheetLoader.build_directional(animations_path)
	sprite.animation_finished.connect(_on_animation_finished)
	shadow.texture = ShadowTexture.get_ellipse(shadow_size)
	glow.texture = _glow_texture()
	_last_pos = global_position
	_play("idle")
	Dialogue.line_started.connect(_on_line_started)
	Dialogue.finished.connect(_on_talk_finished)
	SceneTransition.scene_ready.connect(_on_scene_ready)
	GameState.health_changed.connect(_on_health_changed)
	GameState.sols_changed.connect(func(_a: int) -> void: _try_bark(&"sols", 0.35))
	_bind_player()


func _process(delta: float) -> void:
	if not is_instance_valid(_player):
		_bind_player()
	_bob_time += delta
	match mode:
		Mode.FOLLOW:
			_follow(delta)
		Mode.SCRIPTED:
			_fly(delta)
	var moved: Vector2 = global_position - _last_pos
	_last_pos = global_position
	var speed: float = moved.length() / maxf(delta, 0.0001)
	if not Dialogue.is_talking():
		_update_animation(moved, speed)
	sprite.position.y = -hover_height - _hop + sin(_bob_time * 3.2) * bob_amount
	sprite.position = sprite.position.round()
	glow.position = sprite.position
	glow.energy = glow_energy + 0.06 * sin(_bob_time * 2.0)
	if get_tree().paused:
		return
	_bark_left = maxf(0.0, _bark_left - delta)
	_watch_idle(delta)
	_scan_left -= delta
	if _scan_left <= 0.0:
		_scan_left = 1.0
		_connect_enemies()


# --------------------------------------------------------------- talking

## Called by Neo's `interact` (he picks the nearest companion when nothing
## else is in front of him).
func interact(player: Player) -> void:
	if Dialogue.is_talking() or mode != Mode.FOLLOW:
		return
	player.face(global_position - player.global_position)
	if not speech_enabled:
		_set_mood("happy")
		return
	var lines: Array = book.pick_talk(context())
	if lines.is_empty():
		return
	Dialogue.talk(self, lines, SPEAKER_ID)


## Plays a scripted conversation by id (e.g. "intro").
func talk_id(id: String) -> void:
	Dialogue.talk(self, book.get_talk(id), SPEAKER_ID)


## What Ari can see right now, for DialogueBook `when` checks.
func context() -> Dictionary:
	var level: Level = get_tree().current_scene as Level
	var ctx: Dictionary = {
		"area": String(level.area_id) if level != null else "",
		"health": GameState.health,
		"enemies_near": false,
		"near": [],
	}
	if not is_instance_valid(_player):
		return ctx
	var origin: Vector2 = _player.global_position
	for enemy: Node in get_tree().get_nodes_in_group(&"enemy"):
		if enemy is Node2D and _is_alive(enemy) and origin.distance_to((enemy as Node2D).global_position) <= enemy_near_range:
			ctx["enemies_near"] = true
			break
	# Only the closest prop counts, so Ari talks about what Neo stands at.
	var near: Array = []
	var best: float = prop_near_range
	if get_tree().current_scene != null:
		for child: Node in get_tree().current_scene.get_children():
			if child == _player or child == self or not child is Node2D:
				continue
			var dist: float = origin.distance_to((child as Node2D).global_position)
			if dist <= best:
				best = dist
				near = [_base_name(child.name)]
	ctx["near"] = near
	return ctx


func bark(event: StringName) -> bool:
	if not speech_enabled or not Settings.ari_chatter or Dialogue.is_talking() or mode != Mode.FOLLOW:
		return false
	var b: Dictionary = book.pick_bark(String(event), context())
	if b.is_empty():
		return false
	_bark_left = bark_cooldown
	_set_mood(String(b.get("mood", "idle")))
	Dialogue.bark(self, String(b.get("text", "")))
	return true


func _try_bark(event: StringName, chance: float = 1.0) -> void:
	if _bark_left > 0.0 or randf() > chance:
		return
	bark(event)


func _on_line_started(speaker: Node2D, line: Dictionary) -> void:
	if speaker != self:
		return
	if is_instance_valid(_player):
		_dir = _dir_for(_player.global_position - global_position)
	_set_mood(String(line.get("mood", "idle")))


func _on_talk_finished(speaker: Node2D) -> void:
	if speaker == self:
		_mood_anim = ""
		_bark_left = bark_cooldown


## Maps a portrait mood onto Ari's sprite: angry = scold, surprised = glow,
## happy = a little hop, embarrassed = a shy wobble.
func _set_mood(mood: String) -> void:
	mood = Portraits.normalize_mood(mood)
	match mood:
		"angry":
			_mood_anim = "scold"
		"surprised":
			_mood_anim = "glow"
		_:
			_mood_anim = ""
	_play(_mood_anim if _mood_anim != "" else "idle", true)
	if mood == "happy":
		var t: Tween = create_tween()
		t.tween_property(self, "_hop", 6.0, 0.1)
		t.tween_property(self, "_hop", 0.0, 0.18)
	elif mood == "embarrassed":
		var t: Tween = create_tween()
		t.tween_property(sprite, "rotation", 0.12, 0.08)
		t.tween_property(sprite, "rotation", -0.12, 0.12)
		t.tween_property(sprite, "rotation", 0.0, 0.08)
	elif mood == "sad":
		var t: Tween = create_tween()
		t.tween_property(self, "_hop", -3.0, 0.25)
		t.tween_property(self, "_hop", 0.0, 0.4)


# --------------------------------------------------------------- movement

## Flies to `target` (global) in SCRIPTED mode and emits `arrived`.
func fly_to(target: Vector2, speed: float = 170.0) -> void:
	mode = Mode.SCRIPTED
	_fly_target = target
	_fly_speed = speed


func start_following() -> void:
	mode = Mode.FOLLOW


func snap_to_player() -> void:
	if not is_instance_valid(_player):
		_bind_player()
	if is_instance_valid(_player):
		global_position = _follow_target()
		_last_pos = global_position


func _follow(delta: float) -> void:
	if not is_instance_valid(_player):
		return
	var target: Vector2 = _follow_target()
	var far: bool = global_position.distance_to(target) > dash_distance
	var k: float = follow_sharpness * (2.2 if far else 1.0)
	global_position = global_position.lerp(target, 1.0 - exp(-k * delta))


func _fly(delta: float) -> void:
	if _fly_speed <= 0.0:
		return
	var to: Vector2 = _fly_target - global_position
	var step: float = _fly_speed * delta
	if to.length() <= step:
		global_position = _fly_target
		_fly_speed = 0.0
		arrived.emit()
		return
	global_position += to.normalized() * step


## Over the shoulder away from Neo's facing, slightly behind him (or perched
## on the table/bed while Neo is seated).
func _follow_target() -> Vector2:
	if is_instance_valid(_player) and (_player.state == Player.State.SIT or _player.state == Player.State.SLEEP):
		var seat: Node = _player.current_seat()
		if seat != null and is_instance_valid(seat) and seat.has_method(&"ari_perch_position"):
			return seat.call(&"ari_perch_position")
	var offset: Vector2
	match _player.facing:
		Vector2.UP:
			offset = Vector2(22, 12)
		Vector2.RIGHT:
			offset = Vector2(-24, -10)
		Vector2.LEFT:
			offset = Vector2(24, -10)
		_:
			offset = Vector2(-22, -14)
	var target: Vector2 = _player.global_position + offset * follow_scale
	# Her shoulder spot is over furniture or a wall (the bed, a counter): take
	# the other shoulder so she isn't drawn behind it.
	if _blocked(target):
		var other: Vector2 = _player.global_position + Vector2(-offset.x, offset.y) * follow_scale
		if not _blocked(other):
			return other
	return target


func _blocked(point: Vector2) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = point
	q.collision_mask = 1
	for hit: Dictionary in get_world_2d().direct_space_state.intersect_point(q, 4):
		if hit.get("collider") is StaticBody2D:
			return true
	return false


func _update_animation(moved: Vector2, speed: float) -> void:
	if speed > 12.0:
		_dir = _dir_for(moved)
	elif is_instance_valid(_player) and mode == Mode.FOLLOW:
		_dir = _dir_for(_player.facing)
	var anim: String = "idle"
	if speed > 260.0:
		anim = "dash"
	elif speed > 25.0:
		anim = "fly"
	if _mood_anim != "" and anim == "idle":
		anim = _mood_anim
	elif anim != "idle":
		_mood_anim = ""
	_play(anim)


func _play(anim: String, restart: bool = false) -> void:
	var key: StringName = StringName("%s_%s" % [anim, "right" if _dir == "left" else _dir])
	sprite.flip_h = _dir == "left"
	if not sprite.sprite_frames.has_animation(key):
		return
	if sprite.animation != key or restart or not sprite.is_playing():
		if sprite.animation == key and not restart and anim == "glow":
			return
		sprite.play(key)
	_anim = anim


func _on_animation_finished() -> void:
	if _anim == "glow":
		_mood_anim = ""
		_play("idle")


func _dir_for(v: Vector2) -> String:
	if v == Vector2.ZERO:
		return _dir
	if absf(v.x) > absf(v.y):
		return "right" if v.x > 0.0 else "left"
	return "down" if v.y > 0.0 else "up"


# --------------------------------------------------------------- events

func _bind_player() -> void:
	var p: Player = get_tree().get_first_node_in_group(&"player") as Player
	if p == null or p == _player:
		return
	_player = p
	_player.hurt.connect(func(_d: int) -> void: _try_bark(&"hurt", 0.6))
	_player.parried.connect(func(_s: Vector2) -> void:
		_bark_left = 0.0
		_try_bark(&"parry", 0.8))
	_player.sat_down.connect(_on_player_sat)
	_player.slept.connect(_on_player_slept)


func _on_player_sat(seat: Node) -> void:
	if not speech_enabled or mode != Mode.FOLLOW or Dialogue.is_talking() or seat == null:
		return
	var talk_name: String = String(seat.get(&"react_talk_id"))
	if talk_name == "":
		return
	var flag := StringName("dlg_ari_%s" % talk_name)
	if GameState.has_flag(flag):
		return
	var lines: Array = book.get_talk(talk_name)
	if lines.is_empty():
		return
	GameState.set_flag(flag)
	Dialogue.talk(self, lines, SPEAKER_ID)


func _on_player_slept(_seat: Node) -> void:
	get_tree().create_timer(0.6).timeout.connect(func() -> void:
		if is_inside_tree() and mode == Mode.FOLLOW:
			_bark_left = 0.0
			_try_bark(&"slept", 1.0))


func _on_scene_ready(_spawn: StringName) -> void:
	_bind_player()
	snap_to_player()
	_bark_left = 0.0
	var level: Level = get_tree().current_scene as Level
	if level != null and level.area_id != &"":
		get_tree().create_timer(0.9).timeout.connect(func() -> void:
			if is_inside_tree():
				_try_bark(StringName("enter_%s" % level.area_id), 0.6))


func _on_health_changed(current: int, _maximum: int) -> void:
	if current > 0 and current <= 2:
		_bark_left = 0.0
		_try_bark(&"low_health")


func _watch_idle(delta: float) -> void:
	if not is_instance_valid(_player) or mode != Mode.FOLLOW:
		return
	if _player.velocity.length() > 1.0 or _player.state != Player.State.IDLE:
		_still_time = 0.0
		return
	_still_time += delta
	if _still_time >= idle_bark_time:
		_still_time = 0.0
		_try_bark(&"idle")


func _connect_enemies() -> void:
	for enemy: Node in get_tree().get_nodes_in_group(&"enemy"):
		if enemy.has_signal(&"defeated") and not enemy.is_connected(&"defeated", _on_enemy_defeated):
			enemy.connect(&"defeated", _on_enemy_defeated)


func _on_enemy_defeated() -> void:
	_try_bark(&"enemy_defeated", 0.7)


func _is_alive(enemy: Node) -> bool:
	if enemy.has_method(&"is_defeated"):
		return not bool(enemy.call(&"is_defeated"))
	return not enemy.is_queued_for_deletion()


static func _base_name(n: StringName) -> String:
	var s: String = String(n)
	while s.length() > 1 and s[s.length() - 1].is_valid_int():
		s = s.substr(0, s.length() - 1)
	return s


static func _glow_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 96
	tex.height = 96
	return tex
