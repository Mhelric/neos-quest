extends Node2D
## Everything the map maker draws over the map: grid, screen guides, height tints, warnings,
## selections and the preview of whatever the current tool would do.

const Consts := preload("res://scripts/tools/map_maker/maker_consts.gd")
const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const TILE: int = 16
const HEIGHT_TINTS: Dictionary = {
	"1": Color(1, 0.85, 0.2, 0.28), "2": Color(1, 0.45, 0.15, 0.36), "T": Color(0.1, 0.3, 0.9, 0.3),
}

var m                                  # the controller


func _init(controller: Node) -> void:
	m = controller
	name = "Overlay"
	z_index = 100


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if m.data == null:
		return
	var thin: float = 1.0 / m.camera.zoom.x
	var s: Vector2i = m.data.size()
	var px := Vector2(s * TILE)
	var layers: Dictionary = m.layer_visible
	if layers.get("heights", false):
		_heights(s)
	if layers.get("grid", true):
		for x: int in s.x + 1:
			draw_line(Vector2(x * TILE, 0), Vector2(x * TILE, px.y), Color(0, 0, 0, 0.18), thin)
		for y: int in s.y + 1:
			draw_line(Vector2(0, y * TILE), Vector2(px.x, y * TILE), Color(0, 0, 0, 0.18), thin)
	if layers.get("screens", false):
		for y: float in range(0, int(px.y), 180):
			for x: float in range(0, int(px.x), 320):
				draw_rect(Rect2(x, y, minf(320, px.x - x), minf(180, px.y - y)),
						Color(1, 1, 1, 0.7), false, thin * 2.0)
	draw_rect(Rect2(Vector2.ZERO, px), Color(1, 1, 1, 0.5), false, thin * 2.0)
	for item: Dictionary in m.problems:
		_outline(item["rect"], Color("#ff4d5e"), thin * 2.0)
	if layers.get("warnings", true):
		for item: Dictionary in m.warnings:
			_outline(item["rect"], Color("#ffd25a", 0.8), thin)
	_selection(thin)
	if not m.canvas_hovered():
		return
	_tool_preview(thin)


func _heights(s: Vector2i) -> void:
	for y: int in s.y:
		for x: int in s.x:
			var cell := Rect2(Vector2(x, y) * TILE, Vector2(TILE, TILE))
			if m.faces.has(Vector2i(x, y)):
				draw_rect(cell, Color(0.9, 0.1, 0.2, 0.3))
			elif HEIGHT_TINTS.has(m.data.heights[y][x]):
				draw_rect(cell, HEIGHT_TINTS[m.data.heights[y][x]])


func _outline(cells: Rect2i, colour: Color, width: float) -> void:
	draw_rect(Rect2(Vector2(cells.position * TILE), Vector2(cells.size * TILE)), colour, false, width)


func _fill(cell: Vector2i, colour: Color) -> void:
	draw_rect(Rect2(Vector2(cell * TILE), Vector2(TILE, TILE)), colour)


## A dashed rectangle (white over dark, so it shows on any ground).
func _dashed(r: Rect2, thin: float) -> void:
	var corners: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i: int in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		draw_line(a, b, Color(0, 0, 0, 0.7), thin * 3.0)
		draw_dashed_line(a, b, Color.WHITE, thin * 2.0, 5.0 * thin)


## Text that stays the same size on screen however far you zoom.
func _label(text: String, at: Vector2, colour: Color = Color.WHITE) -> void:
	var z: float = 1.0 / m.camera.zoom.x
	draw_set_transform(at, 0.0, Vector2(z, z))
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, colour)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _selection(thin: float) -> void:
	if m.sel_rect.has_area():
		var r := Rect2(Vector2(m.sel_rect.position * TILE), Vector2(m.sel_rect.size * TILE))
		draw_rect(r, Color(0.4, 0.7, 1.0, 0.12))
		_dashed(r, thin)
		_label("%d x %d" % [m.sel_rect.size.x, m.sel_rect.size.y], r.position + Vector2(0, -4.0 * thin))
	for i: int in m.sel_objects:
		if i >= m.data.objects.size():
			continue
		var o: Dictionary = m.data.objects[i]
		draw_rect(m.object_box(o).grow(1.0), Color("#6ee07a"), false, thin * 2.0)
		draw_circle(o["pos"] as Vector2, 2.0 * thin * 1.5, Color("#6ee07a"))
	if m.tools.box_px.has_area():
		draw_rect(m.tools.box_px, Color(0.4, 0.9, 0.5, 0.12))
		_dashed(m.tools.box_px, thin)


func _tool_preview(thin: float) -> void:
	var at: Vector2 = m.mouse_world()
	var c: Vector2i = m.cell_of(at)
	var erase: bool = m.tools.button == MOUSE_BUTTON_RIGHT
	var tint := Color(1, 0.35, 0.35, 0.34) if erase else Color(1, 1, 1, 0.3)
	if m.clip.armed:
		_paste_preview(at, thin)
		return
	if not m.tools.preview_cells.is_empty():
		for cell: Vector2i in m.tools.preview_cells:
			_fill(cell, tint)
		return
	match m.mode:
		Consts.Mode.FEATURES:
			var f: Dictionary = m.feature_at(c)
			var colour := Color("#6ee07a") if f["problem"] == "" else Color("#ff4d5e")
			for cell: Vector2i in f["cells"]:
				_outline(Rect2i(cell, Vector2i.ONE), colour, thin * 2.0)
		Consts.Mode.TILES:
			if m.tool == Consts.Tool.PENCIL or m.tool == Consts.Tool.LINE:
				_outline(Rect2i(c, m.tile_region.size), Color.WHITE, thin)
			else:
				_outline(Rect2i(c, Vector2i.ONE), Color.WHITE, thin * 2.0)
		Consts.Mode.OBJECTS:
			_objects_preview(at, thin)
		Consts.Mode.PREFABS:
			_outline(Rect2i(c, Vector2i.ONE), Color.WHITE, thin * 2.0)
		_:
			if m.tool == Consts.Tool.PENCIL:
				for cell: Vector2i in m.tools.brush_cells(c):
					_fill(cell, Color(1, 1, 1, 0.16))
				var half: Vector2i = Vector2i.ONE * ((m.brush - 1) / 2)
				if not m.brush_round:
					_outline(Rect2i(c - half, Vector2i(m.brush, m.brush)), Color.WHITE, thin * 2.0)
			else:
				_outline(Rect2i(c, Vector2i.ONE), Color.WHITE, thin * 2.0)


func _objects_preview(at: Vector2, thin: float) -> void:
	match m.tool:
		Consts.Tool.PAINT:
			draw_arc(at, m.paint_radius, 0.0, TAU, 48, Color(1, 1, 1, 0.85), thin * 2.0)
			draw_circle(at, m.paint_radius, Color(1, 1, 1, 0.07))
		Consts.Tool.SELECT, Consts.Tool.ERASE:
			var i: int = m.object_under(at)
			if i >= 0:
				var colour := Color("#ff6e6e") if m.tool == Consts.Tool.ERASE else Color.WHITE
				draw_rect(m.object_box(m.data.objects[i]).grow(1.0), colour, false, thin * 2.0)


func _paste_preview(at: Vector2, thin: float) -> void:
	var origin: Vector2 = m.clip.origin_px(at)
	var r := Rect2(origin, Vector2(m.clip.clip.size() * TILE))
	_dashed(r, thin)
	_label("click to stamp, Esc to finish", r.position + Vector2(0, r.size.y + 14.0 * thin))
