@tool
class_name AtlasProp
extends StaticBody2D
## A furniture/decoration prop cut from an atlas PNG (rects are listed in
## docs/phase1_assets_manifest.md). The node's origin is the prop's FOOT
## (bottom-centre), so props Y-sort correctly against Neo. Move them freely
## in the editor; the sprite and the collision box rebuild themselves.

@export var atlas: Texture2D:
	set(value):
		atlas = value
		_rebuild()
@export var region: Rect2 = Rect2(0, 0, 32, 32):
	set(value):
		region = value
		_rebuild()
## Collision box at the prop's base (width, height). Zero size = walk-through.
@export var base_size: Vector2 = Vector2(24, 10):
	set(value):
		base_size = value
		_rebuild()
## Raise the box above the foot, e.g. for a bed whose base is its whole body.
@export var base_offset_y: float = 0.0:
	set(value):
		base_offset_y = value
		_rebuild()
## Draw under everything else (rugs, doormats).
@export var flat_on_floor: bool = false:
	set(value):
		flat_on_floor = value
		_rebuild()
## Mirror the art left-right (e.g. a side-view chair turned to face left).
@export var flip_h: bool = false:
	set(value):
		flip_h = value
		_rebuild()

## What the sword hits (data/hit_materials.json: wood, stone, metal, fabric,
## foliage, ceramic, grass, plaster). Empty = the sword passes through.
@export var hit_material: StringName = &""
## Gentle canopy wind sway (trees, bushes, wildflowers, tall grass).
@export var sway: bool = false:
	set(value):
		sway = value
		_apply_sway_shader()
@export var sway_amount: float = 1.6
@export var sway_speed: float = 1.8
## Tall grass and wildflowers bend away from Neo and rustle when walked through.
@export var bend_on_touch: bool = false:
	set(value):
		bend_on_touch = value
		if is_inside_tree() and not Engine.is_editor_hint():
			_apply_sway_shader()
			if bend_on_touch:
				_setup_touch_sensor()
			set_process(false)  # wakes up when Neo touches it

## Optional fade to 60% alpha when Neo stands behind the upper canopy (trees).
@export var fade_when_behind: bool = false
const CANOPY_FADE_ALPHA: float = 0.6

## Optional frame-by-frame animated sprite strip (replaces vertex-shear sway
## on trees, bushes, tall grass, and wildflowers with natural pixel animation).
@export var anim_sheet: Texture2D:
	set(value):
		anim_sheet = value
		_rebuild()
@export var anim_cols: int = 4:
	set(value):
		anim_cols = maxi(1, value)
		_rebuild()
@export var anim_fps: float = 4.5:
	set(value):
		anim_fps = maxf(0.1, value)
		_rebuild()

const SWAY_SHADER: Shader = preload("res://resources/shaders/wind_sway.gdshader")
const RUSTLE_COLORS: Array = [Color("#74bd4b"), Color("#4b9436"), Color("#a6d964")]

var _sprite: Sprite2D
var _anim_sprite: AnimatedSprite2D
var _shape: CollisionShape2D
var hit_surface: HitSurface
var _sway_mat: ShaderMaterial
var _touch_area: Area2D
var _bend_current: float = 0.0
var _bend_target: float = 0.0
var _rustle_cd: float = 0.0
## Neo while he's inside the touch sensor (grass only processes then).
var _toucher: Node2D
var _last_push: float = 1.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_rebuild()
	if not Engine.is_editor_hint() and hit_material != &"" and not flat_on_floor:
		var inset: float = 2.0
		var r := Rect2(-region.size.x / 2.0 + inset, -region.size.y + inset, region.size.x - inset * 2.0, region.size.y - inset * 2.0)
		hit_surface = HitSurface.make(self, r, hit_material, get_sprite())
	_apply_sway_shader()
	if not Engine.is_editor_hint() and bend_on_touch:
		_setup_touch_sensor()
	# Foliage sleeps until Neo touches it (or stays active only when crown fade is enabled).
	set_process(fade_when_behind and not Engine.is_editor_hint())


func _process(delta: float) -> void:
	if fade_when_behind:
		var spr: Node2D = get_sprite()
		if spr != null:
			var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
			var target_a: float = 1.0
			if player != null:
				var ppos: Vector2 = player.global_position
				var sz: Vector2 = region.size
				if _anim_sprite != null and _anim_sprite.visible and _anim_sprite.sprite_frames != null:
					var ftex: Texture2D = _anim_sprite.sprite_frames.get_frame_texture(_anim_sprite.animation, 0)
					if ftex != null:
						sz = ftex.get_size()
				var rect := Rect2(global_position + Vector2(-sz.x / 2.0, -sz.y), sz).grow(-3.0)
				if ppos.y < global_position.y and rect.has_point(ppos + Vector2(0, -10.0)):
					target_a = CANOPY_FADE_ALPHA
			spr.modulate.a = move_toward(spr.modulate.a, target_a, delta * 4.0)
		if not bend_on_touch:
			return
	_rustle_cd = maxf(0.0, _rustle_cd - delta)
	_bend_target = 0.0
	if _toucher != null and is_instance_valid(_toucher):
		var body: Node2D = _toucher
		var running: bool = bool(body.get(&"is_running"))
		var vel: Vector2 = body.get(&"velocity") if body.get(&"velocity") is Vector2 else Vector2.ZERO
		var dx: float = global_position.x - body.global_position.x
		# Lean away from Neo's side; when he walks straight through the
		# middle, follow his sideways drift or keep the last lean, and
		# brush less hard (a step down onto it, not a shove from the side).
		var push_dir: float = _last_push
		if absf(dx) >= 3.0:
			push_dir = signf(dx)
		elif absf(vel.x) > 10.0:
			push_dir = signf(vel.x)
		_last_push = push_dir
		var side: float = clampf(absf(dx) / (region.size.x * 0.4), 0.45, 1.0)
		_bend_target = push_dir * (6.5 if running else 4.5) * side
		if _rustle_cd <= 0.0 and vel.length() > 15.0:
			_rustle_cd = 0.22 if running else 0.36
			Fx.burst(get_parent(), global_position + Vector2(0, -region.size.y * 0.45), {
				"colors": RUSTLE_COLORS,
				"amount": 5 if running else 2,
				"speed": Vector2(18, 42 if running else 28),
				"direction": Vector2(push_dir * 0.5, -1.0),
				"spread": 70.0,
				"gravity": 40.0,
				"lifetime": 0.38,
				"size": Vector2(1, 2),
			})
	_bend_current = lerpf(_bend_current, _bend_target, 1.0 - exp(-12.0 * delta))
	if absf(_bend_current) < 0.05 and _bend_target == 0.0:
		_bend_current = 0.0
		if _toucher == null and not fade_when_behind:
			set_process(false)  # settled: sleep until touched again
	if _sway_mat != null:
		_sway_mat.set_shader_parameter(&"bend", _bend_current)


func _on_touch_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		_toucher = body
		_last_push = 1.0 if (get_instance_id() % 2) == 0 else -1.0
		set_process(true)


func _on_touch_exited(body: Node2D) -> void:
	if body == _toucher:
		_toucher = null


## Current horizontal bend offset in px (used by tests and effects).
func get_bend() -> float:
	return _bend_current


func disable_foliage_motion() -> void:
	sway = false
	bend_on_touch = false
	anim_sheet = null
	_bend_current = 0.0
	_bend_target = 0.0
	set_process(false)
	if _touch_area != null:
		_touch_area.queue_free()
		_touch_area = null
	if _sprite != null:
		_sprite.material = null
		_sprite.visible = true
	if _anim_sprite != null:
		_anim_sprite.queue_free()
		_anim_sprite = null
	_sway_mat = null


func _apply_sway_shader() -> void:
	var target: CanvasItem = _anim_sprite if _anim_sprite != null else _sprite
	if target == null:
		return
	var use_shader: bool = (sway and _anim_sprite == null) or bend_on_touch
	if not use_shader:
		target.material = null
		_sway_mat = null
		return
	if _sway_mat == null:
		_sway_mat = ShaderMaterial.new()
		_sway_mat.shader = SWAY_SHADER
		_sway_mat.set_shader_parameter(&"phase", randf() * TAU)
	_sway_mat.set_shader_parameter(&"sprite_height", maxf(region.size.y, 1.0))
	_sway_mat.set_shader_parameter(&"sway_amount", sway_amount if (sway and _anim_sprite == null) else 0.0)
	_sway_mat.set_shader_parameter(&"sway_speed", sway_speed)
	_sway_mat.set_shader_parameter(&"bend", _bend_current)
	target.material = _sway_mat


func _setup_touch_sensor() -> void:
	if _touch_area != null:
		return
	_touch_area = Area2D.new()
	_touch_area.name = "TouchSensor"
	_touch_area.collision_layer = 0
	_touch_area.collision_mask = 2  # Player body
	_touch_area.monitorable = false
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(maxf(region.size.x * 0.75, 16.0), maxf(region.size.y * 0.45, 14.0))
	cs.shape = rect
	cs.position = Vector2(0, -rect.size.y * 0.5)
	_touch_area.add_child(cs)
	_touch_area.body_entered.connect(_on_touch_entered)
	_touch_area.body_exited.connect(_on_touch_exited)
	add_child(_touch_area, false, Node.INTERNAL_MODE_BACK)


## The prop's visual sprite (AnimatedSprite2D when animated, Sprite2D otherwise).
func get_sprite() -> CanvasItem:
	return _anim_sprite if _anim_sprite != null else _sprite


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite"
		add_child(_sprite, false, Node.INTERNAL_MODE_FRONT)
	if _shape == null:
		_shape = CollisionShape2D.new()
		_shape.name = "Base"
		add_child(_shape, false, Node.INTERNAL_MODE_FRONT)
	var tex := AtlasTexture.new()
	tex.atlas = atlas
	tex.region = region
	_sprite.texture = tex
	_sprite.centered = false
	_sprite.offset = Vector2(-region.size.x / 2.0, -region.size.y)
	_sprite.flip_h = flip_h
	if anim_sheet != null and not Engine.is_editor_hint():
		if _anim_sprite == null:
			_anim_sprite = AnimatedSprite2D.new()
			_anim_sprite.name = "AnimSprite"
			add_child(_anim_sprite, false, Node.INTERNAL_MODE_FRONT)
		var cw: int = int(anim_sheet.get_width() / maxi(1, anim_cols))
		var ch: int = anim_sheet.get_height()
		var sf := SpriteFrames.new()
		sf.remove_animation(&"default")
		SpriteSheetLoader.add_grid_animation(sf, &"sway", anim_sheet, Vector2i(cw, ch), anim_cols, 0, anim_fps, true)
		_anim_sprite.sprite_frames = sf
		_anim_sprite.centered = false
		_anim_sprite.offset = Vector2(-cw / 2.0, -ch)
		_anim_sprite.flip_h = flip_h
		_anim_sprite.play(&"sway")
		_anim_sprite.frame = randi() % maxi(1, anim_cols)
		_anim_sprite.visible = true
		_sprite.visible = false
	else:
		if _anim_sprite != null:
			_anim_sprite.queue_free()
			_anim_sprite = null
		_sprite.visible = true
	_apply_sway_shader()
	if hit_surface != null:
		hit_surface.visual = get_sprite()
	z_index = -5 if flat_on_floor else 0
	var solid: bool = base_size.x > 0.0 and base_size.y > 0.0 and not flat_on_floor
	_shape.disabled = not solid
	if solid:
		var box := RectangleShape2D.new()
		box.size = base_size
		_shape.shape = box
		_shape.position = Vector2(0, -base_size.y / 2.0 - base_offset_y)
