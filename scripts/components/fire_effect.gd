class_name FireEffect
extends Node2D
## Reusable animated pixel-art fire + rising embers (forge, torches, campfires).
## Syncs flicker intensity to an optional `PointLight2D`. If `custom_sheet`
## (e.g. a 6-frame strip) is provided later, plays that instead of the shader.

const FIRE_SHADER: Shader = preload("res://resources/shaders/forge_fire.gdshader")
const EMBER_COLORS: Array = [Color("#fff4b2"), Color("#ffb833"), Color("#f06020"), Color("#c83218")]

@export var flame_size: Vector2 = Vector2(24, 17)
@export var ember_amount: int = 8
@export var base_light_energy: float = 0.95
@export var sync_light: PointLight2D
@export var firebox_backdrop: bool = false
@export var custom_sheet: Texture2D
@export var custom_cols: int = 6

var _flame: CanvasItem
var _mat: ShaderMaterial
var _embers: CPUParticles2D
var _intensity: float = 1.0


static func make(parent: Node, node_name: String, pos: Vector2, size: Vector2 = Vector2(24, 17),
		light: PointLight2D = null, base_energy: float = 0.95, backdrop: bool = false,
		sheet: Texture2D = null, cols: int = 6) -> FireEffect:
	var f := FireEffect.new()
	f.name = node_name
	f.position = pos
	f.flame_size = size
	f.sync_light = light
	f.base_light_energy = base_energy
	f.firebox_backdrop = backdrop
	f.custom_sheet = sheet
	f.custom_cols = cols
	parent.add_child(f, true)
	return f


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_flame()
	_build_embers()


func _process(_delta: float) -> void:
	if sync_light != null and is_instance_valid(sync_light) and base_light_energy > 0.0:
		_intensity = clampf(sync_light.energy / base_light_energy, 0.75, 1.3)
	else:
		_intensity = 1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.01)
	if _mat != null:
		_mat.set_shader_parameter(&"intensity", _intensity)


func get_intensity() -> float:
	return _intensity


func get_flame() -> CanvasItem:
	return _flame


func get_embers() -> CPUParticles2D:
	return _embers


func _build_flame() -> void:
	if custom_sheet != null:
		if firebox_backdrop:
			var bg := Sprite2D.new()
			bg.name = "FireboxBackdrop"
			bg.texture = _firebox_arch_tex(Vector2i(int(flame_size.x), int(flame_size.y)))
			bg.centered = true
			add_child(bg)
		var a := AnimatedSprite2D.new()
		a.name = "FlameSprite"
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		var cell := Vector2i(int(custom_sheet.get_width() / maxi(1, custom_cols)), custom_sheet.get_height())
		SpriteSheetLoader.add_grid_animation(frames, &"burn", custom_sheet, cell, custom_cols, 0, 10.0, true)
		a.sprite_frames = frames
		a.play(&"burn")
		_flame = a
		add_child(a)
		return
	var rect := ColorRect.new()
	rect.name = "FlameRect"
	rect.size = flame_size
	rect.position = -flame_size * 0.5
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = FIRE_SHADER
	_mat.set_shader_parameter(&"pixel_size", flame_size)
	_mat.set_shader_parameter(&"intensity", 1.0)
	_mat.set_shader_parameter(&"firebox_backdrop", firebox_backdrop)
	rect.material = _mat
	_flame = rect
	add_child(rect)


func _build_embers() -> void:
	_embers = CPUParticles2D.new()
	_embers.name = "Embers"
	_embers.texture = _pixel_tex()
	_embers.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_embers.amount = maxi(1, ember_amount)
	_embers.lifetime = 1.15
	_embers.lifetime_randomness = 0.45
	_embers.preprocess = 0.6
	_embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_embers.emission_rect_extents = Vector2(flame_size.x * 0.36, 2.0)
	_embers.position = Vector2(0, flame_size.y * 0.15)
	_embers.direction = Vector2.UP
	_embers.spread = 28.0
	_embers.initial_velocity_min = 14.0
	_embers.initial_velocity_max = 28.0
	_embers.gravity = Vector2(0, -8.0)
	_embers.scale_amount_min = 1.0
	_embers.scale_amount_max = 1.5
	var init_ramp := Gradient.new()
	init_ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for i: int in EMBER_COLORS.size():
		offs.append(float(i) / EMBER_COLORS.size())
		cols.append(EMBER_COLORS[i])
	init_ramp.offsets = offs
	init_ramp.colors = cols
	_embers.color_initial_ramp = init_ramp
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.65, Color(1, 1, 1, 0.9))
	_embers.color_ramp = fade
	_embers.emitting = true
	add_child(_embers)


static func _pixel_tex() -> Texture2D:
	var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color.WHITE)
	return ImageTexture.create_from_image(img)


static func _firebox_arch_tex(sz: Vector2i) -> Texture2D:
	var w: int = maxi(4, sz.x)
	var h: int = maxi(4, sz.y)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var dark := Color("#1c1414", 0.96)
	var ember_base := Color("#3d1c16", 0.96)
	for y: int in h:
		var ny: float = float(y) / float(h - 1)
		for x: int in w:
			var nx: float = (float(x) / float(w - 1)) * 2.0 - 1.0
			# Rounded arch top covering the static painted flame cleanly.
			var arch_y: float = 0.0 if absf(nx) < 0.72 else pow((absf(nx) - 0.72) / 0.28, 2.0) * 0.45
			if ny >= arch_y:
				img.set_pixel(x, y, ember_base if ny > 0.78 else dark)
	return ImageTexture.create_from_image(img)
