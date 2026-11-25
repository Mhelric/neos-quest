class_name HitSurface
extends Area2D
## Something the sword can hit that isn't an enemy: walls, fences, boulders,
## furniture. Sits on layer 8 (Interactables) and plays its material's hit
## reaction (data/hit_materials.json) where the blade lands. AtlasProp makes
## one automatically when `hit_material` is set.

signal hit(damage: int, source_position: Vector2)

@export var material_id: StringName = &"wood"
## Optional CanvasItem that wobbles / flashes when hit.
@export var visual_path: NodePath

var visual: CanvasItem
## Optional: func(point: Vector2) -> CanvasItem, picks what reacts (e.g. the
## fence piece nearest to where a long fence surface was hit).
var pick_visual: Callable


func _ready() -> void:
	collision_layer = 128
	collision_mask = 0
	monitoring = false
	monitorable = true
	if visual == null and not visual_path.is_empty():
		visual = get_node_or_null(visual_path) as CanvasItem


## Adds a rectangular surface (rect in the parent's local space).
static func make(parent: Node, rect: Rect2, material: StringName, vis: CanvasItem = null) -> HitSurface:
	var s := HitSurface.new()
	s.name = "HitSurface"
	s.material_id = material
	s.visual = vis
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	s.add_child(shape)
	s.position = rect.get_center()
	parent.add_child(s)
	return s


func get_hit_material() -> StringName:
	return material_id


func take_hit(damage: int, source_position: Vector2) -> void:
	var point: Vector2 = impact_point(source_position)
	var vis: CanvasItem = pick_visual.call(point) as CanvasItem if pick_visual.is_valid() else visual
	HitMaterials.play(material_id, _fx_parent(), point, source_position, vis)
	hit.emit(damage, source_position)


## Where the blade meets this surface: the point of the shape nearest to
## Neo's sword height.
func impact_point(source_position: Vector2) -> Vector2:
	var aim: Vector2 = source_position + Vector2(0, -14)
	var r: Rect2 = global_rect()
	return Vector2(clampf(aim.x, r.position.x, r.end.x), clampf(aim.y, r.position.y, r.end.y))


func global_rect() -> Rect2:
	for c: Node in get_children():
		if c is CollisionShape2D and (c as CollisionShape2D).shape is RectangleShape2D:
			var size: Vector2 = ((c as CollisionShape2D).shape as RectangleShape2D).size
			var center: Vector2 = (c as CollisionShape2D).global_position
			return Rect2(center - size / 2.0, size)
	return Rect2(global_position, Vector2.ZERO)


func _fx_parent() -> Node:
	var scene: Node = get_tree().current_scene
	return scene if scene != null else get_parent()
