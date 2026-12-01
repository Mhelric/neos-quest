class_name Ambient
extends Node2D
## Ambient life (reboot plan 14.2, task C4): butterflies that wander, birds that
## fly off when Neo gets close, leaves falling from crowns, water sparkles and
## grass rustles. Art comes from the A5 pack and its manifest.json.
##
## Set the exported spots before adding the node. With no art it does nothing.

const ASSET_DIR: String = "res://assets/sprites/ambient_16px/"
const Z_AIR: int = 6
const FLEE_RANGE: float = 40.0
const BIRD_RETURN_RANGE: float = 80.0

## Butterfly home points, bird ground spots, points leaves fall from (under a
## crown), open-water points and grass tuft feet.
var butterfly_homes: Array[Vector2] = []
var bird_spots: Array[Vector2] = []
var leaf_sources: Array[Vector2] = []
var water_points: Array[Vector2] = []
var grass_points: Array[Vector2] = []
var bird_return_delay: Vector2 = Vector2(12.0, 20.0)
var leaf_every: Vector2 = Vector2(1.5, 4.0)
var sparkle_every: Vector2 = Vector2(0.5, 1.6)
var rustle_every: Vector2 = Vector2(2.0, 5.0)

## {node, state: "ground" / "takeoff" / "fly" / "gone", spot, vel, timer}.
var birds: Array[Dictionary] = []
var butterflies: Array[Dictionary] = []
var leaves: Array[Dictionary] = []

var _manifest: Dictionary = {}
var _textures: Dictionary = {}
var _frames_cache: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _time: float = 0.0
var _leaf_t: float = 0.0
var _sparkle_t: float = 0.0
var _rustle_t: float = 0.0
var _walk_rustle_cd: float = 0.0


func _ready() -> void:
	y_sort_enabled = true
	_rng.seed = 23
	if not _load_art():
		set_process(false)
		return
	for i: int in butterfly_homes.size():
		var variant: int = i % int(_manifest["butterfly"].get("variants", 1))
		var s: AnimatedSprite2D = _sprite("butterfly", "fly", butterfly_homes[i], variant)
		s.z_index = Z_AIR
		butterflies.append({"node": s, "home": butterfly_homes[i], "phase": _rng.randf() * TAU})
	for spot: Vector2 in bird_spots:
		var s: AnimatedSprite2D = _sprite("bird", "hop", spot)
		s.flip_h = _rng.randf() < 0.5
		s.pause()
		birds.append({"node": s, "state": "ground", "spot": spot, "vel": Vector2.ZERO,
				"timer": _rng.randf_range(0.5, 2.5)})
	_leaf_t = _next(leaf_every)
	_sparkle_t = _next(sparkle_every)
	_rustle_t = _next(rustle_every)


func has_art() -> bool:
	return not _manifest.is_empty()


func _load_art() -> bool:
	if not FileAccess.file_exists(ASSET_DIR + "manifest.json"):
		return false
	_manifest = SpriteSheetLoader.load_json(ASSET_DIR + "manifest.json")
	for key: String in _manifest:
		if not key.begins_with("_"):
			_textures[key] = load(ASSET_DIR + String(_manifest[key]["file"])) as Texture2D
	return true


func _next(span: Vector2) -> float:
	return _rng.randf_range(span.x, span.y)


func _frames(key: String, variant: int) -> SpriteFrames:
	var cache_key: String = "%s:%d" % [key, variant]
	if _frames_cache.has(cache_key):
		return _frames_cache[cache_key]
	var spec: Dictionary = _manifest[key]
	var cell := Vector2(spec["cell"][0], spec["cell"][1])
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	for anim: String in spec["anims"]:
		var a: Dictionary = spec["anims"][anim]
		sf.add_animation(anim)
		sf.set_animation_speed(anim, float(a["fps"]))
		sf.set_animation_loop(anim, bool(a["loop"]))
		for i: int in int(a["frames"]):
			var at := AtlasTexture.new()
			at.atlas = _textures[key]
			at.region = Rect2(Vector2(i, int(a["row"]) + variant) * cell, cell)
			sf.add_frame(anim, at)
	_frames_cache[cache_key] = sf
	return sf


func _sprite(key: String, anim: String, pos: Vector2, variant: int = 0) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.name = key.to_pascal_case()
	s.sprite_frames = _frames(key, variant)
	s.centered = false
	var pivot: Array = _manifest[key]["pivot"]
	s.offset = -Vector2(pivot[0], pivot[1])
	s.position = pos
	add_child(s, true)
	s.play(anim)
	return s


## A one-shot effect that frees itself.
func _burst(key: String, anim: String, pos: Vector2, z: int) -> void:
	var s: AnimatedSprite2D = _sprite(key, anim, pos)
	s.z_index = z
	s.animation_finished.connect(s.queue_free)


func rustle(pos: Vector2) -> void:
	if has_art():
		_burst("grass_rustle", "burst", pos, 1)


func _process(delta: float) -> void:
	_time += delta
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	var neo := Vector2(INF, INF) if player == null else to_local(player.global_position)
	for b: Dictionary in butterflies:
		_move_butterfly(b, neo)
	for b: Dictionary in birds:
		_move_bird(b, neo, delta)
	_move_leaves(delta)
	_leaf_t -= delta
	if _leaf_t <= 0.0 and not leaf_sources.is_empty():
		_leaf_t = _next(leaf_every)
		_drop_leaf(leaf_sources[_rng.randi() % leaf_sources.size()])
	_sparkle_t -= delta
	if _sparkle_t <= 0.0 and not water_points.is_empty():
		_sparkle_t = _next(sparkle_every)
		_burst("water_sparkle", "blink", water_points[_rng.randi() % water_points.size()].round(), -8)
	_rustle_t -= delta
	if _rustle_t <= 0.0 and not grass_points.is_empty():
		_rustle_t = _next(rustle_every)
		rustle(grass_points[_rng.randi() % grass_points.size()])
	# Neo kicks up blades when he walks through a tuft.
	_walk_rustle_cd -= delta
	var velocity: Variant = null if player == null else player.get(&"velocity")
	if _walk_rustle_cd <= 0.0 and velocity is Vector2 and (velocity as Vector2).length() > 15.0:
		for p: Vector2 in grass_points:
			if neo.distance_to(p) < 9.0:
				_walk_rustle_cd = 0.3
				rustle(p)
				break


## A slow figure-of-eight around home that leans away from Neo.
func _move_butterfly(b: Dictionary, neo: Vector2) -> void:
	var s: AnimatedSprite2D = b["node"]
	var home: Vector2 = b["home"]
	var t: float = _time + float(b["phase"])
	var target: Vector2 = home + Vector2(sin(t * 0.7) * 18.0, sin(t * 1.4) * 8.0 + sin(t * 5.0) * 2.0)
	var away: Vector2 = target - (neo + Vector2(0, -10))
	if away.length() < 28.0:
		target += away.normalized() * (28.0 - away.length())
	s.position = s.position.lerp(target, 0.08)


func _move_bird(b: Dictionary, neo: Vector2, delta: float) -> void:
	var s: AnimatedSprite2D = b["node"]
	var spot: Vector2 = b["spot"]
	b["timer"] = float(b["timer"]) - delta
	match String(b["state"]):
		"ground":
			if neo.distance_to(s.position) < FLEE_RANGE:
				var side: float = 1.0 if s.position.x >= neo.x else -1.0
				b["state"] = "takeoff"
				b["vel"] = Vector2(side * 55.0, -45.0)
				s.flip_h = side < 0.0
				s.z_index = Z_AIR
				s.play(&"takeoff")
			elif float(b["timer"]) <= 0.0:
				# A small hop, now and then turning round.
				b["timer"] = _rng.randf_range(0.8, 2.8)
				if _rng.randf() < 0.3:
					s.flip_h = not s.flip_h
				var step: float = -3.0 if s.flip_h else 3.0
				if absf(s.position.x + step - spot.x) > 14.0:
					s.flip_h = not s.flip_h
					step = -step
				s.play(&"hop")
				s.frame = 0
				s.position.x += step
				get_tree().create_timer(0.28).timeout.connect(_settle.bind(s))
		"takeoff":
			s.position += (b["vel"] as Vector2) * delta * 0.5
			if not s.is_playing() or s.animation != &"takeoff":
				b["state"] = "fly"
				b["timer"] = 2.5
				s.play(&"fly")
		"fly":
			s.position += (b["vel"] as Vector2) * delta
			if float(b["timer"]) <= 0.0:
				b["state"] = "gone"
				b["timer"] = _next(bird_return_delay)
				s.visible = false
		"gone":
			if float(b["timer"]) <= 0.0 and neo.distance_to(spot) > BIRD_RETURN_RANGE:
				b["state"] = "ground"
				b["timer"] = 1.0
				s.position = spot
				s.z_index = 0
				s.visible = true
				_settle(s)


func _settle(s: AnimatedSprite2D) -> void:
	if is_instance_valid(s) and s.animation == &"hop":
		s.stop()
	elif is_instance_valid(s) and s.z_index == 0:
		s.animation = &"hop"
		s.stop()


func _drop_leaf(from: Vector2) -> void:
	var start: Vector2 = from + Vector2(_rng.randf_range(-10, 10), _rng.randf_range(-3, 3))
	var s: AnimatedSprite2D = _sprite("falling_leaf", "tumble", start)
	s.z_index = Z_AIR
	leaves.append({"node": s, "start": start, "age": 0.0})


func _move_leaves(delta: float) -> void:
	for i: int in range(leaves.size() - 1, -1, -1):
		var leaf: Dictionary = leaves[i]
		var s: AnimatedSprite2D = leaf["node"]
		var age: float = float(leaf["age"]) + delta
		leaf["age"] = age
		s.position = (leaf["start"] as Vector2) + Vector2(sin(age * 3.0) * 5.0, age * 11.0)
		s.modulate.a = clampf((3.2 - age) * 2.0, 0.0, 1.0)
		if age >= 3.2:
			s.queue_free()
			leaves.remove_at(i)
