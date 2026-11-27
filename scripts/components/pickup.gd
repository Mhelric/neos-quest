class_name Pickup
extends Area2D
## A Sol or heart dropped by grass, pots, crates (and later enemies).
## Pops out in a little arc, bounces, bobs, and is collected when Neo walks
## over it. Fades away after a while if left alone.
##
##   Pickup.spawn(parent, global_pos, &"sol", 1)
##   Pickup.drop_from_table(parent, global_pos, &"grass")  # data/drop_tables.json

signal collected(kind: StringName, value: int)

const SOL_SHEET: Texture2D = preload("res://assets/ui/hud_sol_coin_16x16.png")
const HEART_SHEET: Texture2D = preload("res://assets/ui/hud_hearts_16x16.png")
const DROP_TABLES_PATH: String = "res://data/drop_tables.json"
const LIFETIME: float = 12.0
const BLINK_TIME: float = 3.0
const POP_TIME: float = 0.4

static var _tables: Dictionary = {}

var kind: StringName = &"sol"
var value: int = 1

var _age: float = 0.0
var _from: Vector2
var _to: Vector2
var _done: bool = false
var _sprite: Node2D
var _shadow: Sprite2D
## 16 px view: small 10 px icons, and they drift to Neo when he's near.
var _pixel: bool = false
var _magnet_speed: float = 0.0

## How close Neo has to be before a pickup starts flying to him (16 px view).
const MAGNET_RANGE: float = 30.0


static func spawn(parent: Node, global_pos: Vector2, pickup_kind: StringName, amount: int = 1) -> Pickup:
	var p := Pickup.new()
	p.kind = pickup_kind
	p.value = amount
	p.position = (parent as Node2D).to_local(global_pos) if parent is Node2D else global_pos
	parent.add_child(p)
	p.global_position = global_pos
	return p


## Rolls a drop table (weights) and spawns the result. Returns null on "none".
static func drop_from_table(parent: Node, global_pos: Vector2, table: StringName) -> Pickup:
	if _tables.is_empty():
		_tables = SpriteSheetLoader.load_json(DROP_TABLES_PATH)
	var entries: Array = _tables.get(String(table), [])
	var total: float = 0.0
	for e: Dictionary in entries:
		total += float(e.get("weight", 1))
	var roll: float = randf() * total
	for e: Dictionary in entries:
		roll -= float(e.get("weight", 1))
		if roll <= 0.0:
			var k: String = String(e.get("kind", "none"))
			if k == "none":
				return null
			return spawn(parent, global_pos, StringName(k), int(e.get("value", 1)))
	return null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2  # Neo's body
	monitorable = false
	_pixel = PixelUi.is_pixel_view(self)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 10.0 if _pixel else 7.0
	shape.shape = circle
	shape.position = Vector2(0, -4)
	add_child(shape)

	_shadow = Sprite2D.new()
	_shadow.texture = ShadowTexture.get_ellipse(Vector2i(7, 3) if _pixel else Vector2i(10, 4))
	add_child(_shadow)
	if _pixel:
		var icon := Sprite2D.new()
		icon.texture = PixelUi.icon(PixelUi.Icon.HEART_FULL if kind == &"heart" else PixelUi.Icon.SOL)
		_sprite = icon
	elif kind == &"heart":
		var s := Sprite2D.new()
		s.texture = UiStyle.cell(HEART_SHEET, 0, Vector2i(16, 16))
		_sprite = s
	else:
		var a := AnimatedSprite2D.new()
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		SpriteSheetLoader.add_grid_animation(frames, &"spin", SOL_SHEET, Vector2i(16, 16), 4, 0, 8.0, true)
		a.sprite_frames = frames
		a.play(&"spin")
		_sprite = a
	add_child(_sprite)
	_from = global_position
	var dir: Vector2 = Vector2.from_angle(randf() * TAU)
	_to = _from + Vector2(dir.x * randf_range(10.0, 22.0), dir.y * randf_range(6.0, 14.0))
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _done:
		return
	_age += delta
	var height: float
	if _age < POP_TIME:
		var t: float = _age / POP_TIME
		global_position = _from.lerp(_to, t)
		# One big hop then a little bounce.
		height = 14.0 * sin(t * PI) if t < 0.75 else 3.0 * sin((t - 0.75) / 0.25 * PI)
	else:
		height = 2.0 + sin(_age * 4.0) * 1.0
		if _pixel:
			_pull_to_player(delta)
			if kind != &"heart":
				# a little spin: the gem narrows and widens
				_sprite.scale.x = maxf(0.35, absf(cos(_age * 4.5)))
	_sprite.position = Vector2(0, (-4.0 if _pixel else -6.0) - height).round()
	_shadow.scale = Vector2.ONE * (1.0 - clampf(height / 30.0, 0.0, 0.4))
	if _age > LIFETIME - BLINK_TIME:
		visible = fmod(_age, 0.2) < 0.12
	if _age >= LIFETIME:
		queue_free()
	elif _age >= POP_TIME * 0.6:
		for body: Node2D in get_overlapping_bodies():
			_on_body_entered(body)


## Once Neo is close, the pickup flies to him, faster and faster.
func _pull_to_player(delta: float) -> void:
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		return
	var to: Vector2 = player.global_position + Vector2(0, -2) - global_position
	if _magnet_speed <= 0.0 and to.length() > MAGNET_RANGE:
		return
	_magnet_speed = minf(_magnet_speed + 520.0 * delta, 260.0)
	global_position += to.limit_length(_magnet_speed * delta)
	_age = minf(_age, LIFETIME - BLINK_TIME - 0.1)


func _on_body_entered(body: Node2D) -> void:
	if _done or _age < POP_TIME * 0.6 or not body.is_in_group(&"player"):
		return
	_done = true
	match kind:
		&"heart":
			GameState.heal(value)
		_:
			GameState.add_sols(value)
	collected.emit(kind, value)
	var color: Color = Color("#ff6b81") if kind == &"heart" else Color("#ffd75e")
	Fx.burst(get_parent(), global_position + Vector2(0, -8), {
		"colors": [color, Color.WHITE], "amount": 6, "speed": Vector2(20, 45),
		"lifetime": 0.35, "size": Vector2(1, 2), "z": 3,
	})
	queue_free()
