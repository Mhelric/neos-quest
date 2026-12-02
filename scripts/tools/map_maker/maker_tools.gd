extends RefCounted
## What every tool does on a press, a drag and a release. The controller (map_maker.gd) owns
## the map and the state; this file only decides which cells and sprites change.

const Consts := preload("res://scripts/tools/map_maker/maker_consts.gd")
const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const Auto := preload("res://scripts/tools/map_maker/maker_auto.gd")
const TILE: int = 16

var m                                          # the controller
## MOUSE_BUTTON_LEFT / RIGHT while a stroke is running, else 0.
var button: int = 0
## Cells a shape tool (line, rect, oval) would change: the overlay draws them.
var preview_cells: Array[Vector2i] = []
## The object box-select rectangle in px (zero size = none).
var box_px := Rect2()

var _kind: String = ""
var _snap: Dictionary = {}
var _from_cell := Vector2i.ZERO
var _last_cell := Vector2i.ZERO
var _from_px := Vector2.ZERO
var _last_px := Vector2.ZERO
var _shift: bool = false
var _move_orig: Dictionary = {}
var _dab_travel: float = 0.0


func _init(controller: Node) -> void:
	m = controller


func active() -> bool:
	return button != 0


## Which lockable layer the current mode edits.
func layer_of_mode() -> String:
	match m.mode:
		Consts.Mode.OBJECTS:
			return "objects"
		Consts.Mode.TILES:
			return "tiles"
		Consts.Mode.PREFABS:
			return ""
	return "terrain"


# ------------------------------------------------------------------ press

func press(btn: int, at: Vector2, mods: Dictionary) -> void:
	if m.clip.armed:
		if btn == MOUSE_BUTTON_LEFT:
			m.clip.commit(at)
		else:
			m.clip.cancel()
		return
	var erase: bool = btn == MOUSE_BUTTON_RIGHT
	var layer: String = layer_of_mode()
	if layer != "" and m.is_locked(layer) and not (m.tool == Consts.Tool.SELECT and not erase):
		m.notice = "%s are locked. Unlock them in View > Layers." % layer.capitalize()
		return
	button = btn
	_snap = m.data.snapshot()
	m.stroke_changed = false
	m.notice = ""
	_from_cell = m.cell_of(at)
	_last_cell = _from_cell
	_from_px = at
	_last_px = at
	_shift = bool(mods.get("shift", false))
	preview_cells = []
	box_px = Rect2()
	_kind = ""
	match m.mode:
		Consts.Mode.FEATURES:
			_kind = "feature"
			if erase:
				m.erase_feature(_from_cell)
			else:
				m.place_feature(_from_cell)
		Consts.Mode.OBJECTS:
			_press_object(at, erase)
		_:
			_press_terrain(at, erase)


func _press_terrain(_at: Vector2, erase: bool) -> void:
	match m.tool:
		Consts.Tool.LINE, Consts.Tool.RECT, Consts.Tool.ELLIPSE:
			_kind = "shape"
			preview_cells = shape_cells(_from_cell, _from_cell, _shift)
		Consts.Tool.FILL:
			_kind = "once"
			var n: int = fill(_from_cell, erase)
			m.notice = "Filled %d cells." % n if n >= 0 else "Fill works on Land and Ground."
		Consts.Tool.REPLACE:
			_kind = "once"
			var n: int = replace(_from_cell, erase)
			m.notice = "Swapped %d cells." % n if n >= 0 else "Nothing to swap here."
		Consts.Tool.SELECT:
			_kind = "region"
			m.select_objects([])
			m.set_sel_rect(Rect2i(_from_cell, Vector2i.ONE).intersection(Rect2i(Vector2i.ZERO, m.data.size())))
		_:
			_kind = "paint"
			paint_at(_from_cell, erase)


func _press_object(at: Vector2, erase: bool) -> void:
	match m.tool:
		Consts.Tool.PENCIL:
			if erase:
				_kind = "erase_objs"
				erase_object_at(at)
				return
			var id: String = m.picks[Consts.Mode.OBJECTS]
			var e: Dictionary = Catalog.entry(id)
			if e.is_empty():
				return
			var spot: Vector2 = m.object_spot(e, at, _shift)
			m.place_object(id, spot)
			_from_px = spot
			_kind = "lay" if String(e.get("kind", "")) == "fence" or (e.get("cell", false) and e.has("scatter")) \
					else ("scatter" if e.has("scatter") else "single")
		Consts.Tool.PAINT:
			if erase:
				_kind = "erase_dab"
				m.erase_objects_in_circle(at, m.paint_radius)
			else:
				_kind = "dab"
				_dab_travel = 0.0
				dab(at)
		Consts.Tool.ERASE:
			_kind = "erase_objs"
			erase_object_at(at)
		Consts.Tool.SELECT:
			if erase:
				_kind = "erase_objs"
				erase_object_at(at)
				return
			var hit: int = m.object_under(at)
			if hit >= 0:
				if _shift:
					m.toggle_object_selection(hit)
				elif not m.sel_objects.has(hit):
					m.select_objects([hit])
				if m.sel_objects.has(hit):
					_kind = "move"
					_move_orig = {}
					for i: int in m.sel_objects:
						_move_orig[i] = m.data.objects[i]["pos"]
			else:
				_kind = "box"
				if not _shift:
					m.select_objects([])
				box_px = Rect2(at, Vector2.ZERO)


# ------------------------------------------------------------------- drag

func drag(at: Vector2, mods: Dictionary) -> void:
	if button == 0:
		return
	var cell: Vector2i = m.cell_of(at)
	var erase: bool = button == MOUSE_BUTTON_RIGHT
	var shift: bool = bool(mods.get("shift", false))
	match _kind:
		"paint":
			if cell != _last_cell:
				# Walk the line so a fast drag leaves no gaps.
				var steps: int = maxi(absi(cell.x - _last_cell.x), absi(cell.y - _last_cell.y))
				for i: int in range(1, steps + 1):
					paint_at(Vector2i(Vector2(_last_cell).lerp(Vector2(cell), float(i) / steps).round()), erase)
		"shape":
			if cell != _last_cell or shift != _shift:
				_shift = shift
				preview_cells = shape_cells(_from_cell, cell, shift)
		"region":
			m.set_sel_rect(rect_between(_from_cell, cell))
		"feature":
			if erase and cell != _last_cell:
				m.erase_feature(cell)
		"lay":
			var e: Dictionary = Catalog.entry(m.picks[Consts.Mode.OBJECTS])
			var steps: int = maxi(absi(cell.x - _last_cell.x), absi(cell.y - _last_cell.y))
			for i: int in range(1, steps + 1):
				var on_line := Vector2i(Vector2(_last_cell).lerp(Vector2(cell), float(i) / steps).round())
				m.place_object(m.picks[Consts.Mode.OBJECTS], m.object_spot(e, Vector2(on_line * TILE), shift))
		"scatter":
			var e: Dictionary = Catalog.entry(m.picks[Consts.Mode.OBJECTS])
			var spot: Vector2 = m.object_spot(e, at, shift)
			if spot.distance_to(_from_px) >= float(e["scatter"]):
				if m.place_object(m.picks[Consts.Mode.OBJECTS], spot):
					_from_px = spot
		"dab":
			_dab_travel += at.distance_to(_last_px)
			if _dab_travel >= maxf(4.0, m.paint_spacing * 0.6):
				_dab_travel = 0.0
				dab(at)
		"erase_dab":
			m.erase_objects_in_circle(at, m.paint_radius)
		"erase_objs":
			erase_object_at(at)
		"move":
			_move(at, shift)
		"box":
			box_px = Rect2(_from_px, at - _from_px).abs()
	_last_cell = cell
	_last_px = at


func _move(at: Vector2, fine: bool) -> void:
	var delta: Vector2 = at - _from_px
	var limit := Vector2(m.data.size() * TILE)
	for i: int in _move_orig:
		if i >= m.data.objects.size():
			continue
		var e: Dictionary = Catalog.entry(m.data.objects[i]["id"])
		var orig: Vector2 = _move_orig[i]
		var next: Vector2
		if e.get("cell", false):
			next = orig + (delta / float(TILE)).round() * float(TILE)
		else:
			next = (orig + delta).snappedf(1.0 if fine else 4.0)
		next = next.clamp(Vector2.ZERO, limit)
		if m.data.objects[i]["pos"] != next:
			m.data.objects[i]["pos"] = next
			m.touched("objects")


# ---------------------------------------------------------------- release

func release() -> void:
	if button == 0:
		return
	var erase: bool = button == MOUSE_BUTTON_RIGHT
	match _kind:
		"shape":
			_apply_shape(erase)
		"region":
			if _from_cell == _last_cell:
				m.set_sel_rect(Rect2i())
		"box":
			var picked: Array[int] = m.data.objects_in(box_px)
			if _shift:
				for i: int in m.sel_objects:
					if not picked.has(i):
						picked.append(i)
			m.select_objects(picked)
	var changed: bool = m.stroke_changed
	button = 0
	_kind = ""
	preview_cells = []
	box_px = Rect2()
	if changed:
		m.push_undo(_snap)
		m.mark_changed()


## Abandons the stroke in progress and restores the map to how it was.
func cancel() -> void:
	if button == 0:
		return
	if m.stroke_changed:
		m.data.restore(_snap)
		m.refresh_all()
	button = 0
	_kind = ""
	preview_cells = []
	box_px = Rect2()


# ----------------------------------------------------------------- shapes

static func rect_between(a: Vector2i, b: Vector2i) -> Rect2i:
	var from: Vector2i = a.min(b)
	return Rect2i(from, a.max(b) - from + Vector2i.ONE)


## The cells a brush of the current size covers around `centre`.
func brush_cells(centre: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var size: int = m.brush
	if m.mode == Consts.Mode.DECALS or m.mode == Consts.Mode.TILES:
		size = 1
	var from: int = -(size - 1) / 2
	for dy: int in size:
		for dx: int in size:
			if m.brush_round and size > 2:
				var off := Vector2(dx - (size - 1) / 2.0, dy - (size - 1) / 2.0)
				if off.length() > size / 2.0 - 0.15:
					continue
			out.append(centre + Vector2i(from + dx, from + dy))
	return out


func shape_cells(a: Vector2i, b: Vector2i, square: bool = false) -> Array[Vector2i]:
	match m.tool:
		Consts.Tool.LINE:
			return line_cells(a, _snap_line(a, b) if square else b)
		Consts.Tool.RECT:
			return rect_cells(a, _square_end(a, b) if square else b, m.shape_filled)
		Consts.Tool.ELLIPSE:
			return ellipse_cells(a, _square_end(a, b) if square else b, m.shape_filled)
	return [a]


static func _square_end(a: Vector2i, b: Vector2i) -> Vector2i:
	var d: Vector2i = b - a
	var n: int = maxi(absi(d.x), absi(d.y))
	return a + Vector2i(n * (1 if d.x >= 0 else -1), n * (1 if d.y >= 0 else -1))


## Shift on a line: lock it to a straight, vertical or 45 degree direction.
static func _snap_line(a: Vector2i, b: Vector2i) -> Vector2i:
	var d: Vector2i = b - a
	if absi(d.x) > 2 * absi(d.y):
		return Vector2i(b.x, a.y)
	if absi(d.y) > 2 * absi(d.x):
		return Vector2i(a.x, b.y)
	return _square_end(a, b)


func line_cells(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var seen: Dictionary = {}
	var out: Array[Vector2i] = []
	var steps: int = maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i: int in steps + 1:
		var p := Vector2i(Vector2(a).lerp(Vector2(b), float(i) / maxf(steps, 1.0)).round())
		for c: Vector2i in brush_cells(p):
			if not seen.has(c):
				seen[c] = true
				out.append(c)
	return out


static func rect_cells(a: Vector2i, b: Vector2i, filled: bool) -> Array[Vector2i]:
	var r: Rect2i = rect_between(a, b)
	var out: Array[Vector2i] = []
	for y: int in range(r.position.y, r.end.y):
		for x: int in range(r.position.x, r.end.x):
			if filled or x == r.position.x or x == r.end.x - 1 or y == r.position.y or y == r.end.y - 1:
				out.append(Vector2i(x, y))
	return out


static func ellipse_cells(a: Vector2i, b: Vector2i, filled: bool) -> Array[Vector2i]:
	var r: Rect2i = rect_between(a, b)
	var centre := Vector2(r.position) + Vector2(r.size) / 2.0
	var radius := Vector2(r.size) / 2.0
	var inside: Dictionary = {}
	for y: int in range(r.position.y, r.end.y):
		for x: int in range(r.position.x, r.end.x):
			var d := Vector2((x + 0.5 - centre.x) / radius.x, (y + 0.5 - centre.y) / radius.y)
			if d.length_squared() <= 1.0:
				inside[Vector2i(x, y)] = true
	var out: Array[Vector2i] = []
	for c: Vector2i in inside:
		if filled:
			out.append(c)
			continue
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not inside.has(c + d):
				out.append(c)
				break
	return out


func _apply_shape(erase: bool) -> void:
	if preview_cells.is_empty():
		return
	if m.mode == Consts.Mode.TILES:
		var low := Vector2i(1 << 20, 1 << 20)
		for c: Vector2i in preview_cells:
			low = low.min(c)
		for c: Vector2i in preview_cells:
			if erase:
				erase_stamp(c)
			else:
				stamp_cell(c, m.tile_region.position + Vector2i(
						posmod(c.x - low.x, m.tile_region.size.x), posmod(c.y - low.y, m.tile_region.size.y)))
		return
	for c: Vector2i in preview_cells:
		paint_cell(c, erase)


# ------------------------------------------------------- terrain painting

## The pencil: one click or one step of a drag.
func paint_at(cell: Vector2i, erase: bool) -> void:
	if m.mode == Consts.Mode.TILES:
		if erase:
			erase_stamp(cell)
		else:
			# A picked block repeats in its own steps while dragging.
			var off: Vector2i = cell - _from_cell
			if posmod(off.x, m.tile_region.size.x) == 0 and posmod(off.y, m.tile_region.size.y) == 0:
				stamp_at(cell)
		return
	for c: Vector2i in brush_cells(cell):
		paint_cell(c, erase)


## One cell of Land, Ground or Decals paint (`erase` = right button).
func paint_cell(c: Vector2i, erase: bool) -> void:
	var data: RefCounted = m.data
	if not data.inside(c):
		return
	match m.mode:
		Consts.Mode.LAND:
			var value: String = "0" if erase else String(m.picks[Consts.Mode.LAND])
			if data.put("heights", c, value):
				if value == "T":
					data.put("surfaces", c, ".")
					data.put("features", c, ".")
					data.decals.erase(c)
				m.touched("terrain")
		Consts.Mode.GROUND:
			var value: String = "." if erase else String(m.picks[Consts.Mode.GROUND])
			if data.char_at("heights", c) != "T" and data.put("surfaces", c, value):
				if value != ".":
					data.decals.erase(c)
				m.touched("terrain")
		Consts.Mode.DECALS:
			if erase:
				if data.decals.erase(c):
					m.touched("terrain")
			elif data.char_at("heights", c) != "T" and data.decals.get(c, "") != m.picks[Consts.Mode.DECALS]:
				data.decals[c] = m.picks[Consts.Mode.DECALS]
				m.touched("terrain")


## One stamp block (the picked tiles) with its top-left at `origin`.
func stamp_at(origin: Vector2i) -> void:
	for dy: int in m.tile_region.size.y:
		for dx: int in m.tile_region.size.x:
			stamp_cell(origin + Vector2i(dx, dy), m.tile_region.position + Vector2i(dx, dy))


func stamp_cell(c: Vector2i, atlas: Vector2i) -> void:
	if not m.data.inside(c) or m.tile_sheet == "":
		return
	var key := Vector3i(c.x, c.y, m.tile_layer)
	var value: Dictionary = {"sheet": m.tile_sheet, "atlas": atlas}
	if m.data.stamps.get(key, {}) != value:
		m.data.stamps[key] = value
		m.touched("stamps")


## Removes the picked layer's tile, or the topmost one if that layer is empty.
func erase_stamp(c: Vector2i) -> void:
	for layer_index: int in [m.tile_layer, 2, 1, 0]:
		if m.data.stamps.erase(Vector3i(c.x, c.y, layer_index)):
			m.touched("stamps")
			return


## Flood fill on Land or Ground (limited to the selection when the click is inside it).
## Returns the cells filled, or -1 if the mode can't fill.
func fill(start: Vector2i, erase: bool) -> int:
	if not m.data.inside(start) or (m.mode != Consts.Mode.LAND and m.mode != Consts.Mode.GROUND):
		return -1
	var grid_name: String = "heights" if m.mode == Consts.Mode.LAND else "surfaces"
	var limit := Rect2i(Vector2i.ZERO, m.data.size())
	if m.sel_rect.has_area() and m.sel_rect.has_point(start):
		limit = m.sel_rect
	var from: String = m.data.char_at(grid_name, start)
	var seen: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if limit.has_point(n) and not seen.has(n) and m.data.char_at(grid_name, n) == from:
				seen[n] = true
				queue.append(n)
	for c: Vector2i in seen:
		paint_cell(c, erase)
	return seen.size()


## Swap: every cell that matches the one clicked becomes the current pick. Returns how many,
## or -1 when nothing matched.
func replace(start: Vector2i, erase: bool) -> int:
	var data: RefCounted = m.data
	if not data.inside(start):
		return -1
	var limit := Rect2i(Vector2i.ZERO, data.size())
	if m.sel_rect.has_area():
		limit = m.sel_rect
	var count: int = 0
	match m.mode:
		Consts.Mode.LAND, Consts.Mode.GROUND:
			var grid_name: String = "heights" if m.mode == Consts.Mode.LAND else "surfaces"
			var from: String = data.char_at(grid_name, start)
			for y: int in range(limit.position.y, limit.end.y):
				for x: int in range(limit.position.x, limit.end.x):
					var c := Vector2i(x, y)
					if data.char_at(grid_name, c) == from:
						paint_cell(c, erase)
						count += 1
		Consts.Mode.DECALS:
			if not data.decals.has(start):
				return -1
			var kind: String = data.decals[start]
			for c: Vector2i in data.decals.keys():
				if data.decals[c] == kind and limit.has_point(c):
					if erase:
						data.decals.erase(c)
					else:
						data.decals[c] = m.picks[Consts.Mode.DECALS]
					count += 1
			m.touched("terrain")
		Consts.Mode.TILES:
			var found: Dictionary = {}
			for layer_index: int in [m.tile_layer, 2, 1, 0]:
				var key := Vector3i(start.x, start.y, layer_index)
				if data.stamps.has(key):
					found = (data.stamps[key] as Dictionary).duplicate()
					break
			if found.is_empty():
				return -1
			for key: Vector3i in data.stamps.keys():
				var st: Dictionary = data.stamps[key]
				if st["sheet"] == found["sheet"] and st["atlas"] == found["atlas"] \
						and limit.has_point(Vector2i(key.x, key.y)):
					if erase:
						data.stamps.erase(key)
					else:
						data.stamps[key] = {"sheet": m.tile_sheet, "atlas": m.tile_region.position}
					count += 1
			m.touched("stamps")
	return count if count > 0 else -1


# ---------------------------------------------------------------- sprites

func erase_object_at(at: Vector2) -> void:
	var i: int = m.object_under(at)
	if i >= 0:
		m.data.objects.remove_at(i)
		m.select_objects([])
		m.touched("objects")


## One dab of the paint brush: `density` tries inside the brush circle.
func dab(at: Vector2) -> int:
	var ids: PackedStringArray = m.paint_ids()
	if ids.is_empty():
		return 0
	var faces: Dictionary = m.faces
	var placed: int = 0
	for _i: int in m.paint_density:
		var id: String = ids[m.rng.randi() % ids.size()]
		var e: Dictionary = Catalog.entry(id)
		if e.is_empty():
			continue
		var angle: float = m.rng.randf() * TAU
		var radius: float = sqrt(m.rng.randf()) * m.paint_radius
		var p: Vector2 = at + Vector2(cos(angle), sin(angle)) * radius
		if m.paint_jitter > 0.0:
			p += Vector2(m.rng.randf_range(-m.paint_jitter, m.paint_jitter),
					m.rng.randf_range(-m.paint_jitter, m.paint_jitter))
		p = m.object_spot(e, p, false)
		if not Rect2(Vector2.ZERO, Vector2(m.data.size() * TILE) + Vector2.ONE).has_point(p):
			continue
		if not Auto.ground_ok(m.data, faces, Vector2i(((p - Vector2(0, 1)) / float(TILE)).floor()), id, false):
			continue
		if not e.get("cell", false) and _crowded(p):
			continue
		if m.place_object(id, p):
			placed += 1
	return placed


## Is another sprite closer than the paint spacing?
func _crowded(p: Vector2) -> bool:
	for o: Dictionary in m.data.objects:
		if (o["pos"] as Vector2).distance_to(p) < m.paint_spacing:
			return true
	return false
