class_name LedgeEdge
extends Area2D
## A one-way ledge along a plateau's front edge (master plan section 3,
## "Contextual One-Way Ledge Hopping"). When Neo stands at the edge facing
## down, the [E] key prompt floats over him; `interact` hops him down to the
## ground in front of the cliff (`Player.ledge_hop`). Climbing back up uses
## the stairs. On layer 8 (Interactables), so Neo's InteractArea finds it.

## The world y Neo lands on (just below the cliff face), set by the level.
var land_y: float = 0.0
var _prompt: Node2D


static func make(parent: Node, node_name: String, rect: Rect2, landing_y: float) -> LedgeEdge:
	var ledge := LedgeEdge.new()
	ledge.name = node_name
	ledge.land_y = landing_y
	ledge.collision_layer = 128  # Layer 8: Interactables
	ledge.collision_mask = 0
	ledge.monitoring = false
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.get_center()
	ledge.add_child(shape)
	parent.add_child(ledge, true)
	return ledge


func _ready() -> void:
	_prompt = Seat.SeatPrompt.new()
	_prompt.name = "Prompt"
	_prompt.set(&"text", "[E] Jump down")
	_prompt.visible = false
	_prompt.z_index = 20
	add_child(_prompt)


func _process(_delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	var show: bool = player != null and player.interact_area.overlaps_area(self) and can_hop(player)
	_prompt.visible = show
	if show:
		_prompt.global_position = player.global_position + Vector2(0, -38)


## Neo stands at the edge facing down, free to move, with clear ground below.
func can_hop(player: Player) -> bool:
	if player.facing != Vector2.DOWN or player.stairs != null or player.ground_height != 1:
		return false
	if player.state != Player.State.IDLE and player.state != Player.State.MOVE:
		return false
	if Dialogue.is_talking():
		return false
	return landing(player) != Vector2.INF


## Where Neo lands: straight down at the foot of the cliff. INF if that spot
## is solid (a tree, a rock) or not plain ground (water).
func landing(player: Player) -> Vector2:
	var land := Vector2(player.global_position.x, land_y)
	var level: Level = get_tree().current_scene as Level
	if level != null and level.terrain_height(land) != 0:
		return Vector2.INF
	var q := PhysicsPointQueryParameters2D.new()
	q.collision_mask = 1
	q.exclude = [player.get_rid()]
	for dx: float in [-3.0, 0.0, 3.0]:
		q.position = land + Vector2(dx, -2)
		for hit: Dictionary in get_world_2d().direct_space_state.intersect_point(q, 4):
			if not (hit.get("collider") is CharacterBody2D):
				return Vector2.INF
	return land


func interact(player: Player) -> void:
	if can_hop(player):
		player.ledge_hop(landing(player), 0)
