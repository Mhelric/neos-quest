extends Control
## A full-screen cheat sheet of every shortcut (docs/map_maker_v2_contract.md), toggled with F1.
## Sections sit in columns that follow the window width; each key combination is drawn as key
## caps ("Ctrl + Z" becomes two caps; " / " separates alternatives). It closes on F1, Esc or a click.

const Style := preload("res://scripts/tools/map_maker/widget_style.gd")

signal closed()

## [[title, [[keys, what], ...]], ...]
var rows: Array = []

var _panel: PanelContainer
var _holder: VBoxContainer
var _built: bool = false


func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 200
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(func() -> void:
		if _built and visible:
			_rebuild())
	visibility_changed.connect(func() -> void:
		if visible:
			_rebuild()
		else:
			closed.emit())


## `sections` = [[title, [[keys, what], ...]], ...]
func set_rows(sections: Array) -> void:
	rows = sections
	if visible:
		_rebuild()


func toggle() -> void:
	visible = not visible


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.035, 0.06, 0.84))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide()
		accept_event()


func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo \
			and (event.keycode == KEY_ESCAPE or event.keycode == KEY_F1):
		hide()
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ building

func _columns() -> int:
	var w: float = size.x if size.x > 0.0 else 1280.0
	return 3 if w >= 1150.0 else (2 if w >= 760.0 else 1)


func _rebuild() -> void:
	_built = true
	if _panel != null:
		_panel.queue_free()
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	_panel = PanelContainer.new()
	_panel.name = "Sheet"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override("panel", Style.box(Style.PANEL, 12, Style.BORDER, 2, 22))
	centre.add_child(_panel)
	_holder = VBoxContainer.new()
	_holder.add_theme_constant_override("separation", 12)
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_holder)

	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holder.add_child(head)
	var title: Label = Style.label("Map maker shortcuts", 24, Style.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(Style.label("F1, Esc or a click closes this", 13, Style.DIM))
	_holder.add_child(HSeparator.new())

	var grid := GridContainer.new()
	grid.name = "Sections"
	grid.columns = _columns()
	grid.add_theme_constant_override("h_separation", 36)
	grid.add_theme_constant_override("v_separation", 16)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holder.add_child(grid)
	for section: Variant in (rows if not rows.is_empty() else default_rows()):
		grid.add_child(_make_section(String(section[0]), section[1]))


func _make_section(title: String, items: Array) -> Control:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 5)
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	box.add_child(Style.label(title, 15, Style.TEAL))
	for item: Variant in items:
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 10)
		var caps := HBoxContainer.new()
		caps.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caps.custom_minimum_size.x = 168
		caps.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		caps.add_theme_constant_override("separation", 3)
		_add_caps(caps, String(item[0]))
		row.add_child(caps)
		var what: Label = Style.label(String(item[1]), 13, Style.TEXT)
		what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		what.custom_minimum_size.x = 150
		row.add_child(what)
		box.add_child(row)
	return box


func _add_caps(parent: Control, keys: String) -> void:
	var alternatives: PackedStringArray = keys.split(" / ")
	for a: int in alternatives.size():
		if a > 0:
			parent.add_child(Style.label("or", 11, Style.DIM))
		var tokens: PackedStringArray = alternatives[a].split("+")
		for t: int in tokens.size():
			if t > 0:
				parent.add_child(Style.label("+", 11, Style.DIM))
			parent.add_child(_cap(tokens[t].strip_edges()))


func _cap(text: String) -> Control:
	var cap := PanelContainer.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb: StyleBoxFlat = Style.box(Style.HOVER, 4, Style.BORDER, 1, 3)
	sb.border_width_bottom = 3
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 1
	sb.content_margin_bottom = 2
	cap.add_theme_stylebox_override("panel", sb)
	cap.add_child(Style.label(text, 12, Style.TEXT))
	return cap


## What the sheet shows until the editor passes its own list with set_rows().
static func default_rows() -> Array:
	return [
		["Modes", [["1 - 7", "Land, Ground, Features, Decals, Objects, Tiles, Prefabs"],
				["Space + drag / Middle drag", "Pan the view"], ["W A S D / Arrows", "Pan with the keyboard"],
				["Mouse wheel", "Zoom"], ["Home", "Fit the whole map"]]],
		["Painting", [["Left click", "Paint or place"], ["Right click", "Erase or remove"],
				["Alt + Left click", "Pick up what is under the mouse"], ["B / R / F", "Pencil, rectangle, fill"],
				["[ / ]", "Smaller or bigger brush"], ["Shift", "Fine placement, 1 px steps"]]],
		["Objects", [["Ctrl + Click", "Add to the brush set"], ["Shift + Click", "Select a range of sprites"],
				["Ctrl + Wheel", "Bigger or smaller thumbnails"], ["Delete", "Remove the selection"],
				["Ctrl + D", "Duplicate the selection"]]],
		["Edit", [["Ctrl + Z", "Undo"], ["Ctrl + Y / Ctrl + Shift + Z", "Redo"], ["Ctrl + C", "Copy"],
				["Ctrl + X", "Cut"], ["Ctrl + V", "Paste, then click to place"], ["Esc", "Cancel"]]],
		["View", [["G", "Grid"], ["K", "Screen guides"], ["H", "Height tints"]]],
		["File", [["Ctrl + S", "Save"], ["F5", "Walk the map"], ["F1", "This sheet"]]],
	]
