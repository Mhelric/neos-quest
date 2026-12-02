extends "res://scripts/levels/overworld_terrain.gd"
## The map maker's faster terrain preview: the same tiles, without the
## collision the editor never uses, and with the corner lookups cached.

## material -> {vertex: true}, filled on first use (one build per node).
var _vertices: Dictionary = {}


func _init() -> void:
	static_forest = true


func corner_index(c: Vector2i, material: String) -> int:
	if not _vertices.has(material):
		var found: Dictionary = {}
		for y: int in size.y:
			var row: String = _surfaces[y]
			var x: int = row.find(material)
			while x >= 0:
				for v: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
					found[Vector2i(x, y) + v] = true
				x = row.find(material, x + 1)
		_vertices[material] = found
	var set_: Dictionary = _vertices[material]
	return (1 if set_.has(c) else 0) | (2 if set_.has(c + Vector2i(1, 0)) else 0) \
			| (4 if set_.has(c + Vector2i(0, 1)) else 0) | (8 if set_.has(c + Vector2i(1, 1)) else 0)


func _build_collision() -> void:
	pass
