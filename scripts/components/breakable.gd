@tool
class_name Breakable
extends AtlasProp
## An AtlasProp the sword can break: tall grass, bushes, pots, crates.
## After `hits_to_break` hits it swaps to `broken_region` (cut stubble,
## shards, planks), stops blocking, bursts into its material's particles
## and rolls `drop_table` (data/drop_tables.json). Broken props come back
## when the area is entered again (the scene is rebuilt).

signal broken

@export var broken_region: Rect2 = Rect2()
@export var hits_to_break: int = 1
@export var drop_table: StringName = &""
## Optional in-between frames played after the hit (e.g. the middle frames
## of a 4-frame smash strip) before settling on `broken_region`.
@export var break_sequence: Array[Rect2] = []
@export var break_fps: float = 12.0

var is_broken: bool = false
var _hits: int = 0


## Builds a breakable in code (foot at `pos`, in the parent's space).
static func make(parent: Node, node_name: String, tex: Texture2D, whole: Rect2, cut: Rect2,
		material: StringName, pos: Vector2, base: Vector2, hits: int = 1, table: StringName = &"") -> Breakable:
	var b := Breakable.new()
	b.name = node_name
	b.atlas = tex
	b.region = whole
	b.broken_region = cut
	b.hit_material = material
	b.base_size = base
	b.hits_to_break = hits
	b.drop_table = table
	b.position = pos
	parent.add_child(b, true)
	return b


func _ready() -> void:
	super._ready()
	if not Engine.is_editor_hint() and hit_surface != null:
		hit_surface.hit.connect(_on_hit)


func _on_hit(_damage: int, source_position: Vector2) -> void:
	if is_broken:
		return
	_hits += 1
	if _hits >= hits_to_break:
		break_apart(source_position)


func break_apart(source_position: Vector2) -> void:
	if is_broken:
		return
	is_broken = true
	var scene: Node = get_tree().current_scene if get_tree().current_scene != null else get_parent()
	var center: Vector2 = global_position + Vector2(0, -region.size.y * 0.45)
	HitMaterials.play(hit_material, scene, center, source_position, null, 1.8)
	if hit_surface != null:
		hit_surface.queue_free()
		hit_surface = null
	base_size = Vector2.ZERO  # remnants never block
	disable_foliage_motion()
	anim_sheet = null  # an animated tuft or tree stops swaying once it's cut
	if not break_sequence.is_empty():
		var tween: Tween = create_tween()
		for r: Rect2 in break_sequence:
			tween.tween_callback(_show_region.bind(r))
			tween.tween_interval(1.0 / break_fps)
		tween.tween_callback(_settle_broken)
	else:
		_settle_broken()
	if drop_table != &"":
		_spawn_drop.call_deferred(scene, global_position + Vector2(0, -1), drop_table)
	broken.emit()


func _show_region(r: Rect2) -> void:
	region = r


func _settle_broken() -> void:
	if broken_region.size != Vector2.ZERO:
		region = broken_region
		# Stubble, shards and planks are low: they lie flat under Neo
		# instead of Y-sorting over his feet when he stands just behind.
		flat_on_floor = true
	else:
		visible = false


func _spawn_drop(scene: Node, pos: Vector2, table: StringName) -> void:
	if is_instance_valid(scene):
		Pickup.drop_from_table(scene, pos, table)
