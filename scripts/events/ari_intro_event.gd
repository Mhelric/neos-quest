class_name AriIntroEvent
extends Node
## Story beat: once every enemy in the level is defeated, Ari flies in from
## the forest edge, introduces herself and joins Neo (flag `ari_joined`).
## Removes itself if she has already joined.

const FLAG: StringName = &"ari_joined"

## Where Ari starts, relative to Neo (off-screen, towards the forest).
@export var arrive_offset: Vector2 = Vector2(360, -130)
@export var start_delay: float = 1.2
## Optional Marker2D she flies in from (e.g. the forest gate). Overrides
## `arrive_offset` when set.
@export var arrive_marker: NodePath

var _running: bool = false
var _saw_enemies: bool = false


func _ready() -> void:
	if GameState.has_flag(FLAG):
		queue_free()


func _process(_delta: float) -> void:
	if _running:
		return
	var alive: int = 0
	for enemy: Node in get_tree().get_nodes_in_group(&"enemy"):
		if enemy.has_method(&"is_defeated") and bool(enemy.call(&"is_defeated")):
			continue
		alive += 1
	if alive > 0:
		_saw_enemies = true
	elif _saw_enemies:
		start(start_delay)


## Runs the event (also bound to F2 in the dev sandbox).
func start(delay: float = 0.0) -> void:
	if _running or GameState.has_flag(FLAG):
		return
	_running = true
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	var level: Level = get_tree().current_scene as Level
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	if level == null or player == null:
		_running = false
		return
	player.input_enabled = false
	var ari: AriCompanion = level.spawn_ari(player)
	var from: Vector2 = player.global_position + arrive_offset
	var marker: Node2D = get_node_or_null(arrive_marker) as Node2D if not arrive_marker.is_empty() else null
	if marker != null:
		from = marker.global_position
	ari.global_position = from
	var dx: float = from.x - player.global_position.x
	var side: float = signf(dx) if dx != 0.0 else 1.0
	ari.fly_to(player.global_position + Vector2(38.0 * side, -6.0))
	await ari.arrived
	player.face(ari.global_position - player.global_position)
	await get_tree().create_timer(0.25).timeout
	ari.talk_id("intro")
	await Dialogue.finished
	GameState.set_flag(FLAG)
	ari.start_following()
	player.input_enabled = true
	queue_free()
