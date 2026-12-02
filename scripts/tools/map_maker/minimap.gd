extends Control
## A small picture of the whole map with the camera's view outlined (docs/map_maker_v2_contract.md).
## One pixel per tile (nearest filtered, aspect-correct, centred): grass, dirt, water, cobble,
## soil, raised ground lighter, cliff faces, forest, stairs, falls and bridges, solid tiles, and
## the placed objects as dots. Click or drag to move the camera.

const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const Style := preload("res://scripts/tools/map_maker/widget_style.gd")

## The user clicked or dragged: centre the camera on this map position (px).
signal navigate(world_pos: Vector2)

const TILE: int = 16
## refresh() rebuilds at most this often (about five times a second).
const MIN_GAP_MS: int = 200

const C_GRASS := Color(0.5608, 0.7804, 0.4549)    # #8fc774
const C_DIRT := Color(0.8118, 0.6431, 0.4196)     # #cfa46b
const C_WATER := Color(0.2784, 0.5216, 0.7490)    # #4785bf
const C_COBBLE := Color(0.6118, 0.5059, 0.3922)   # #9c8164
const C_SOIL := Color(0.4588, 0.2980, 0.2000)     # #754c33
const C_FOREST := Color(0.2000, 0.3686, 0.2627)   # #335e43
const C_CLIFF := Color(0.4314, 0.3373, 0.2745)    # #6e5646
const C_STAIRS := Color(0.9216, 0.8314, 0.6275)   # #ebd4a0
const C_FALL := Color(0.7686, 0.9216, 0.9804)     # #c4ebfa
const C_BRIDGE := Color(0.6196, 0.4196, 0.2667)   # #9e6b44
const C_CRACK := Color(0.7804, 0.6902, 0.5569)    # #c7b08e
const C_CAVE := Color(0.1059, 0.0980, 0.1490)     # #1b1926
const C_SOLID := Color(0.3451, 0.4078, 0.5216)    # #586885

var data: RefCounted
var view_rect := Rect2()
## How many times the picture was rebuilt (the tests check the coalescing with it).
var rebuild_count: int = 0

var _tex: ImageTexture
var _last_build: int = -100000
var _pending: bool = false
var _timer: Timer
var _dragging: bool = false
var _dots: Dictionary = {}


func _init() -> void:
	custom_minimum_size = Vector2(200, 140)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = "Click or drag to move the view"


func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer)
	add_child(_timer)
	if data != null:
		_rebuild()


## Gives the minimap the map to draw (call refresh() after the map changes).
func set_data(map: RefCounted) -> void:
	data = map
	if is_inside_tree():
		_rebuild()


## The part of the map the camera shows, in map px.
func set_view(rect_px: Rect2) -> void:
	view_rect = rect_px
	queue_redraw()


## Redraws soon: the first call after a quiet moment rebuilds right away, calls in a burst
## are merged into one rebuild at most every 200 ms.
func refresh() -> void:
	if not is_inside_tree() or _timer == null:
		_pending = true
		return
	var wait: int = MIN_GAP_MS - (Time.get_ticks_msec() - _last_build)
	if wait <= 0:
		_rebuild()
	else:
		_pending = true
		if _timer.is_stopped():
			_timer.start(wait / 1000.0 + 0.005)


func _on_timer() -> void:
	if _pending:
		_rebuild()


## Rebuilds the picture now (refresh() decides when; the tests call this directly).
func rebuild_now() -> void:
	_rebuild()


func _rebuild() -> void:
	_pending = false
	_last_build = Time.get_ticks_msec()
	rebuild_count += 1
	if data == null:
		_tex = null
		queue_redraw()
		return
	var map_size: Vector2i = data.size()
	if map_size.x <= 0 or map_size.y <= 0:
		_tex = null
		queue_redraw()
		return
	var w: int = map_size.x
	var h: int = map_size.y
	# Land level per tile (-1 forest), then the cliff faces under every drop: 2 rows for one
	# level, 4 for two (the same rule OverworldTerrain uses), all on plain integers.
	var levels := PackedInt32Array()
	levels.resize(w * h)
	for y: int in h:
		var hrow: String = data.heights[y]
		for x: int in w:
			var code: int = hrow.unicode_at(x)
			levels[y * w + x] = code - 48 if code >= 48 and code <= 50 else -1
	var face := PackedByteArray()
	face.resize(w * h)
	for y: int in h - 1:
		for x: int in w:
			var top: int = levels[y * w + x]
			if top <= 0:
				continue
			var low: int = levels[(y + 1) * w + x]
			if low < 0 or low >= top:
				continue
			for r: int in (4 if top - low >= 2 else 2):
				if y + 1 + r < h:
					face[(y + 1 + r) * w + x] = 1
	# colour per surface (grass, water, dirt, cobble, soil) and level, made once
	var base: Array[Color] = [C_GRASS, C_WATER, C_DIRT, C_COBBLE, C_SOIL]
	var palette: Array[Color] = []
	for c: Color in base:
		palette.append(c)
		palette.append(c.lerp(Color.WHITE, 0.16))
		palette.append(c.lerp(Color.WHITE, 0.32))
	var surface_index := PackedInt32Array()
	surface_index.resize(256)
	surface_index[126] = 1      # ~
	surface_index[100] = 2      # d
	surface_index[99] = 3       # c
	surface_index[116] = 4      # t
	var feature_colour: Dictionary = {83: C_STAIRS, 87: C_FALL, 66: C_BRIDGE, 88: C_CRACK, 71: C_CAVE}
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y: int in h:
		var srow: String = data.surfaces[y]
		var frow: String = data.features[y]
		for x: int in w:
			var level: int = levels[y * w + x]
			var col: Color
			if level < 0:
				col = C_FOREST
			elif face[y * w + x] == 1:
				col = C_CLIFF
			else:
				col = palette[surface_index[srow.unicode_at(x) & 255] * 3 + level]
			var f: int = frow.unicode_at(x)
			if f != 46:
				col = feature_colour.get(f, col)
			img.set_pixel(x, y, col)
	for key: Vector3i in data.stamps:
		if key.z == 1 and key.x >= 0 and key.y >= 0 and key.x < map_size.x and key.y < map_size.y:
			img.set_pixel(key.x, key.y, C_SOLID)
	_tex = ImageTexture.create_from_image(img)
	queue_redraw()


# ------------------------------------------------------------------ mapping

## Where the map is drawn inside this control (aspect-correct, centred, whole pixels).
func map_rect() -> Rect2:
	if data == null or data.size().x <= 0 or data.size().y <= 0:
		return Rect2(Vector2.ZERO, size)
	var map_px := Vector2(data.size() * TILE)
	var avail: Vector2 = size - Vector2(8, 8)
	var k: float = maxf(minf(avail.x / map_px.x, avail.y / map_px.y), 0.01)
	var draw_size: Vector2 = (map_px * k).floor().max(Vector2.ONE)
	return Rect2(((size - draw_size) / 2.0).floor(), draw_size)


## A map position (px) to a point of this control.
func world_to_widget(world: Vector2) -> Vector2:
	var r: Rect2 = map_rect()
	if data == null:
		return r.position
	return r.position + world * (r.size / Vector2(data.size() * TILE))


## A point of this control to a map position (px), kept inside the map.
func widget_to_world(point: Vector2) -> Vector2:
	if data == null:
		return Vector2.ZERO
	var r: Rect2 = map_rect()
	var map_px := Vector2(data.size() * TILE)
	return ((point - r.position) / (r.size / map_px)).clamp(Vector2.ZERO, map_px)


# -------------------------------------------------------------------- input

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.pressed:
			navigate.emit(widget_to_world(event.position))
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		navigate.emit(widget_to_world(event.position))
		accept_event()


# ------------------------------------------------------------------- drawing

func _draw() -> void:
	draw_style_box(Style.box(Style.DARK, 6, Style.BORDER, 1, 0), Rect2(Vector2.ZERO, size))
	if _tex == null:
		draw_string(get_theme_default_font(), Vector2(0, size.y / 2.0 + 4.0), "No map", HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Style.DIM)
		return
	var r: Rect2 = map_rect()
	draw_texture_rect(_tex, r, false)
	draw_rect(r.grow(1.0), Style.BORDER, false, 1.0)
	var k: Vector2 = r.size / Vector2(data.size() * TILE)
	for o: Dictionary in data.objects:
		var dot: Array = _dot_for(String(o["id"]))
		if dot.is_empty():
			continue
		var size_px: float = dot[1]
		var p: Vector2 = r.position + (o["pos"] as Vector2) * k
		draw_rect(Rect2(p - Vector2(size_px, size_px) / 2.0 - Vector2(0, size_px / 2.0), Vector2(size_px, size_px)), dot[0])
	if view_rect.size != Vector2.ZERO:
		var vr := Rect2(r.position + view_rect.position * k, view_rect.size * k).intersection(r.grow(2.0))
		if vr.size.x > 0.0 and vr.size.y > 0.0:
			draw_rect(vr, Color(1, 1, 1, 0.12))
			draw_rect(vr, Color(1, 1, 1, 0.95), false, 1.5)


## [colour, size px] for an object id, or [] for ones too small to show (fences, tufts).
func _dot_for(id: String) -> Array:
	if _dots.has(id):
		return _dots[id]
	var e: Dictionary = Catalog.entry(id)
	var kind: String = String(e.get("kind", ""))
	var out: Array = [Color(0.8863, 0.9216, 0.9608), 2.0]
	if id == "neo_start":
		out = [Color.WHITE, 5.0]
	elif kind == "building":
		out = [Color(0.9216, 0.6863, 0.5255), 5.0]
	elif id.begins_with("tree_") or kind == "tree":
		out = [Color(0.1529, 0.3098, 0.2627), 3.0]
	elif kind == "chest":
		out = [Color(1.0, 0.8235, 0.3529), 3.0]
	elif kind == "peapod":
		out = [Color(0.7412, 0.4078, 0.3216), 3.0]
	elif kind in ["fence", "grass", "bush"] or id.begins_with("crop_") or id == "tall_grass":
		out = []
	_dots[id] = out
	return out
