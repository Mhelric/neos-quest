extends Level
## Walks the map the maker is editing: the real terrain, objects and Neo.
## Esc (or F5) goes back to the editor.

const MapData := preload("res://scripts/tools/map_maker/map_data.gd")
const Builder := preload("res://scripts/tools/map_maker/map_builder.gd")
const Session := preload("res://scripts/tools/map_maker/map_session.gd")
const MAKER_SCENE: String = "res://scenes/tools/map_maker.tscn"
const PLAYER_SCENE: String = "res://scenes/player/player_r0.tscn"
const FONT: String = "res://assets/fonts/neo_pixel.fnt"
const TILE: int = 16

var data: RefCounted
var terrain: OverworldTerrain


func _ready() -> void:
	data = Session.data if Session.data != null else MapData.blank(20, 12)
	y_sort_enabled = true
	pixel_view = true
	ari_scene = "res://scenes/companions/ari_r0.tscn"
	area_id = &"map_play"
	room_rect = Rect2(Vector2.ZERO, Vector2(data.size() * TILE))
	terrain = Builder.terrain(self, data, data.engine_features())
	Builder.stamps(self, data, true)
	_add_bounds()
	_add_water_life()
	var start: Vector2 = start_position()
	var marker := Marker2D.new()
	marker.name = "start"
	marker.position = start
	marker.add_to_group(&"spawn_point")
	add_child(marker)
	var neo: Node2D = (load(PLAYER_SCENE) as PackedScene).instantiate()
	neo.name = "Player"
	neo.position = start
	add_child(neo)
	GameState.has_sword = true
	GameState.has_shield = true
	super._ready()
	# This level's Esc goes back to the maker, so no pause menu.
	if pixel_pause != null:
		pixel_pause.queue_free()
	(neo as Player).ground_height = maxi(terrain.height_at(start), 0)
	Builder.play_objects(self, data)
	_add_hint()


func terrain_height(pos: Vector2) -> int:
	return terrain.height_at(pos)


## The map's "Neo's start", else open ground near where the editor was looking.
## "Play here" (F6 in the editor) always starts at the mouse, on the nearest open ground.
func start_position() -> Vector2:
	if not Session.play_here:
		for o: Dictionary in data.objects:
			if o["id"] == "neo_start":
				return o["pos"]
	var faces: Dictionary = data.find_faces()
	var best := Vector2(24, 28)
	var best_distance: float = INF
	var s: Vector2i = data.size()
	for y: int in s.y:
		for x: int in s.x:
			var c := Vector2i(x, y)
			if data.level_of(c) != 0 or faces.has(c) or data.char_at("surfaces", c) == "~":
				continue
			var at := Vector2(c * TILE) + Vector2(8, 12)
			var distance: float = at.distance_to(Session.play_from)
			if distance < best_distance:
				best = at
				best_distance = distance
	return best


func _add_bounds() -> void:
	var r: Rect2 = room_rect
	var body := StaticBody2D.new()
	body.name = "Bounds"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	for wall: Rect2 in [Rect2(-16, -16, r.size.x + 32, 36), Rect2(-16, r.size.y - 3, r.size.x + 32, 19),
			Rect2(-16, -16, 20, r.size.y + 32), Rect2(r.size.x - 4, -16, 20, r.size.y + 32)]:
		Builder._shape(body, wall)


func _add_water_life() -> void:
	var open: int = 0
	for cell: Vector2i in terrain.ground.get_used_cells():
		if String(terrain.ground.get_cell_tile_data(cell).get_custom_data("ground")) == "water":
			open += 1
	if open < 4:
		return
	var life := WaterLife.new()
	life.name = "WaterLife"
	life.lily_pads = clampi(open / 20, 0, 8)
	life.leaves = clampi(open / 30, 0, 5)
	life.fish = clampi(open / 40, 0, 4)
	life.reed_min_water = 1
	for fall: Dictionary in terrain.falls:
		life.keep_clear.append(fall["clear"])
	life.keep_clear.append_array(terrain.bridges)
	add_child(life)
	life.layer_path = life.get_path_to(terrain.ground)


func _add_hint() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	var label := Label.new()
	label.name = "BackHint"
	label.text = "Esc: back to the map maker"
	label.add_theme_font_override("font", load(FONT))
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_color_override("font_shadow_color", Color("#1b1926"))
	label.position = Vector2(4, 164)
	layer.add_child(label)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo \
			and (event.keycode == KEY_ESCAPE or event.keycode == KEY_F5):
		get_viewport().set_input_as_handled()
		back()


func back() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file.call_deferred(MAKER_SCENE)
