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


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	if SceneTransition.last_spawn_id == &"":
		var marker: Node2D = _find_spawn(default_spawn)
		if marker != null:
			player.global_position = marker.global_position
		player.face(default_facing)
	_fit_camera(player)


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
