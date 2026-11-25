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


## A short white flash sprite over a prop (hit feedback).
static func flash(item: CanvasItem, color: Color = Color(1.6, 1.6, 1.6), time: float = 0.08) -> void:
	if item == null or not item.is_inside_tree():
		return
	item.modulate = color
	var t: Tween = item.create_tween()
	t.tween_property(item, "modulate", Color.WHITE, time)


static func _pixel_texture() -> Texture2D:
	if _pixel == null:
		var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		img.set_pixel(0, 0, Color.WHITE)
		_pixel = ImageTexture.create_from_image(img)
	return _pixel
