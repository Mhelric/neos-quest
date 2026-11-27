class_name Fx
extends RefCounted
## One-shot pixel particle bursts made entirely in code (dust, splinters,
## sparks, leaves...). Every particle is a square of whole pixels so it
## matches the art. Bursts free themselves when done.
##
##   Fx.burst(parent, global_pos, {"colors": [...], "amount": 6, ...})
##
## Config keys (all optional):
##   colors: Array[Color]   random pick per particle (default dust brown)
##   amount: int            particles (default 6)
##   size: Vector2          min/max square size in px (default 1..2)
##   speed: Vector2         min/max initial speed px/s (default 20..50)
##   direction: Vector2     main direction (default UP)
##   spread: float          degrees around `direction` (default 180)
##   gravity: float         px/s² downward (default 0)
##   damping: float         px/s² slow-down (default 40)
##   lifetime: float        seconds (default 0.4)
##   fade: bool             fade out over life (default true)
##   z: int                 z_index (default 1)
##   spin: float            max spin deg/s (default 0)

static var _pixel: Texture2D


static func burst(parent: Node, global_pos: Vector2, cfg: Dictionary = {}) -> CPUParticles2D:
	if parent == null or not parent.is_inside_tree():
		return null
	var p := CPUParticles2D.new()
	p.texture = _pixel_texture()
	p.one_shot = true
	p.explosiveness = float(cfg.get("explosiveness", 1.0))
	p.amount = maxi(1, int(cfg.get("amount", 6)))
	p.lifetime = float(cfg.get("lifetime", 0.4))
	p.lifetime_randomness = 0.35
	var size: Vector2 = cfg.get("size", Vector2(1, 2))
	p.scale_amount_min = size.x
	p.scale_amount_max = size.y
	var speed: Vector2 = cfg.get("speed", Vector2(20, 50))
	p.initial_velocity_min = speed.x
	p.initial_velocity_max = speed.y
	var dir: Vector2 = cfg.get("direction", Vector2.UP)
	p.direction = dir.normalized() if dir != Vector2.ZERO else Vector2.UP
	p.spread = float(cfg.get("spread", 180.0))
	p.gravity = Vector2(0, float(cfg.get("gravity", 0.0)))
	p.damping_min = float(cfg.get("damping", 40.0))
	p.damping_max = p.damping_min
	var spin: float = float(cfg.get("spin", 0.0))
	p.angular_velocity_min = -spin
	p.angular_velocity_max = spin
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = cfg.get("extents", Vector2(2, 1))
	p.z_index = int(cfg.get("z", 1))
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var colors: Array = cfg.get("colors", [Color("#b49a72"), Color("#8f7656")])
	var initial := Gradient.new()
	initial.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for i: int in colors.size():
		offs.append(float(i) / colors.size())
		cols.append(colors[i])
	initial.offsets = offs
	initial.colors = cols
	p.color_initial_ramp = initial
	if cfg.get("fade", true):
		var ramp := Gradient.new()
		ramp.set_color(0, Color(1, 1, 1, 1))
		ramp.set_color(1, Color(1, 1, 1, 0))
		ramp.add_point(0.6, Color(1, 1, 1, 1))
		p.color_ramp = ramp

	parent.add_child(p)
	p.global_position = global_pos.round()
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


## A tiny drawn impact mark at the point of contact: "star" (sparky
## 4-point flash for stone/metal) or "ring" (a dust ring for softer stuff).
## Runs on real time so it shows even during hit-stop.
static func impact(parent: Node, global_pos: Vector2, kind: String = "star", color: Color = Color("#fff4c2")) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mark := ImpactMark.new()
	mark.kind = kind
	mark.color = color
	mark.z_index = 3
	parent.add_child(mark)
	mark.global_position = global_pos.round()


## A short white flash sprite over a prop (hit feedback).
static func flash(item: CanvasItem, color: Color = Color(2.2, 2.2, 2.2), time: float = 0.1) -> void:
	if item == null or not item.is_inside_tree():
		return
	item.modulate = color
	var t: Tween = item.create_tween()
	t.tween_property(item, "modulate", Color.WHITE, time)


## Shakes the player's camera a few pixels.
static func shake(tree: SceneTree, px: float, time: float = 0.12) -> void:
	if tree == null:
		return
	var settings: Node = tree.root.get_node_or_null(^"Settings")
	if settings != null and not bool(settings.get(&"screen_shake")):
		return
	var player: Node = tree.get_first_node_in_group(&"player")
	var cam: Camera2D = player.get_node_or_null(^"Camera2D") as Camera2D if player != null else null
	if cam == null:
		return
	var t: Tween = cam.create_tween()
	var steps: int = 4
	for i: int in steps:
		var k: float = 1.0 - float(i) / steps
		t.tween_property(cam, "offset", Vector2(randf_range(-px, px), randf_range(-px, px)) * k, time / (steps + 1))
	t.tween_property(cam, "offset", Vector2.ZERO, time / (steps + 1))


static func _pixel_texture() -> Texture2D:
	if _pixel == null:
		var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		img.set_pixel(0, 0, Color.WHITE)
		_pixel = ImageTexture.create_from_image(img)
	return _pixel


class ImpactMark extends Node2D:
	const LIFE_MS: float = 140.0
	var kind: String = "star"
	var color: Color = Color.WHITE
	var _born: int = 0

	func _init() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		_born = Time.get_ticks_msec()

	func _process(_delta: float) -> void:
		if Time.get_ticks_msec() - _born > LIFE_MS:
			queue_free()
		else:
			queue_redraw()

	func _draw() -> void:
		var t: float = clampf((Time.get_ticks_msec() - _born) / LIFE_MS, 0.0, 1.0)
		var ink := Color("#181822", 1.0 - t)
		if kind == "star":
			var r: int = 2 + int(round(t * 5.0))
			for d: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				for i: int in range(1, r + 1):
					draw_rect(Rect2(d * i - Vector2(1, 1), Vector2(3, 3)), ink)
			for d: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				for i: int in range(1, r + 1):
					draw_rect(Rect2(d * i, Vector2(1, 1)), color if i < r else Color(color, 0.6))
			for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
				draw_rect(Rect2(d * maxf(1.0, r - 3.0), Vector2(1, 1)), color)
			draw_rect(Rect2(-1, -1, 3, 3), Color.WHITE)
		else:
			var radius: float = 2.0 + t * 5.0
			var steps: int = 12
			for i: int in steps:
				var a: float = TAU * i / steps
				var pt: Vector2 = (Vector2(cos(a), sin(a) * 0.7) * radius).round()
				draw_rect(Rect2(pt, Vector2(1, 1)), Color(color, 1.0 - t))
