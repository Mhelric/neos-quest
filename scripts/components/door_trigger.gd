class_name DoorTrigger
extends Area2D
## Walk into it to change scene. Put it just outside a doorway; the target
## level needs a Marker2D in group `spawn_point` named `target_spawn`.

@export_file("*.tscn") var target_scene: String = ""
@export var target_spawn: StringName = &""
## Direction Neo faces after arriving.
@export var arrive_facing: Vector2 = Vector2.DOWN


func _ready() -> void:
	collision_layer = 128  # layer 8: Interactables
	collision_mask = 2     # layer 2: Player
	monitorable = false
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(&"player") or target_scene.is_empty():
		return
	SceneTransition.change_scene(target_scene, target_spawn, arrive_facing)
