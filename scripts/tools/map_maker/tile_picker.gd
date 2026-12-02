extends Control
## Shows a tile sheet; drag over it to pick one tile or a block of tiles.

signal picked(region: Rect2i)

const TILE: int = 16

var texture: Texture2D
var zoom: float = 2.0
## Selection in tiles.
var region := Rect2i(0, 0, 1, 1)
var _from := Vector2i(-1, -1)


func show_sheet(tex: Texture2D) -> void:
	texture = tex
	region = Rect2i(0, 0, 1, 1)
	_resize()
	picked.emit(region)


func set_zoom(value: float) -> void:
	zoom = clampf(value, 1.0, 5.0)
	_resize()


func _resize() -> void:
	custom_minimum_size = Vector2(_grid()) * TILE * zoom
	queue_redraw()


func _grid() -> Vector2i:
	if texture == null:
		return Vector2i.ONE
	return Vector2i((texture.get_size() / TILE).ceil())


func _cell(at: Vector2) -> Vector2i:
	return Vector2i((at / (TILE * zoom)).floor()).clamp(Vector2i.ZERO, _grid() - Vector2i.ONE)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_from = _cell(event.position)
			_select(_from)
		elif _from.x >= 0:
			_from = Vector2i(-1, -1)
			picked.emit(region)
		accept_event()
	elif event is InputEventMouseMotion and _from.x >= 0:
		_select(_cell(event.position))


func _select(to: Vector2i) -> void:
	var a: Vector2i = _from.min(to)
	region = Rect2i(a, _from.max(to) - a + Vector2i.ONE)
	picked.emit(region)
	queue_redraw()


func _draw() -> void:
	if texture == null:
		return
	var step: float = TILE * zoom
	var grid: Vector2i = _grid()
	draw_rect(Rect2(Vector2.ZERO, Vector2(grid) * step), Color(0.13, 0.12, 0.17))
	draw_texture_rect(texture, Rect2(Vector2.ZERO, texture.get_size() * zoom), false)
	for x: int in grid.x + 1:
		draw_line(Vector2(x * step, 0), Vector2(x * step, grid.y * step), Color(1, 1, 1, 0.12))
	for y: int in grid.y + 1:
		draw_line(Vector2(0, y * step), Vector2(grid.x * step, y * step), Color(1, 1, 1, 0.12))
	draw_rect(Rect2(Vector2(region.position) * step, Vector2(region.size) * step), Color("#ffd25a"), false, 2.0)
