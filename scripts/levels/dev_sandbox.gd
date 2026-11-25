extends Level
## Developer test yard for the player controller. Stands in for the
## Blacksmith Yard until step 5: the doormat at the top leads back into
## Arthur's House. Paints a fenced grass yard and shows a debug readout.

@export var start_with_sword: bool = true
@export var start_with_shield: bool = true
@export var size_in_tiles: Vector2i = Vector2i(22, 13)

const TILE: int = 32
const PROPS: Texture2D = preload("res://assets/tilesets/arthurs_yard_props.png")
const FENCE_H: Rect2 = Rect2(8, 277, 56, 27)
const FENCE_V: Rect2 = Rect2(156, 258, 15, 46)
const BOULDER: Rect2 = Rect2(278, 266, 38, 38)

var _fence_sprites: Array[Sprite2D] = []

@onready var ground: TileMapLayer = $Ground
@onready var player: Player = $Player
@onready var debug_label: Label = $DebugLayer/DebugLabel


func _ready() -> void:
	# Fresh state only when the sandbox is run directly (F6), not when Neo
	# walks in from Arthur's House.
	if SceneTransition.last_spawn_id == &"":
		GameState.new_game()
		GameState.has_sword = start_with_sword
		GameState.has_shield = start_with_shield
	_paint_ground()
	_build_fence()
	_add_boulder(Vector2(5.5 * TILE, 9 * TILE))
	_add_boulder(Vector2(16.5 * TILE, 4 * TILE))
	super._ready()


func _process(_delta: float) -> void:
	debug_label.text = "State: %s   Facing: %s   HP: %d/%d   %s\n%s" % [
		Player.State.keys()[player.state], _facing_name(player.facing),
		GameState.health, GameState.max_health(),
		"(invulnerable)" if player.is_invulnerable() else "",
		"Move WASD/Arrows | Shift run | J/LMB slash (x3 combo) | K/RMB shield (tap = parry) | Space roll | E talk to Ari | Esc settings | F1 test hit | F2 Ari joins",
	]


func _unhandled_input(event: InputEvent) -> void:
	# F1: simulate an attack from 40px in front of Neo to test block/parry/hurt.
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F1:
		var result: Player.HitResult = player.receive_hit(1, player.global_position + player.facing * 40.0)
		print("Test hit -> ", Player.HitResult.keys()[result])
		if GameState.is_dead():
			GameState.heal_full()
	# F2: skip ahead to Ari joining.
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F2:
		var intro: AriIntroEvent = get_node_or_null(^"AriIntroEvent") as AriIntroEvent
		if intro != null:
			intro.start()


func _paint_ground() -> void:
	for y: int in size_in_tiles.y:
		for x: int in size_in_tiles.x:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(x % 3, y % 3))


func _build_fence() -> void:
	var w: float = size_in_tiles.x * TILE
	var h: float = size_in_tiles.y * TILE
	var x: float = 0.0
	while x < w:
		_add_prop(FENCE_H, Vector2(x + FENCE_H.size.x / 2.0, 16.0))
		_add_prop(FENCE_H, Vector2(x + FENCE_H.size.x / 2.0, h))
		x += FENCE_H.size.x
	var y: float = 16.0 + FENCE_V.size.y
	while y < h:
		_add_prop(FENCE_V, Vector2(8.0, y))
		_add_prop(FENCE_V, Vector2(w - 8.0, y))
		y += FENCE_V.size.y - 4.0
	# Invisible walls along the fence line.
	var walls := StaticBody2D.new()
	walls.name = "Bounds"
	walls.collision_layer = 1
	walls.collision_mask = 0
	add_child(walls)
	# Fence rails the sword can hit (the nearest fence piece wobbles).
	for rect: Rect2 in [Rect2(0, -12, w, 30), Rect2(0, h - 27, w, 30), Rect2(0, 0, 16, h), Rect2(w - 16, 0, 16, h)]:
		var surface: HitSurface = HitSurface.make(self, rect, &"wood")
		surface.pick_visual = _nearest_fence
	for rect: Rect2 in [Rect2(0, 0, w, 20), Rect2(0, h - 8, w, 16), Rect2(0, 0, 16, h), Rect2(w - 16, 0, 16, h)]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.get_center()
		walls.add_child(shape)


func _add_boulder(pos: Vector2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(30, 14)
	shape.shape = box
	shape.position = Vector2(0, -7)
	body.add_child(shape)
	var sprite: Sprite2D = _make_sprite(BOULDER)
	body.add_child(sprite)
	add_child(body)
	HitSurface.make(body, Rect2(-15, -32, 30, 32), &"stone", sprite)


func _add_prop(region: Rect2, foot_pos: Vector2) -> void:
	var sprite: Sprite2D = _make_sprite(region)
	sprite.position = foot_pos
	add_child(sprite)
	_fence_sprites.append(sprite)


func _nearest_fence(point: Vector2) -> CanvasItem:
	var best: Sprite2D = null
	for f: Sprite2D in _fence_sprites:
		if best == null or f.global_position.distance_squared_to(point) < best.global_position.distance_squared_to(point):
			best = f
	return best


## Sprite whose origin is the bottom-centre of the region (for Y-sorting).
func _make_sprite(region: Rect2) -> Sprite2D:
	var atlas := AtlasTexture.new()
	atlas.atlas = PROPS
	atlas.region = region
	var sprite := Sprite2D.new()
	sprite.texture = atlas
	sprite.centered = false
	sprite.offset = Vector2(-region.size.x / 2.0, -region.size.y)
	return sprite


func _facing_name(f: Vector2) -> String:
	if f == Vector2.UP:
		return "up"
	if f == Vector2.DOWN:
		return "down"
	return "left" if f == Vector2.LEFT else "right"
