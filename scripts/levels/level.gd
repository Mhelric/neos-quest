@tool
class_name Level
extends Node2D
## Base for every playable area. Places Neo on the default spawn when the
## level is the first scene (no SceneTransition spawn) and fits the camera
## to `room_rect`: rooms smaller than the screen stay centred and still,
## larger areas scroll and stop at their edges.

## Walkable area in level coordinates (used for camera limits).
@export var room_rect: Rect2 = Rect2(0, 0, 640, 360)
@export var default_spawn: StringName = &"start"
@export var default_facing: Vector2 = Vector2.DOWN
## Story area id used by dialogue (`"when": {"area": ...}`), e.g. arthurs_house.
@export var area_id: StringName = &""
## Ari's scene for this art scale (the 16 px levels use ari_r0.tscn).
@export_file("*.tscn") var ari_scene: String = ARI_SCENE
## 16 px reboot levels (320x180 view): the 1080p-era HUD and pause menu
## are hidden and the level adds the small PixelHud and PixelPause instead.
@export var pixel_view: bool = false
## Shown in the area name banner when the level starts (16 px view).
@export var area_name: String = ""

var pixel_hud: PixelHud
var pixel_pause: PixelPause

const ARI_SCENE: String = "res://scenes/companions/ari.tscn"


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if pixel_view:
		HUD.visible = false
		HUD.set_process(false)
		PauseMenu.process_mode = Node.PROCESS_MODE_DISABLED
		pixel_hud = PixelHud.new()
		pixel_hud.name = "PixelHud"
		add_child(pixel_hud)
		pixel_pause = PixelPause.new()
		pixel_pause.name = "PixelPause"
		add_child(pixel_pause)
		pixel_hud.show_area_name(area_name)
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	if SceneTransition.last_spawn_id == &"":
		var marker: Node2D = _find_spawn(default_spawn)
		if marker != null:
			player.global_position = marker.global_position
		player.face(default_facing)
	_fit_camera(player)
	if GameState.has_flag(&"ari_joined"):
		spawn_ari(player)


func _exit_tree() -> void:
	if Engine.is_editor_hint() or not pixel_view:
		return
	HUD.set_process(true)
	PauseMenu.process_mode = Node.PROCESS_MODE_ALWAYS


## Ground height at a level position, for enemies that keep to their own
## ground: 0 = ground, 1+ = plateau tops, -1 = stairs, cliffs and water
## (never walkable for them). Flat levels are all 0.
func terrain_height(_pos: Vector2) -> int:
	return 0


## The land level a body is on: its own `ground_height` when it tracks one
## (Neo), else its `home_height` (Peapods), else the terrain under it.
## Enemies only see, shoot and touch Neo on their own level.
func height_of(body: Node2D) -> int:
	for key: StringName in [&"ground_height", &"home_height"]:
		var h: Variant = body.get(key)
		if h is int:
			return h
	return terrain_height(body.global_position)


## Adds Ari next to Neo (once she has joined, every level brings her along).
func spawn_ari(player: Player) -> AriCompanion:
	var existing: Node = get_tree().get_first_node_in_group(&"companion")
	if existing is AriCompanion:
		return existing as AriCompanion
	var ari: AriCompanion = (load(ari_scene) as PackedScene).instantiate() as AriCompanion
	add_child(ari)
	ari.snap_to_player()
	return ari


func _find_spawn(id: StringName) -> Node2D:
	for node: Node in get_tree().get_nodes_in_group(&"spawn_point"):
		if node.name == id and node is Node2D:
			return node as Node2D
	return null


func _fit_camera(player: Player) -> void:
	var camera: Camera2D = player.get_node_or_null(^"Camera2D") as Camera2D
	if camera == null:
		return
	var view: Vector2 = get_viewport_rect().size / camera.zoom
	var r: Rect2 = room_rect
	if r.size.x < view.x:
		var cx: float = r.get_center().x
		camera.limit_left = int(floor(cx - view.x / 2.0))
		camera.limit_right = int(ceil(cx + view.x / 2.0))
	else:
		camera.limit_left = int(r.position.x)
		camera.limit_right = int(r.end.x)
	if r.size.y < view.y:
		var cy: float = r.get_center().y
		camera.limit_top = int(floor(cy - view.y / 2.0))
		camera.limit_bottom = int(ceil(cy + view.y / 2.0))
	else:
		camera.limit_top = int(r.position.y)
		camera.limit_bottom = int(r.end.y)
	camera.reset_smoothing()
