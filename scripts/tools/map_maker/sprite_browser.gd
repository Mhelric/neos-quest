extends VBoxContainer
## The map maker's sprite palette (docs/map_maker_v2_contract.md).
##
## Big, crisp thumbnails (integer-scaled, nearest filtered) in a virtualised grid, so 700+
## sprites stay smooth; search, a group filter with previous/next steppers, Favorites and
## Recent views, a size slider (also Ctrl + mouse wheel), a brush set (Ctrl/Shift-click
## several sprites) and a large animated preview of the current pick.
## Preferences (size, favorites, recent, last view) live in `map_maker_ui.cfg` next to the
## maker's autosave, in a file of their own so the maker's own config writes can't wipe them.

const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const Session := preload("res://scripts/tools/map_maker/map_session.gd")
const Style := preload("res://scripts/tools/map_maker/widget_style.gd")

## A sprite was clicked (plain click).
signal picked(id: String)
## Ctrl/Shift-click built a brush set of several sprites (paint mode picks randomly from it).
## An empty set means the brush set was cleared.
signal multi_picked(ids: PackedStringArray)

const MIN_THUMB: int = 48
const MAX_THUMB: int = 160
const THUMB_STEP: int = 8
const RECENT_MAX: int = 12
const PREFS_FILE: String = "map_maker_ui.cfg"

## Thumbnail edge in px (48 to 160, steps of 8). Remembered between sessions.
var thumb_size: int = 96:
	set(value):
		thumb_size = clampi(roundi(value / float(THUMB_STEP)) * THUMB_STEP, MIN_THUMB, MAX_THUMB)
		_apply_thumb()
var selected_id: String = ""
var favorites: PackedStringArray = PackedStringArray()
var recent: PackedStringArray = PackedStringArray()
## How long the last refresh() took (ms); the tests keep it under 100 with 800 entries.
var rebuild_ms: float = 0.0

var _view: String = "all"                 # "all", "fav" or "recent"
var _group_name: String = ""               # "" = every group
var _group_list: Array[String] = []
var _group_sig: String = ""
var _multi: PackedStringArray = PackedStringArray()
var _anchor: int = -1
var _loading: bool = true
var _hover_id: String = ""
var _preview_id: String = ""
var _collapsed: Dictionary = {}

var _search: LineEdit
var _view_buttons: Dictionary = {}
var _count: Label
var _group_prev: Button
var _group_next: Button
var _group_menu: OptionButton
var _slider: HSlider
var _size_label: Label
var _scroll: ScrollContainer
var _grid: _Grid
var _preview: _Preview
var _name: Label
var _id_label: Label
var _meta: Label
var _dims: Label
var _solid: Label
var _tags: Label
var _fav_button: Button
var _set_label: Label
var _clear_set: Button


# ------------------------------------------------------------------ the grid

## The scrolling thumbnail grid. Draws only the cards that are on screen.
class _Grid extends Control:
	const Style := preload("res://scripts/tools/map_maker/widget_style.gd")
	const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
	const LABEL_H: int = 18
	const HEADER_H: int = 26
	const GAP: int = 3

	signal card_clicked(index: int, ctrl: bool, shift: bool)
	signal favorite_clicked(index: int)
	signal size_wheel(direction: int)
	## The sprite under the mouse changed ("" = none).
	signal hover_changed(id: String)
	signal header_clicked(group: String, ctrl: bool)

	var thumb: int = 96
	var ids: Array[String] = []
	var group_headers: bool = false
	var collapsed: Dictionary = {}
	var empty_text: String = "No sprites here"
	var selected: String = ""
	var multi: PackedStringArray = PackedStringArray()
	var favs: PackedStringArray = PackedStringArray()
	var cards: Array[Rect2] = []
	var headers: Array[Dictionary] = []
	var hover: int = -1
	var clock: float = 0.0

	var _labels: Dictionary = {}
	var _sheets: Dictionary = {}
	var _wanted: Dictionary = {}
	var _load_queued: bool = false
	var _star_off: Texture2D
	var _star_on: Texture2D
	var _sb_normal: StyleBoxFlat
	var _sb_hover: StyleBoxFlat
	var _sb_selected: StyleBoxFlat
	var _sb_set: StyleBoxFlat


	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_PASS
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		set_process(false)
		resized.connect(relayout)
		_star_off = Style.star_icon(false)
		_star_on = Style.star_icon(true)
		_sb_normal = Style.box(Style.CARD, 6, Style.BORDER, 1, 0)
		_sb_hover = Style.box(Style.HOVER, 6, Style.DIM, 1, 0)
		_sb_selected = Style.box(Style.HOVER, 6, Style.GOLD, 2, 0)
		_sb_set = Style.box(Style.CARD, 6, Style.TEAL, 2, 0)


	## Lays the cards out in rows that fill the width (called on any size or filter change).
	func relayout() -> void:
		cards.clear()
		headers.clear()
		_labels.clear()
		var had_hover: bool = hover >= 0
		hover = -1
		set_process(false)
		if had_hover:
			hover_changed.emit("")
		var w: float = maxf(size.x, 60.0)
		var base_w: float = thumb + 6.0
		var cols: int = maxi(1, int((w - GAP) / (base_w + GAP)))
		var card_w: float = (w - GAP * (cols + 1)) / cols
		var card_h: float = thumb + 6.0 + LABEL_H
		var y: float = GAP
		var col: int = 0
		var have_group: bool = false
		var last_group: String = ""
		var counts: Dictionary = {}
		if group_headers:
			for id: String in ids:
				var g0: String = String(Catalog.entry(id).get("group", ""))
				counts[g0] = int(counts.get(g0, 0)) + 1
		var hidden: bool = false
		for id: String in ids:
			if group_headers:
				var g: String = String(Catalog.entry(id).get("group", ""))
				if not have_group or g != last_group:
					if col != 0:
						y += card_h + GAP
						col = 0
					hidden = collapsed.has(g)
					headers.append({"y": y, "group": g, "collapsed": hidden, "text": "%s  (%d)" % [g, counts[g]]})
					y += HEADER_H
					last_group = g
					have_group = true
				if hidden:
					cards.append(Rect2())       # keeps cards aligned with ids; takes no room
					continue
			cards.append(Rect2(GAP + col * (card_w + GAP), y, card_w, card_h))
			col += 1
			if col == cols:
				col = 0
				y += card_h + GAP
		if col != 0:
			y += card_h + GAP
		custom_minimum_size.y = maxf(y + GAP, 90.0)
		queue_redraw()


	## A sheet texture, or null until it has been loaded. Loading happens outside _draw:
	## a texture first loaded inside a draw callback is drawn as a white box.
	func sheet_texture(path: String) -> Texture2D:
		if _sheets.has(path):
			return _sheets[path]
		_wanted[path] = true
		if not _load_queued:
			_load_queued = true
			_load_wanted.call_deferred()
		return null


	func _load_wanted() -> void:
		_load_queued = false
		for path: String in _wanted:
			_sheets[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
		_wanted.clear()
		queue_redraw()


	func rect_of(id: String) -> Rect2:
		var i: int = ids.find(id)
		return cards[i] if i >= 0 and i < cards.size() else Rect2()


	func index_at(p: Vector2) -> int:
		for i: int in cards.size():
			var r: Rect2 = cards[i]
			if r.size == Vector2.ZERO:
				continue
			if p.y < r.position.y:
				break
			if r.has_point(p):
				return i
		return -1


	## The header row under `p`, or -1.
	func header_at(p: Vector2) -> int:
		for i: int in headers.size():
			var y: float = headers[i]["y"]
			if p.y >= y and p.y < y + HEADER_H and p.x >= 4.0 and p.x <= size.x - 4.0:
				return i
		return -1


	## Where a header row is (for tests): its rectangle in this control.
	func header_rect(group: String) -> Rect2:
		for h: Dictionary in headers:
			if h["group"] == group:
				return Rect2(4.0, float(h["y"]), size.x - 8.0, HEADER_H)
		return Rect2()


	static func star_rect(card: Rect2) -> Rect2:
		return Rect2(card.end.x - 22, card.position.y + 2, 20, 20)


	## Integer zoom for a sprite inside `box`: whole multiples up (to 8x), whole divisors down.
	static func fit_scale(sprite: Vector2, box: Vector2) -> float:
		if sprite.x <= 0.0 or sprite.y <= 0.0 or box.x <= 0.0 or box.y <= 0.0:
			return 1.0
		var ratio: float = maxf(sprite.x / box.x, sprite.y / box.y)
		if ratio <= 1.0:
			return minf(floorf(1.0 / ratio), 8.0)
		return 1.0 / ceilf(ratio)


	func _draw() -> void:
		if ids.is_empty():
			var f: Font = get_theme_default_font()
			draw_multiline_string(f, Vector2(12, 40), empty_text, HORIZONTAL_ALIGNMENT_CENTER, maxf(size.x - 24.0, 40.0), 13, -1, Style.DIM)
			return
		var scroller: ScrollContainer = get_parent() as ScrollContainer
		var top: float = float(scroller.scroll_vertical) if scroller != null else 0.0
		var bottom: float = top + (scroller.size.y if scroller != null else size.y)
		var font: Font = get_theme_default_font()
		for h: Dictionary in headers:
			var hy: float = h["y"]
			if hy + HEADER_H < top or hy > bottom:
				continue
			var arrow: Vector2 = Vector2(13, hy + 12)
			var tri: PackedVector2Array = PackedVector2Array([arrow + Vector2(-3, -4), arrow + Vector2(-3, 4), arrow + Vector2(3, 0)]) \
					if h["collapsed"] else PackedVector2Array([arrow + Vector2(-4, -3), arrow + Vector2(4, -3), arrow + Vector2(0, 3)])
			draw_colored_polygon(tri, Style.GOLD)
			draw_string(font, Vector2(24, hy + 18), String(h["text"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 32, 13, Style.GOLD)
			draw_line(Vector2(6, hy + HEADER_H - 3), Vector2(size.x - 6, hy + HEADER_H - 3), Style.BORDER, 1.0)
		for i: int in cards.size():
			var r: Rect2 = cards[i]
			if r.size == Vector2.ZERO:
				continue
			if r.end.y < top - 2.0:
				continue
			if r.position.y > bottom + 2.0:
				break
			_draw_card(i, r, font)


	func _draw_card(i: int, r: Rect2, font: Font) -> void:
		var id: String = ids[i]
		var e: Dictionary = Catalog.entry(id)
		var is_selected: bool = id == selected
		var in_set: bool = multi.has(id)
		var hovered: bool = i == hover
		var box: StyleBoxFlat = _sb_selected if is_selected else (_sb_set if in_set else (_sb_hover if hovered else _sb_normal))
		draw_style_box(box, r)
		var inner := Rect2(r.position + Vector2(3.0, 3.0), Vector2(r.size.x - 6.0, thumb))
		draw_rect(inner, Style.BACKDROP.darkened(0.2))
		draw_rect(Rect2(inner.position.x, inner.end.y - floorf(inner.size.y * 0.24), inner.size.x, floorf(inner.size.y * 0.24)),
				Style.BACKDROP.darkened(0.06))
		draw_rect(inner, Style.BACKDROP.lightened(0.08), false, 1.0)
		var sheet: Texture2D = sheet_texture(String(e["sheet"])) if e.has("sheet") else null
		if sheet != null:
			var region: Rect2 = e.get("region", Rect2())
			var frames: int = maxi(int(e.get("frames", 1)), 1)
			var frame: int = 0
			if hovered and frames > 1:
				frame = int(clock * minf(float(e.get("fps", 6.0)), 10.0)) % frames
			var src := Rect2(region.position + Vector2(region.size.x * frame, 0.0), region.size)
			var s: float = fit_scale(region.size, inner.size - Vector2(8, 8))
			var dest_size := Vector2(floorf(region.size.x * s), floorf(region.size.y * s))
			var pos: Vector2 = inner.position + Vector2(floorf((inner.size.x - dest_size.x) / 2.0), inner.size.y - dest_size.y - 4.0)
			draw_texture_rect_region(sheet, Rect2(pos, dest_size), src)
		var tl: TextLine = _label_for(id, r.size.x - 6.0, font)
		tl.draw(get_canvas_item(), Vector2(r.position.x + 3.0, r.position.y + thumb + 6.0), Style.TEXT if (is_selected or hovered) else Style.DIM)
		var fav: bool = favs.has(id)
		if fav or hovered or is_selected:
			draw_texture(_star_on if fav else _star_off, star_rect(r).position + Vector2(3, 3))
		if in_set and multi.size() > 1:
			var c: Vector2 = r.position + Vector2(12, 13)
			draw_circle(c, 9.0, Style.TEAL)
			draw_string(font, c + Vector2(-6, 5), str(multi.find(id) + 1), HORIZONTAL_ALIGNMENT_CENTER, 12, 12, Style.DARK)


	func _label_for(id: String, width: float, font: Font) -> TextLine:
		if _labels.has(id):
			return _labels[id]
		var tl := TextLine.new()
		tl.add_string(String(Catalog.entry(id).get("label", id)), font, 11)
		tl.width = width
		tl.alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_labels[id] = tl
		return tl


	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var i: int = index_at(event.position)
			if i != hover:
				hover = i
				set_process(hover >= 0 and int(Catalog.entry(ids[hover]).get("frames", 1)) > 1)
				queue_redraw()
				hover_changed.emit(ids[hover] if hover >= 0 else "")
		elif event is InputEventMouseButton:
			if event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
				if event.ctrl_pressed or event.meta_pressed:
					size_wheel.emit(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
					accept_event()
				return
			if not event.pressed:
				return
			var i: int = index_at(event.position)
			if i < 0:
				var h: int = header_at(event.position)
				if h >= 0 and event.button_index == MOUSE_BUTTON_LEFT:
					header_clicked.emit(String(headers[h]["group"]), event.ctrl_pressed or event.meta_pressed)
					accept_event()
				return
			if event.button_index == MOUSE_BUTTON_LEFT:
				if star_rect(cards[i]).has_point(event.position):
					favorite_clicked.emit(i)
				else:
					card_clicked.emit(i, event.ctrl_pressed or event.meta_pressed, event.shift_pressed)
				accept_event()
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				favorite_clicked.emit(i)
				accept_event()


	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
			hover = -1
			set_process(false)
			queue_redraw()
			hover_changed.emit("")


	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()


	func _get_tooltip(at_position: Vector2) -> String:
		var i: int = index_at(at_position)
		if i < 0:
			return ""
		var id: String = ids[i]
		var e: Dictionary = Catalog.entry(id)
		var region: Rect2 = e.get("region", Rect2())
		return "%s\n%s  -  %s\n%d x %d px%s\nClick: pick   Ctrl/Shift-click: brush set   Right-click: favorite" % [
				String(e.get("label", id)), id, String(e.get("group", "")), int(region.size.x), int(region.size.y),
				"" if int(e.get("frames", 1)) <= 1 else "  -  %d frames" % int(e.get("frames", 1))]


# --------------------------------------------------------------- the preview

## The big animated view of the current pick, with its foot marked.
class _Preview extends Control:
	const Style := preload("res://scripts/tools/map_maker/widget_style.gd")
	var entry: Dictionary = {}
	var clock: float = 0.0
	var _sheet: Texture2D


	func _init() -> void:
		custom_minimum_size = Vector2(150, 150)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_process(false)


	func show_entry(e: Dictionary) -> void:
		entry = e
		clock = 0.0
		_sheet = load(String(e["sheet"])) as Texture2D if e.has("sheet") and ResourceLoader.exists(String(e["sheet"])) else null
		set_process(int(e.get("frames", 1)) > 1)
		queue_redraw()


	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()


	func _draw() -> void:
		draw_style_box(Style.box(Style.DARK, 6, Style.BORDER, 1, 0), Rect2(Vector2.ZERO, size))
		var inner := Rect2(Vector2(4, 4), size - Vector2(8, 8))
		draw_rect(inner, Style.BACKDROP.darkened(0.2))
		draw_rect(Rect2(inner.position.x, inner.end.y - floorf(inner.size.y * 0.24), inner.size.x, floorf(inner.size.y * 0.24)),
				Style.BACKDROP.darkened(0.06))
		if entry.is_empty() or not entry.has("sheet"):
			draw_string(get_theme_default_font(), Vector2(0, size.y / 2.0), "Pick a sprite", HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Style.DIM)
			return
		var sheet: Texture2D = _sheet
		if sheet == null:
			return
		var region: Rect2 = entry.get("region", Rect2())
		var frames: int = maxi(int(entry.get("frames", 1)), 1)
		var frame: int = int(clock * minf(float(entry.get("fps", 6.0)), 12.0)) % frames if frames > 1 else 0
		var src := Rect2(region.position + Vector2(region.size.x * frame, 0.0), region.size)
		var ratio: float = maxf(region.size.x / (inner.size.x - 8.0), region.size.y / (inner.size.y - 8.0))
		var s: float = clampf(floorf(1.0 / ratio) if ratio <= 1.0 else 1.0 / ceilf(ratio), 0.125, 10.0)
		var dest_size := Vector2(floorf(region.size.x * s), floorf(region.size.y * s))
		var pos: Vector2 = (inner.position + (inner.size - dest_size) / 2.0).floor()
		draw_texture_rect_region(sheet, Rect2(pos, dest_size), src)
		# the foot: where the object's position sits
		var pivot: Vector2 = entry.get("pivot", Vector2(region.size.x / 2.0, region.size.y))
		var foot: Vector2 = pos + (pivot * s).floor()
		var mark := Color(1.0, 0.35, 0.4, 0.9)
		draw_line(foot + Vector2(-4, 0), foot + Vector2(5, 0), mark, 1.0)
		draw_line(foot + Vector2(0, -4), foot + Vector2(0, 5), mark, 1.0)


# ------------------------------------------------------------------- set-up

func _init() -> void:
	add_theme_constant_override("separation", 5)
	custom_minimum_size = Vector2(250, 360)
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	_load_prefs()
	_build_ui()
	_loading = false
	_slider.set_value_no_signal(thumb_size)
	_size_label.text = "%d px" % thumb_size
	_grid.thumb = thumb_size
	_set_view_buttons()
	refresh()


func _build_ui() -> void:
	_search = LineEdit.new()
	_search.name = "Search"
	_search.placeholder_text = "Search sprites: name, group, tag"
	_search.clear_button_enabled = true
	Style.style_input(_search)
	_search.text_changed.connect(func(_t: String) -> void: refresh())
	_search.text_submitted.connect(_on_search_submitted)
	_search.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			_search.text = ""
			_search.release_focus()
			refresh()
			_search.accept_event())
	add_child(_search)

	var views := HBoxContainer.new()
	views.add_theme_constant_override("separation", 4)
	add_child(views)
	var group := ButtonGroup.new()
	for v: Array in [["all", "All"], ["fav", "Favorites"], ["recent", "Recent"]]:
		var b := Button.new()
		b.name = "View_" + String(v[0])
		b.text = String(v[1])
		b.toggle_mode = true
		b.button_group = group
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = {"all": "Every sprite, grouped", "fav": "Sprites you starred",
				"recent": "The last %d sprites you placed" % RECENT_MAX}[String(v[0])]
		Style.style_button(b, 6, 3)
		b.pressed.connect(set_view.bind(String(v[0])))
		views.add_child(b)
		_view_buttons[String(v[0])] = b
	(_view_buttons["fav"] as Button).icon = Style.star_icon(true, 12)

	var groups := HBoxContainer.new()
	groups.add_theme_constant_override("separation", 3)
	add_child(groups)
	_group_prev = _step_button("<", "Previous group")
	_group_prev.pressed.connect(_step_group.bind(-1))
	groups.add_child(_group_prev)
	_group_menu = OptionButton.new()
	_group_menu.name = "Groups"
	_group_menu.focus_mode = Control.FOCUS_NONE
	_group_menu.clip_text = true
	_group_menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Style.style_button(_group_menu, 8, 3)
	_group_menu.item_selected.connect(func(i: int) -> void:
		set_group("" if i <= 0 else _group_list[i - 1]))
	groups.add_child(_group_menu)
	_group_next = _step_button(">", "Next group")
	_group_next.pressed.connect(_step_group.bind(1))
	groups.add_child(_group_next)
	_count = Style.label("", 12, Style.DIM)
	_count.custom_minimum_size.x = 46
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	groups.add_child(_count)

	var sizes := HBoxContainer.new()
	sizes.add_theme_constant_override("separation", 6)
	add_child(sizes)
	sizes.add_child(Style.label("Size", 12, Style.DIM))
	_slider = HSlider.new()
	_slider.name = "SizeSlider"
	_slider.min_value = MIN_THUMB
	_slider.max_value = MAX_THUMB
	_slider.step = THUMB_STEP
	_slider.focus_mode = Control.FOCUS_NONE
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_slider.tooltip_text = "Thumbnail size (Ctrl + mouse wheel over the grid does the same)"
	_slider.value_changed.connect(func(v: float) -> void: set_thumb_size(int(v)))
	sizes.add_child(_slider)
	_size_label = Style.label("", 12, Style.TEXT)
	_size_label.custom_minimum_size.x = 40
	sizes.add_child(_size_label)

	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.add_theme_stylebox_override("panel", Style.box(Style.DARK, 6, Style.BORDER, 1, 2))
	add_child(_scroll)
	_grid = _Grid.new()
	_grid.name = "Grid"
	_grid.card_clicked.connect(_on_card_clicked)
	_grid.favorite_clicked.connect(func(i: int) -> void: toggle_favorite(_grid.ids[i]))
	_grid.size_wheel.connect(func(d: int) -> void: set_thumb_size(thumb_size + d * THUMB_STEP))
	_grid.hover_changed.connect(func(id: String) -> void:
		_hover_id = id
		_update_preview())
	_grid.header_clicked.connect(_on_header_clicked)
	_scroll.add_child(_grid)
	_scroll.get_v_scroll_bar().value_changed.connect(func(_v: float) -> void: _grid.queue_redraw())

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Style.box(Style.PANEL, 8, Style.BORDER, 1, 8))
	add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	_preview = _Preview.new()
	_preview.name = "Preview"
	row.add_child(_preview)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	_name = Style.label("", 15, Style.GOLD)
	_name.clip_text = true
	info.add_child(_name)
	_id_label = Style.label("", 11, Style.DIM)
	_id_label.clip_text = true
	info.add_child(_id_label)
	_meta = Style.label("", 12, Style.TEXT)
	_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_meta)
	_dims = Style.label("", 12, Style.TEXT)
	_dims.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_dims)
	_solid = Style.label("", 12, Style.TEAL)
	_solid.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_solid)
	_tags = Style.label("", 11, Style.DIM)
	_tags.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_tags)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 4)
	info.add_child(buttons)
	_fav_button = Button.new()
	_fav_button.name = "FavoriteButton"
	_fav_button.text = "Favorite"
	Style.style_button(_fav_button, 6, 3)
	_fav_button.pressed.connect(func() -> void:
		if _preview_id != "":
			toggle_favorite(_preview_id))
	buttons.add_child(_fav_button)
	_set_label = Style.label("", 12, Style.TEAL)
	buttons.add_child(_set_label)
	_clear_set = Button.new()
	_clear_set.name = "ClearSet"
	_clear_set.text = "Clear set"
	Style.style_button(_clear_set, 6, 3)
	_clear_set.tooltip_text = "Forget the brush set of several sprites"
	_clear_set.pressed.connect(clear_multi)
	buttons.add_child(_clear_set)
	_update_preview()


func _step_button(text: String, tip: String) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(28, 0)
	Style.style_button(b, 4, 3)
	return b


# --------------------------------------------------------------------- state

func set_thumb_size(value: int) -> void:
	thumb_size = value


func _apply_thumb() -> void:
	if _grid == null or _grid.thumb == thumb_size:
		return
	_grid.thumb = thumb_size
	_slider.set_value_no_signal(thumb_size)
	_size_label.text = "%d px" % thumb_size
	_grid.relayout()
	_scroll_to_selected()
	if not _loading:
		_save_prefs()


## Puts the keyboard in the search box (the editor binds this to Ctrl+F).
func focus_search() -> void:
	if _search != null:
		_search.grab_focus()
		_search.select_all()


func set_view(view: String) -> void:
	if not ["all", "fav", "recent"].has(view):
		return
	_view = view
	_set_view_buttons()
	refresh()
	if not _loading:
		_save_prefs()


func set_group(group_name: String) -> void:
	_group_name = group_name
	refresh()


func set_search(text: String) -> void:
	if _search != null:
		_search.text = text
	refresh()


func get_view() -> String:
	return _view


func get_group() -> String:
	return _group_name


func is_favorite(id: String) -> bool:
	return favorites.has(id)


func toggle_favorite(id: String) -> void:
	var i: int = favorites.find(id)
	if i >= 0:
		favorites.remove_at(i)
	else:
		favorites.append(id)
	_save_prefs()
	if _view == "fav":
		refresh()
	else:
		_sync_grid()
		_update_preview()
		_update_view_labels()


## The editor calls this whenever the user places a sprite (feeds the Recent view).
func add_recent(id: String) -> void:
	if id == "" or not Catalog.entries().has(id):
		return
	var i: int = recent.find(id)
	if i >= 0:
		recent.remove_at(i)
	recent.insert(0, id)
	while recent.size() > RECENT_MAX:
		recent.remove_at(recent.size() - 1)
	_save_prefs()
	if _view == "recent" and _grid != null:
		refresh()


## Ids the grid shows right now, in order (sprites inside a collapsed group are not shown).
func visible_ids() -> Array[String]:
	var out: Array[String] = []
	if _grid == null:
		return out
	for i: int in _grid.ids.size():
		if i >= _grid.cards.size() or _grid.cards[i].size != Vector2.ZERO:
			out.append(_grid.ids[i])
	return out


## Groups collapsed in the All view (a header click folds or unfolds one).
func collapsed_groups() -> PackedStringArray:
	return PackedStringArray(_collapsed.keys())


func multi_ids() -> PackedStringArray:
	return _multi


func is_in_set(id: String) -> bool:
	return _multi.has(id)


## Highlights several sprites (a brush set) without emitting.
func set_multi(ids: PackedStringArray) -> void:
	_multi = ids.duplicate()
	if ids.size() > 0:
		selected_id = ids[0]
	_sync_grid()
	_update_preview()


func clear_multi() -> void:
	if _multi.is_empty():
		return
	_multi = PackedStringArray()
	_sync_grid()
	_update_preview()
	multi_picked.emit(_multi)


## Highlights `id` without emitting `picked`. A sprite hidden by the current filters brings
## the whole list back first, so the pick is always visible.
func select(id: String) -> void:
	selected_id = id
	if _grid == null:
		return
	if id != "" and not _grid.ids.has(id) and Catalog.entries().has(id):
		_search.text = ""
		_group_name = ""
		_view = "all"
		_set_view_buttons()
		refresh()
	var group: String = String(Catalog.entry(id).get("group", ""))
	if _collapsed.has(group):
		_collapsed.erase(group)
		refresh()
	_sync_grid()
	_update_preview()
	_scroll_to_selected()


## Where a card is on screen (global coordinates), for tests and tutorials.
func card_center(id: String) -> Vector2:
	var r: Rect2 = _grid.rect_of(id)
	return _grid.get_global_transform() * r.get_center() if r.size != Vector2.ZERO else Vector2(-1, -1)


func scroll_to(id: String) -> void:
	var r: Rect2 = _grid.rect_of(id)
	if r.size == Vector2.ZERO:
		return
	_scroll.scroll_vertical = int(clampf(r.position.y - 6.0, 0.0, maxf(0.0, _grid.custom_minimum_size.y - _scroll.size.y)))


# ------------------------------------------------------------------ filtering

## Rebuilds the thumbnails from the catalog, the search text, the view and the group.
func refresh() -> void:
	if _grid == null:
		return
	var t0: int = Time.get_ticks_usec()
	_rebuild_groups()
	var ids: Array[String] = _compute_ids()
	_grid.ids = ids
	_grid.group_headers = _view == "all" and _group_name == "" and _search.text.strip_edges() == "" \
			and _group_list.size() > 1
	_grid.collapsed = _collapsed if _grid.group_headers else {}
	_grid.empty_text = _empty_message()
	_grid.thumb = thumb_size
	_sync_grid()
	_grid.relayout()
	_count.text = str(ids.size())
	_update_view_labels()
	_update_preview()
	rebuild_ms = (Time.get_ticks_usec() - t0) / 1000.0


func _empty_message() -> String:
	var q: String = _search.text.strip_edges()
	if q != "":
		return "Nothing matches \"%s\".\nTry another word, or press Esc to clear the search." % q
	if _view == "fav":
		return "No favorites yet.\nClick the star on a sprite (or right-click it) to keep it here."
	if _view == "recent":
		return "Nothing placed yet.\nSprites you place on the map show up here."
	return "No sprites here."


## Folds or unfolds a group in the All view; Ctrl-click folds every group, or unfolds them all
## when everything is already folded.
func _on_header_clicked(group: String, ctrl: bool) -> void:
	if ctrl:
		var every_group: Array[String] = []
		for g: String in _group_list:
			every_group.append(g)
		var all_folded: bool = true
		for g: String in every_group:
			all_folded = all_folded and _collapsed.has(g)
		_collapsed.clear()
		if not all_folded:
			for g: String in every_group:
				_collapsed[g] = true
	elif _collapsed.has(group):
		_collapsed.erase(group)
	else:
		_collapsed[group] = true
	_save_prefs()
	refresh()


## Enter in the search box picks the first sprite that matches.
func _on_search_submitted(_text: String) -> void:
	var ids: Array[String] = visible_ids()
	if ids.is_empty():
		return
	_multi = PackedStringArray()
	selected_id = ids[0]
	_anchor = _grid.ids.find(ids[0])
	picked.emit(selected_id)
	_search.release_focus()
	_sync_grid()
	_update_preview()


func _compute_ids() -> Array[String]:
	var entries: Dictionary = Catalog.entries()
	var q: String = _search.text.strip_edges()
	var matches: Dictionary = {}
	if q != "":
		for id: String in Catalog.search(q):
			matches[id] = true
	var out: Array[String] = []
	if _view == "fav" or _view == "recent":
		for id: String in (favorites if _view == "fav" else recent):
			if entries.has(id) and (q == "" or matches.has(id)):
				out.append(id)
		return out
	var buckets: Dictionary = {}
	for id: String in entries:
		var g: String = String((entries[id] as Dictionary).get("group", ""))
		if _group_name != "" and g != _group_name:
			continue
		if q != "" and not matches.has(id):
			continue
		if not buckets.has(g):
			buckets[g] = []
		(buckets[g] as Array).append(id)
	for g: String in _group_list:
		if buckets.has(g):
			out.append_array(buckets[g])
			buckets.erase(g)
	for g: String in buckets:
		out.append_array(buckets[g])
	if q != "":
		var first: String = q.to_lower().split(" ", false)[0]
		var front: Array[String] = []
		var back: Array[String] = []
		for id: String in out:
			var e: Dictionary = entries[id]
			if id.to_lower().begins_with(first) or String(e.get("label", "")).to_lower().begins_with(first):
				front.append(id)
			else:
				back.append(id)
		out.clear()
		out.append_array(front)
		out.append_array(back)
	return out


func _rebuild_groups() -> void:
	var counts: Dictionary = {}
	for e: Dictionary in Catalog.entries().values():
		var g: String = String(e.get("group", ""))
		counts[g] = int(counts.get(g, 0)) + 1
	var order: Array[String] = []
	for g: String in Catalog.groups():
		if counts.has(g):
			order.append(g)
	for g: String in counts:
		if not order.has(g):
			order.append(g)
	var parts := PackedStringArray()
	for g: String in order:
		parts.append("%s:%d" % [g, counts[g]])
	var sig: String = "|".join(parts)
	if sig == _group_sig and _group_menu.item_count > 0:
		_select_group_item()
		return
	_group_sig = sig
	_group_list = order
	_group_menu.clear()
	_group_menu.add_item("All groups (%d)" % Catalog.entries().size())
	for g: String in order:
		_group_menu.add_item("%s (%d)" % [g, counts[g]])
	_select_group_item()


func _select_group_item() -> void:
	var i: int = _group_list.find(_group_name)
	_group_menu.select(0 if _group_name == "" or i < 0 else i + 1)
	var all_view: bool = _view == "all"
	_group_menu.disabled = not all_view
	_group_prev.disabled = not all_view
	_group_next.disabled = not all_view


func _step_group(direction: int) -> void:
	var count: int = _group_list.size() + 1
	var i: int = _group_list.find(_group_name) + 1
	i = posmod(i + direction, count)
	set_group("" if i == 0 else _group_list[i - 1])


func _set_view_buttons() -> void:
	for v: String in _view_buttons:
		(_view_buttons[v] as Button).set_pressed_no_signal(v == _view)


func _update_view_labels() -> void:
	(_view_buttons["fav"] as Button).text = "Favorites" if favorites.is_empty() else "Favorites (%d)" % favorites.size()
	(_view_buttons["recent"] as Button).text = "Recent"


func _sync_grid() -> void:
	if _grid == null:
		return
	_grid.selected = selected_id
	_grid.multi = _multi
	_grid.favs = favorites
	_grid.queue_redraw()


func _scroll_to_selected() -> void:
	if _grid == null or selected_id == "":
		return
	var r: Rect2 = _grid.rect_of(selected_id)
	if r.size == Vector2.ZERO:
		return
	var top: float = float(_scroll.scroll_vertical)
	if r.position.y < top or r.end.y > top + _scroll.size.y:
		scroll_to(selected_id)


# --------------------------------------------------------------------- clicks

func _on_card_clicked(index: int, ctrl: bool, shift: bool) -> void:
	var id: String = _grid.ids[index]
	if shift and _anchor >= 0 and _anchor < _grid.ids.size():
		var lo: int = mini(_anchor, index)
		var hi: int = maxi(_anchor, index)
		_multi = PackedStringArray()
		for i: int in range(lo, hi + 1):
			if _grid.cards[i].size != Vector2.ZERO:
				_multi.append(_grid.ids[i])
		selected_id = id
		multi_picked.emit(_multi)
	elif ctrl or shift:
		if _multi.is_empty() and selected_id != "" and selected_id != id:
			_multi.append(selected_id)
		var at: int = _multi.find(id)
		if at >= 0:
			_multi.remove_at(at)
			selected_id = _multi[_multi.size() - 1] if not _multi.is_empty() else id
		else:
			_multi.append(id)
			selected_id = id
		_anchor = index
		multi_picked.emit(_multi)
	else:
		_multi = PackedStringArray()
		selected_id = id
		_anchor = index
		picked.emit(id)
	_sync_grid()
	_update_preview()


# ------------------------------------------------------------------- preview

func _update_preview() -> void:
	if _preview == null:
		return
	# The sprite under the mouse is shown big; with the mouse away, the picked one.
	_preview_id = _hover_id if _hover_id != "" else selected_id
	var e: Dictionary = Catalog.entry(_preview_id) if _preview_id != "" else {}
	if _preview.entry != e:
		_preview.show_entry(e)
	_name.add_theme_color_override("font_color", Style.GOLD if _hover_id == "" or _hover_id == selected_id else Style.TEXT)
	if e.is_empty():
		_name.text = "Nothing picked"
		_id_label.text = "Click a sprite to pick it"
		_meta.text = ""
		_dims.text = ""
		_solid.text = ""
		_tags.text = ""
		_fav_button.disabled = true
		_fav_button.icon = Style.star_icon(false, 12)
	else:
		var region: Rect2 = e.get("region", Rect2())
		var frames: int = maxi(int(e.get("frames", 1)), 1)
		var base: Vector2 = e.get("base", Vector2.ZERO)
		var kind: String = String(e.get("kind", ""))
		var solid: bool = bool(e.get("solid", false)) or base.length() > 0.0 \
				or ["building", "fence", "garden_gate", "woods_gate"].has(kind)
		_name.text = String(e.get("label", _preview_id))
		_id_label.text = _preview_id
		_meta.text = "%s  -  %s" % [String(e.get("group", "")), kind]
		_dims.text = "%d x %d px  -  %s" % [int(region.size.x), int(region.size.y),
				"still" if frames <= 1 else "%d frames @ %d fps" % [frames, roundi(float(e.get("fps", 6.0)))]]
		_solid.text = "Solid: blocks Neo" if solid else "Walk-through"
		_tags.text = ", ".join(e.get("tags", PackedStringArray()))
		_tags.visible = _tags.text != ""
		_fav_button.disabled = false
		_fav_button.icon = Style.star_icon(favorites.has(_preview_id), 12)
		_fav_button.text = "Favorited" if favorites.has(_preview_id) else "Favorite"
	_set_label.text = "Brush set: %d" % _multi.size() if _multi.size() > 1 else ""
	_clear_set.visible = _multi.size() > 1


# ---------------------------------------------------------------- preferences

func _prefs_path() -> String:
	return Session.store_dir + PREFS_FILE


func _load_prefs() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(_prefs_path()) != OK:
		return
	thumb_size = int(cfg.get_value("browser", "thumb", thumb_size))
	favorites = PackedStringArray(cfg.get_value("browser", "favorites", PackedStringArray()))
	recent = PackedStringArray(cfg.get_value("browser", "recent", PackedStringArray()))
	var view: String = String(cfg.get_value("browser", "view", "all"))
	_view = view if ["all", "fav", "recent"].has(view) else "all"
	for g: String in PackedStringArray(cfg.get_value("browser", "collapsed", PackedStringArray())):
		_collapsed[g] = true


func _save_prefs() -> void:
	if _loading:
		return
	var cfg := ConfigFile.new()
	cfg.load(_prefs_path())
	cfg.set_value("browser", "thumb", thumb_size)
	cfg.set_value("browser", "favorites", favorites)
	cfg.set_value("browser", "recent", recent)
	cfg.set_value("browser", "view", _view)
	cfg.set_value("browser", "collapsed", PackedStringArray(_collapsed.keys()))
	DirAccess.make_dir_recursive_absolute(_prefs_path().get_base_dir())
	cfg.save(_prefs_path())
