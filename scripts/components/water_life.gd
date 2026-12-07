class_name WaterLife
extends Node2D
## Brings a body of water to life (16 px art, assets/tilesets/water_16px/):
## lily pads, drifting leaves and petals, fish shadows under the surface,
## ripples, sun sparkles and reeds in the shallows.
##
## Point `layer_path` at the TileMapLayer that holds the water. Cells whose
## "ground" custom data is "water" are open water (where things float);
## "shore" cells are the partial edge tiles (where reeds grow).
##
## The static helpers `splash()`, `ripple()` and `make_wake()` are the
## effects for entering and swimming through water.

const WATER_TEX: Texture2D = preload("res://assets/tilesets/water_16px/water_lively_16.png")
const LEAF_TEX: Texture2D = preload("res://assets/tilesets/water_16px/anim_leaf_drift_4f.png")
const LILY_TEX: Texture2D = preload("res://assets/tilesets/water_16px/anim_lilypad_4f.png")
const RIPPLE_TEX: Texture2D = preload("res://assets/tilesets/water_16px/anim_ripple_6f.png")
const SPLASH_TEX: Texture2D = preload("res://assets/tilesets/water_16px/anim_splash_6f.png")
const WAKE_TEX: Texture2D = preload("res://assets/tilesets/water_16px/anim_swim_wake_4f.png")
const FISH_TEX: Texture2D = preload("res://assets/tilesets/water_16px/anim_fish_shadow_4f.png")
const REEDS_TEX: Texture2D = preload("res://assets/tilesets/water_16px/anim_reeds_4f.png")
const SPARKLE_TEX: Texture2D = preload("res://assets/tilesets/water_16px/anim_sparkle_4f.png")

## Draw order: just above the ground layer (z -10), below Neo.
const Z_SURFACE: int = -9

@export var layer_path: NodePath
@export var lily_pads: int = 5
@export var leaves: int = 5
@export var fish: int = 2
## Share of mostly-water shore cells that get a clump of reeds.
@export_range(0.0, 1.0) var reed_chance: float = 0.2
## Seconds between random ripples / sparkles (min, max).
@export var ripple_every: Vector2 = Vector2(0.8, 2.4)
@export var sparkle_every: Vector2 = Vector2(0.4, 1.4)
@export var leaf_speed: float = 4.0
@export var fish_speed: float = 12.0
## Open-water cells a shore tile must touch to grow reeds (small ponds need 1).
@export var reed_min_water: int = 2
## Areas (this node's space) where nothing spawns or drifts, e.g. around a
## waterfall. Set it before the node is added to the tree.
var keep_clear: Array[Rect2] = []

var _layer: TileMapLayer
var _open: Array[Vector2i] = []
var _open_set: Dictionary = {}
var _shore: Array[Vector2i] = []
var _rng := RandomNumberGenerator.new()
var _leaves: Array[Dictionary] = []
var _fish: Array[Dictionary] = []
var _ripple_t: float = 0.0
var _sparkle_t: float = 0.0


func _ready() -> void:
	# Levels usually paint their tiles in their own _ready, which runs after
	# this child's: wait a frame so the water is there.
	_setup.call_deferred()


func _setup() -> void:
	_layer = get_node_or_null(layer_path) as TileMapLayer
	if _layer == null:
		push_warning("WaterLife: layer_path does not point at a TileMapLayer")
		set_process(false)
		return
	_rng.seed = 7
	for cell: Vector2i in _layer.get_used_cells():
		var td: TileData = _layer.get_cell_tile_data(cell)
		if td == null:
			continue
		var ground: String = str(td.get_custom_data("ground"))
		if ground == "water":
			_open.append(cell)
			_open_set[cell] = true
		elif ground == "shore":
			_shore.append(cell)
	# Reeds only grow where the shore tile is mostly water (3 water corners).
	_shore = _shore.filter(func(c: Vector2i) -> bool: return _water_neighbours(c) >= reed_min_water)
	_open = _open.filter(func(c: Vector2i) -> bool: return not _is_cleared(_cell_center(c), 8.0))
	_shore = _shore.filter(func(c: Vector2i) -> bool: return not _is_cleared(_cell_center(c), 8.0))
	for c: Vector2i in _open_set.keys():
		if _is_cleared(_cell_center(c), 8.0):
			_open_set.erase(c)
	if _open.is_empty():
		set_process(false)
		return
	_spawn_reeds()
	_spawn_lily_pads()
	for i: int in leaves:
		_spawn_leaf(i % 3)
	for i: int in fish:
		_spawn_fish()
	_ripple_t = _rng.randf_range(ripple_every.x, ripple_every.y)
	_sparkle_t = _rng.randf_range(sparkle_every.x, sparkle_every.y)


func _process(delta: float) -> void:
	for leaf: Dictionary in _leaves:
		_drift_leaf(leaf, delta)
	for f: Dictionary in _fish:
		_swim_fish(f, delta)
	_ripple_t -= delta
	if _ripple_t <= 0.0:
		_ripple_t = _rng.randf_range(ripple_every.x, ripple_every.y)
		ripple(self, _random_open_point())
	_sparkle_t -= delta
	if _sparkle_t <= 0.0:
		_sparkle_t = _rng.randf_range(sparkle_every.x, sparkle_every.y)
		_one_shot(self, SPARKLE_TEX, Vector2i(8, 8), 0, 4, 8.0, _random_open_point(), Z_SURFACE)


## True when `pos` (in this node's space) is over open water.
func is_open_water(pos: Vector2) -> bool:
	return _open_set.has(_cell_at(pos))


## True when a sprite with half-width `radius` at `pos` would reach into a
## keep_clear area.
func _is_cleared(pos: Vector2, radius: float = 0.0) -> bool:
	for r: Rect2 in keep_clear:
		if r.grow(radius - 0.5).has_point(pos):
			return true
	return false


# ------------------------------------------------------- tileset helpers

## Adds water_lively_16.png to `ts` as an animated atlas source (4 frames per
## tile, 0.32 s each) and returns its source id. `ts` needs a "ground"
## custom data layer (TYPE_STRING): grass for corner index 0, shore for the
## edge tiles (1-14), water for open water (15 and row 4).
static func add_lively_source(ts: TileSet, source_id: int = -1) -> int:
	var src := TileSetAtlasSource.new()
	src.texture = WATER_TEX
	src.texture_region_size = Vector2i(16, 16)
	var id: int = ts.add_source(src, source_id)
	var has_ground: bool = false
	for i: int in ts.get_custom_data_layers_count():
		if ts.get_custom_data_layer_name(i) == "ground":
			has_ground = true
	for idx: int in 20:
		var coords := Vector2i((idx % 4) * 4, idx / 4)
		src.create_tile(coords)
		src.set_tile_animation_columns(coords, 4)
		src.set_tile_animation_frames_count(coords, 4)
		for f: int in 4:
			src.set_tile_animation_frame_duration(coords, f, 0.32)
		if has_ground:
			var kind: String = "grass" if idx == 0 else ("water" if idx >= 15 else "shore")
			src.get_tile_data(coords, 0).set_custom_data("ground", kind)
	return id


## Atlas coords in the lively source for a cell with 16-corner index `idx`
## (bit 1 NW, 2 NE, 4 SW, 8 SE). Open water mixes the A/B/C/D variants by a
## hash of the cell so neighbours don't shimmer in step.
static func tile_for(idx: int, cell: Vector2i) -> Vector2i:
	if idx != 15:
		return Vector2i((idx % 4) * 4, idx / 4)
	var h: int = absi(hash(cell)) % 10
	var variant: int = 1 if h < 3 else (2 if h < 5 else (3 if h < 7 else 0))
	return Vector2i(variant * 4, 4)


# ------------------------------------------------------------- effects

## The splash when Neo jumps or wades into water. `pos` is the water line at
## his feet, in `parent`'s space.
static func splash(parent: Node, pos: Vector2) -> void:
	var s: AnimatedSprite2D = _one_shot(parent, SPLASH_TEX, Vector2i(32, 32), 0, 6, 14.0, pos, 1)
	s.offset = Vector2(0, -8)   # the cell's foot pivot is (16, 24)


## A ring spreading on the surface (a raindrop, a fish, Neo stepping out).
static func ripple(parent: Node, pos: Vector2) -> void:
	_one_shot(parent, RIPPLE_TEX, Vector2i(16, 16), 0, 6, 9.0, pos, Z_SURFACE)


## A looping wake for a swimmer. Add it as a child of the swimmer at its feet.
static func make_wake() -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = _frames(WAKE_TEX, Vector2i(32, 16), 0, 4, 6.0, true)
	s.z_as_relative = false
	s.z_index = Z_SURFACE
	s.play(&"default")
	return s


static func _frames(tex: Texture2D, cell: Vector2i, row: int, count: int, fps: float, loop: bool) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.set_animation_speed(&"default", fps)
	sf.set_animation_loop(&"default", loop)
	for i: int in count:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * cell.x, row * cell.y, cell.x, cell.y)
		sf.add_frame(&"default", at)
	return sf


static func _one_shot(parent: Node, tex: Texture2D, cell: Vector2i, row: int, count: int, fps: float,
		pos: Vector2, z: int) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = _frames(tex, cell, row, count, fps, false)
	s.position = pos
	s.z_as_relative = false
	s.z_index = z
	parent.add_child(s)
	s.animation_finished.connect(s.queue_free)
	s.play(&"default")
	return s


# ------------------------------------------------------------ spawning

func _cell_center(cell: Vector2i) -> Vector2:
	return to_local(_layer.to_global(_layer.map_to_local(cell)))


func _cell_at(pos: Vector2) -> Vector2i:
	return _layer.local_to_map(_layer.to_local(to_global(pos)))


func _water_neighbours(cell: Vector2i) -> int:
	var n: int = 0
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _open_set.has(cell + d):
			n += 1
	return n


func _random_open_point() -> Vector2:
	var cell: Vector2i = _open[_rng.randi() % _open.size()]
	return _cell_center(cell) + Vector2(_rng.randf_range(-6, 6), _rng.randf_range(-6, 6))


func _looping(tex: Texture2D, cell: Vector2i, row: int, fps: float, pos: Vector2) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = _frames(tex, cell, row, 4, fps, true)
	s.position = pos
	s.z_as_relative = false
	s.z_index = Z_SURFACE
	add_child(s)
	s.play(&"default")
	s.frame = _rng.randi() % 4
	s.speed_scale = _rng.randf_range(0.8, 1.2)
	return s


func _spawn_reeds() -> void:
	for cell: Vector2i in _shore:
		var r := RandomNumberGenerator.new()
		r.seed = hash(cell)
		if r.randf() < reed_chance:
			var toward := Vector2.ZERO
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if _open_set.has(cell + d):
					toward += Vector2(d)
			var pos: Vector2 = _cell_center(cell) + toward.normalized() * 4.0 + Vector2(r.randi_range(-2, 2), 0)
			var s: AnimatedSprite2D = _looping(REEDS_TEX, Vector2i(16, 24), 0, 3.0, pos)
			s.offset = Vector2(0, -9)   # foot pivot (8, 21)
			s.z_as_relative = true
			s.z_index = 0               # stands up out of the water: y-sorts with Neo


func _spawn_lily_pads() -> void:
	var cells: Array[Vector2i] = _open.duplicate()
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for i: int in mini(lily_pads, cells.size()):
		var cell: Vector2i = cells.pop_at(r.randi() % cells.size())
		_looping(LILY_TEX, Vector2i(16, 16), 1 if i % 3 == 0 else 0, 2.0, _cell_center(cell) + Vector2(r.randi_range(-3, 3), r.randi_range(-3, 3)))


func _spawn_leaf(row: int) -> void:
	var s: AnimatedSprite2D = _looping(LEAF_TEX, Vector2i(16, 16), row, 2.5, _random_open_point())
	var ang: float = _rng.randf() * TAU
	_leaves.append({"node": s, "dir": Vector2.from_angle(ang), "t": _rng.randf() * 10.0})


func _drift_leaf(leaf: Dictionary, delta: float) -> void:
	var s: AnimatedSprite2D = leaf["node"]
	leaf["t"] = float(leaf["t"]) + delta
	var dir: Vector2 = leaf["dir"]
	var wobble: Vector2 = dir.orthogonal() * sin(float(leaf["t"]) * 0.9) * 0.6
	var next: Vector2 = s.position + (dir + wobble) * leaf_speed * delta
	if is_open_water(next):
		s.position = next
	else:
		# Bumped the shore: drift off somewhere else.
		leaf["dir"] = (_random_open_point() - s.position).normalized()


func _spawn_fish() -> void:
	var s: AnimatedSprite2D = _looping(FISH_TEX, Vector2i(16, 16), 0, 6.0, _random_open_point())
	s.modulate.a = 0.0
	_fish.append({"node": s, "target": _random_open_point(), "rest": _rng.randf_range(0.5, 3.0), "fade": 0.0})


func _swim_fish(f: Dictionary, delta: float) -> void:
	var s: AnimatedSprite2D = f["node"]
	if float(f["rest"]) > 0.0:
		f["rest"] = float(f["rest"]) - delta
		s.modulate.a = move_toward(s.modulate.a, 0.0, delta * 1.5)
		if float(f["rest"]) <= 0.0:
			s.position = _random_open_point()
			f["target"] = _random_open_point()
		return
	s.modulate.a = move_toward(s.modulate.a, 1.0, delta * 1.5)
	var target: Vector2 = f["target"]
	var to: Vector2 = target - s.position
	if to.length() < 2.0:
		ripple(self, s.position)
		f["rest"] = _rng.randf_range(1.5, 4.0)
		return
	s.flip_h = to.x < 0.0
	var next: Vector2 = s.position + to.normalized() * fish_speed * delta
	if _is_cleared(next, 8.0) or not is_open_water(next):
		f["target"] = _random_open_point()
		return
	s.position = next
