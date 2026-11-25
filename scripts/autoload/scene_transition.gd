extends CanvasLayer
## Fade-to-black scene changes with named spawn points.
## Registered as the `SceneTransition` autoload.
##
## Usage (e.g. from a door trigger):
##     SceneTransition.change_scene("res://scenes/levels/blacksmith_yard.tscn", &"from_house")
##
## In the target level, place a `Marker2D` in the group `spawn_point` whose
## node name matches the spawn id (`from_house`). The player must be in the
## group `player`. After the new scene loads, the player is moved onto that
## marker before the fade-in starts.

signal transition_started(target_path: String)
signal scene_ready(spawn_id: StringName)
signal transition_finished

const FADE_COLOR: Color = Color("#181822")
const SPAWN_GROUP: StringName = &"spawn_point"
const PLAYER_GROUP: StringName = &"player"

@export var fade_out_time: float = 0.25
@export var fade_in_time: float = 0.25

var is_transitioning: bool = false
## Spawn id used by the last change. Levels may read it in `_ready()`.
var last_spawn_id: StringName = &""
var last_facing: Vector2 = Vector2.DOWN

var _overlay: ColorRect


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay = ColorRect.new()
	_overlay.name = "FadeOverlay"
	_overlay.color = FADE_COLOR
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)


## Fades out, swaps to `scene_path`, places the player at `spawn_id`
## (if given), then fades back in. Ignored while another change is running.
func change_scene(scene_path: String, spawn_id: StringName = &"", facing: Vector2 = Vector2.ZERO) -> void:
	if is_transitioning:
		return
	if not ResourceLoader.exists(scene_path):
		push_error("SceneTransition: scene not found: %s" % scene_path)
		return

	is_transitioning = true
	last_spawn_id = spawn_id
	if facing != Vector2.ZERO:
		last_facing = facing
	transition_started.emit(scene_path)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	await _fade_to(1.0, fade_out_time)

	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneTransition: failed to load %s (error %d)" % [scene_path, err])
	else:
		await get_tree().scene_changed
		_place_player(spawn_id)
		scene_ready.emit(spawn_id)

	await _fade_to(0.0, fade_in_time)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_transitioning = false
	transition_finished.emit()


## Fade only, without changing scene (cutscenes, death, etc.).
func fade_out(duration: float = fade_out_time) -> void:
	await _fade_to(1.0, duration)


func fade_in(duration: float = fade_in_time) -> void:
	await _fade_to(0.0, duration)


func _fade_to(alpha: float, duration: float) -> void:
	if duration <= 0.0:
		_overlay.modulate.a = alpha
		return
	var tween: Tween = create_tween()
	tween.tween_property(_overlay, "modulate:a", alpha, duration)
	await tween.finished


func _place_player(spawn_id: StringName) -> void:
	if spawn_id == &"":
		return
	var player: Node2D = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player == null:
		push_warning("SceneTransition: no node in group '%s' to place at '%s'" % [PLAYER_GROUP, spawn_id])
		return
	for node: Node in get_tree().get_nodes_in_group(SPAWN_GROUP):
		if node.name == spawn_id and node is Node2D:
			player.global_position = (node as Node2D).global_position
			if player is CharacterBody2D:
				(player as CharacterBody2D).velocity = Vector2.ZERO
			if player.has_method(&"face"):
				player.call(&"face", last_facing)
			var camera: Camera2D = player.get_viewport().get_camera_2d()
			if camera != null:
				camera.reset_smoothing()
			return
	push_warning("SceneTransition: spawn point '%s' not found" % spawn_id)
