extends RefCounted
## The map maker's interface: menu bar, tool bar, the resizable side bar with big picture
## buttons and the sprite browser, the right-hand column (minimap, inspector, layers) and the
## status bar. It only builds widgets and forwards clicks to the controller (map_maker.gd).

const Consts := preload("res://scripts/tools/map_maker/maker_consts.gd")
const Icons := preload("res://scripts/tools/map_maker/maker_icons.gd")
const Style := preload("res://scripts/tools/map_maker/widget_style.gd")
const SpriteBrowser := preload("res://scripts/tools/map_maker/sprite_browser.gd")
const Minimap := preload("res://scripts/tools/map_maker/minimap.gd")
const Inspector := preload("res://scripts/tools/map_maker/inspector.gd")
const HelpOverlay := preload("res://scripts/tools/map_maker/help_overlay.gd")
const TilePicker := preload("res://scripts/tools/map_maker/tile_picker.gd")
const SIDE_MIN: float = 300.0
const SIDE_MAX: float = 680.0
const RIGHT_W: float = 250.0

var m                                      # the controller
var root: Control
var top: PanelContainer
var side: PanelContainer
var status_panel: PanelContainer
var right_col: VBoxContainer
var menubar: MenuBar
var title_label: Label
var tool_buttons: Dictionary = {}
var opt_brush: Control
var opt_shape: Control
var opt_paint: Control
var opt_tiles: Control
var opt_paste: Control
var mode_buttons: Array[Button] = []
var mode_panels: Array[Control] = []
var pick_buttons: Dictionary = {}
var hint_label: Label
var browser: VBoxContainer
var brush_set_row: Control
var brush_set_label: Label
var sheet_menu: OptionButton
var picker: Control
var prefab_box: VBoxContainer
var prefab_buttons: Dictionary = {}
var minimap: Control
var inspector: PanelContainer
var layers_body: Control
var status_line: Label
var status_hint: Label
var help: Control
var side_width: float = 390.0
var _checks: Dictionary = {}               # action -> [PopupMenu, item index]
var _recent_menu: PopupMenu
var _handle: Control
var _spins: Dictionary = {}                # name -> SpinBox
var _boxes: Dictionary = {}                # name -> CheckBox
var _layer_boxes: Dictionary = {}          # "vis:terrain" / "lock:terrain" -> CheckBox
var _layer_menu: OptionButton
var _prefab_selected: String = ""


# ------------------------------------------------------------------ helpers

func _button(parent: Node, text: String, action: Callable, tip: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	Style.style_button(b, 9, 4)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _check(parent: Node, text: String, on: bool, action: Callable, box_name: String = "") -> CheckBox:
	var c := CheckBox.new()
	c.text = text
	c.button_pressed = on
	c.focus_mode = Control.FOCUS_NONE
	c.add_theme_color_override("font_color", Style.TEXT)
	c.toggled.connect(action)
	if box_name != "":
		c.name = box_name
		_boxes[box_name] = c
	parent.add_child(c)
	return c


func _spin(parent: Node, label: String, low: float, high: float, value: float, action: Callable,
		spin_name: String, tip: String = "") -> SpinBox:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.add_child(Style.label(label, 12, Style.DIM))
	var s := SpinBox.new()
	s.name = spin_name
	s.min_value = low
	s.max_value = high
	s.value = value
	s.tooltip_text = tip
	s.custom_minimum_size.x = 64
	Style.style_input(s.get_line_edit())
	s.value_changed.connect(func(v: float) -> void:
		action.call(v)
		s.get_line_edit().release_focus())
	row.add_child(s)
	parent.add_child(row)
	_spins[spin_name] = s
	return s


func _vsep(parent: Node) -> void:
	var sep := VSeparator.new()
	sep.custom_minimum_size.x = 10
	parent.add_child(sep)


func _panel(style_margin: int = 6) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Style.box(Style.PANEL, 6, Style.BORDER, 1, style_margin))
	return p


func _atlas(path: String, region: Rect2) -> Texture2D:
	var at := AtlasTexture.new()
	at.atlas = load(path) as Texture2D
	at.region = region
	return at


## A big square toggle button: a picture over a name. Used for every non-sprite palette.
func _tile_button(tex: Texture2D, text: String, tip: String, edge: float = 88.0) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.custom_minimum_size = Vector2(edge, edge + 20.0)
	b.tooltip_text = tip
	Style.style_button(b, 3, 3)
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 2)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	col.add_child(tr)
	var l: Label = Style.label(text, 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	col.add_child(l)
	b.add_child(col)
	return b


# --------------------------------------------------------------------- build

func build(layer: CanvasLayer) -> void:
	root = Control.new()
	root.name = "Ui"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	_build_top()
	_build_side()
	_build_right()
	_build_status()
	help = HelpOverlay.new()
	help.set_rows(help_sections())
	root.add_child(help)
	top.resized.connect(layout)
	layout.call_deferred()


## Positions the panels that depend on each other's size.
func layout() -> void:
	if top == null:
		return
	side.offset_top = top.size.y
	side.offset_right = side_width
	status_panel.offset_left = side_width
	right_col.offset_top = top.size.y + 6.0
	_handle.position = Vector2(side_width - 3.0, top.size.y)
	_handle.size = Vector2(7.0, maxf(0.0, root.size.y - top.size.y))


## The part of the window where the map can be seen (virtual px).
func canvas_rect() -> Rect2:
	var view: Vector2 = root.get_viewport().get_visible_rect().size
	var left: float = side.size.x if side.visible else 0.0
	var right: float = (RIGHT_W + 14.0) if right_col.visible else 0.0
	var upper: float = top.size.y
	var lower: float = status_panel.size.y
	return Rect2(left, upper, maxf(view.x - left - right, 100.0), maxf(view.y - upper - lower, 100.0))


# ---------------------------------------------------------------- top bar

func _build_top() -> void:
	top = _panel(4)
	top.name = "TopBar"
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	root.add_child(top)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 3)
	top.add_child(rows)

	var line1 := HBoxContainer.new()
	rows.add_child(line1)
	menubar = MenuBar.new()
	menubar.name = "Menus"
	line1.add_child(menubar)
	for menu: Array in _menus():
		var pm := PopupMenu.new()
		pm.name = String(menu[0])
		menubar.add_child(pm)
		_fill_menu(pm, menu[1])
	title_label = Style.label("", 13, Style.DIM)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line1.add_child(title_label)
	var play: Button = _button(line1, "  Play  F5", func() -> void: m.run_action("play"), "Walk the map. Esc comes back.")
	play.icon = Icons.icon("play", Color("#6ee07a"))
	_button(line1, "Play here  F6", func() -> void: m.run_action("play_here"), "Start Neo where the mouse is")

	var line2 := HFlowContainer.new()
	line2.add_theme_constant_override("h_separation", 5)
	line2.add_theme_constant_override("v_separation", 3)
	rows.add_child(line2)
	_button(line2, "New", func() -> void: m.run_action("new"), "New map (Ctrl+N)")
	_button(line2, "Open", func() -> void: m.run_action("open"), "Open a map (Ctrl+O)")
	_button(line2, "Save", func() -> void: m.run_action("save"), "Save (Ctrl+S)")
	_vsep(line2)
	_button(line2, "Undo", func() -> void: m.run_action("undo"), "Undo (Ctrl+Z)")
	_button(line2, "Redo", func() -> void: m.run_action("redo"), "Redo (Ctrl+Y)")
	_vsep(line2)
	var tools := HBoxContainer.new()
	tools.name = "ToolButtons"
	tools.add_theme_constant_override("separation", 3)
	line2.add_child(tools)
	for tool_id: int in Consts.TOOL_NAMES:
		var b := Button.new()
		b.toggle_mode = true
		b.text = " " + String(Consts.TOOL_NAMES[tool_id])
		b.name = "Tool_" + String(Consts.TOOL_NAMES[tool_id])
		b.icon = Icons.icon(Icons.for_tool(tool_id))
		b.tooltip_text = "%s (%s)\n%s" % [Consts.TOOL_NAMES[tool_id], OS.get_keycode_string(Consts.TOOL_KEYS[tool_id]),
				Consts.TOOL_TIPS[tool_id]]
		Style.style_button(b, 8, 4)
		b.pressed.connect(func() -> void: m.select_tool(tool_id))
		tools.add_child(b)
		tool_buttons[tool_id] = b
	_vsep(line2)
	opt_brush = _options_row(line2, "OptBrush")
	_spin(opt_brush, "Brush", 1, 9, 1, func(v: float) -> void: m.brush = int(v), "BrushSize",
			"Brush size in tiles ([ and ] change it)")
	_check(opt_brush, "Round", false, func(on: bool) -> void: m.brush_round = on, "BrushRound")
	opt_shape = _options_row(line2, "OptShape")
	_check(opt_shape, "Filled", true, func(on: bool) -> void: m.shape_filled = on, "ShapeFilled")
	opt_paint = _options_row(line2, "OptPaint")
	_spin(opt_paint, "Radius", 6, 120, 28, func(v: float) -> void: m.paint_radius = v, "PaintRadius", "Brush radius in px")
	_spin(opt_paint, "Spacing", 2, 64, 14, func(v: float) -> void: m.paint_spacing = v, "PaintSpacing",
			"Closest two sprites may get, in px")
	_spin(opt_paint, "Density", 1, 16, 3, func(v: float) -> void: m.paint_density = int(v), "PaintDensity",
			"Tries per dab")
	_spin(opt_paint, "Jitter", 0, 24, 0, func(v: float) -> void: m.paint_jitter = v, "PaintJitter",
			"Random nudge in px")
	opt_tiles = _options_row(line2, "OptTiles")
	opt_tiles.add_child(Style.label("Layer", 12, Style.DIM))
	_layer_menu = OptionButton.new()
	_layer_menu.name = "TileLayer"
	_layer_menu.focus_mode = Control.FOCUS_NONE
	for layer_name: String in Consts.LAYER_NAMES:
		_layer_menu.add_item(layer_name)
	_layer_menu.item_selected.connect(func(i: int) -> void: m.tile_layer = i)
	opt_tiles.add_child(_layer_menu)
	opt_paste = _options_row(line2, "OptPaste")
	opt_paste.add_child(Style.label("Stamping:", 12, Style.GOLD))
	_check(opt_paste, "Blank cells see-through", true, func(on: bool) -> void: m.clip.transparent = on, "PasteTransparent")
	_button(opt_paste, "Done", func() -> void: m.clip.cancel(), "Stop stamping (Esc)")


func _options_row(parent: Node, row_name: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = row_name
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	return row


# ------------------------------------------------------------------ menus

func _menus() -> Array:
	return [
		["File", [
			["New map...", "new", "Ctrl+N"], ["Open...", "open", "Ctrl+O"], ["@recent", "Open recent"], "-",
			["Save", "save", "Ctrl+S"], ["Save as...", "save_as", "Ctrl+Shift+S"], ["Resize map...", "resize"],
			["Export image...", "export"], "-",
			["Play", "play", "F5"], ["Play here", "play_here", "F6"]]],
		["Edit", [
			["Undo", "undo", "Ctrl+Z"], ["Redo", "redo", "Ctrl+Y"], "-",
			["Cut", "cut", "Ctrl+X"], ["Copy", "copy", "Ctrl+C"], ["Paste", "paste", "Ctrl+V"],
			["Delete", "delete", "Del"], ["Duplicate", "duplicate", "Ctrl+D"], "-",
			["Select all", "select_all", "Ctrl+A"], ["Deselect", "deselect", "Esc"], "-",
			["Blank cells see-through when pasting", "transparent", "", "check"], "-",
			["Save selection as prefab...", "prefab_save", "Ctrl+Shift+P"]]],
		["View", [
			["Terrain", "vis:terrain", "", "check"], ["Ground details and shadows", "vis:detail", "", "check"],
			["Stamped tiles", "vis:tiles", "", "check"], ["Sprites", "vis:objects", "", "check"], "-",
			["Grid", "vis:grid", "G", "check"], ["Screen guides (320 x 180)", "vis:screens", "K", "check"],
			["Height tints", "vis:heights", "H", "check"], ["Warnings", "vis:warnings", "", "check"],
			["Minimap and panels", "vis:panels", "Tab", "check"], "-",
			["Lock terrain", "lock:terrain", "", "check"], ["Lock stamped tiles", "lock:tiles", "", "check"],
			["Lock sprites", "lock:objects", "", "check"], "-",
			["New art (bright grass, tree forest)", "art:v3", "", "radio"], ["Classic art", "art:v2", "", "radio"], "-",
			["Zoom 50%", "zoom:0.5"], ["Zoom 100%", "zoom:1"], ["Zoom 200%", "zoom:2"], ["Zoom 400%", "zoom:4"],
			["Zoom to selection", "zoom_selection"], ["Fit the map", "fit", "Home"], "-",
			["Interface 100%", "ui:1", "", "radio"], ["Interface 125%", "ui:1.25", "", "radio"],
			["Interface 150%", "ui:1.5", "", "radio"], "-",
			["Shortcuts", "help", "F1"]]],
		["Tools", [
			["Frame the map...", "frame"], ["Scatter sprites...", "scatter"],
			["Smooth edges", "smooth"], ["Add streams behind waterfalls", "streams"], "-",
			["Clear the selected area", "clear_area"], ["Clear every sprite", "clear_objects"]]],
	]


func _fill_menu(pm: PopupMenu, items: Array) -> void:
	for it: Variant in items:
		if it is String:
			pm.add_separator()
			continue
		var item: Array = it
		var label: String = item[0]
		if label == "@recent":
			_recent_menu = PopupMenu.new()
			_recent_menu.name = "Recent"
			pm.add_child(_recent_menu)
			pm.add_submenu_node_item(String(item[1]), _recent_menu)
			_recent_menu.id_pressed.connect(func(id: int) -> void: m.open_recent(id))
			pm.about_to_popup.connect(rebuild_recent)
			continue
		var action: String = item[1]
		var hint: String = item[2] if item.size() > 2 else ""
		var kind: String = item[3] if item.size() > 3 else ""
		var text: String = label if hint == "" else "%s      %s" % [label, hint]
		match kind:
			"check":
				pm.add_check_item(text)
			"radio":
				pm.add_radio_check_item(text)
			_:
				pm.add_item(text)
		var index: int = pm.item_count - 1
		pm.set_item_metadata(index, action)
		if kind != "":
			_checks[action] = [pm, index]
	pm.index_pressed.connect(func(i: int) -> void: m.run_action(String(pm.get_item_metadata(i))))
	pm.about_to_popup.connect(sync_checks)


## Ticks every checkable menu item from the controller's state.
func sync_checks() -> void:
	for action: String in _checks:
		var pair: Array = _checks[action]
		(pair[0] as PopupMenu).set_item_checked(pair[1], m.check_state(action))
	for key: String in _layer_boxes:
		var parts: PackedStringArray = key.split(":")
		var on: bool = m.check_state(("vis:" if parts[0] == "vis" else "lock:") + parts[1])
		var box: CheckBox = _layer_boxes[key]
		if box.button_pressed != on:
			box.set_pressed_no_signal(on)


func rebuild_recent() -> void:
	if _recent_menu == null:
		return
	_recent_menu.clear()
	var files: PackedStringArray = m.recent_files
	if files.is_empty():
		_recent_menu.add_item("(nothing yet)")
		_recent_menu.set_item_disabled(0, true)
		return
	for f: String in files:
		_recent_menu.add_item(f.get_file())


# ------------------------------------------------------------------ side bar

func _build_side() -> void:
	side = _panel(6)
	side.name = "SideBar"
	side.anchor_bottom = 1.0
	root.add_child(side)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	side.add_child(column)
	var tabs := GridContainer.new()
	tabs.name = "Modes"
	tabs.columns = 4
	tabs.add_theme_constant_override("h_separation", 3)
	tabs.add_theme_constant_override("v_separation", 3)
	column.add_child(tabs)
	for i: int in Consts.MODE_NAMES.size():
		var b: Button = _button(tabs, "%d  %s" % [i + 1, Consts.MODE_NAMES[i]], func() -> void: m.select_mode(i))
		b.toggle_mode = true
		b.name = "Mode_" + String(Consts.MODE_NAMES[i])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mode_buttons.append(b)
	hint_label = Style.label("", 12, Style.DIM)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.custom_minimum_size = Vector2(150, 0)
	column.add_child(hint_label)
	column.add_child(HSeparator.new())
	mode_panels = [_land_panel(), _ground_panel(), _feature_panel(), _decal_panel(), _object_panel(),
			_tile_panel(), _prefab_panel()]
	for p: Control in mode_panels:
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(p)
	_handle = Control.new()
	_handle.name = "SideHandle"
	_handle.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	_handle.mouse_filter = Control.MOUSE_FILTER_STOP
	_handle.tooltip_text = "Drag to resize the side bar"
	_handle.gui_input.connect(_on_handle_input)
	root.add_child(_handle)


func _on_handle_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		set_side_width(side_width + event.relative.x)


func set_side_width(value: float) -> void:
	side_width = clampf(value, SIDE_MIN, SIDE_MAX)
	layout()


func _picks_panel(mode: int, choices: Array, textures: Array, edge: float = 88.0) -> Control:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	scroll.add_child(flow)
	pick_buttons[mode] = {}
	for i: int in choices.size():
		var c: Array = choices[i]
		var b: Button = _tile_button(textures[i], String(c[1]), "%s: %s" % [c[1], c[2]] if String(c[2]) != "" else String(c[1]), edge)
		b.pressed.connect(func() -> void: m.select_pick(mode, String(c[0])))
		flow.add_child(b)
		pick_buttons[mode][String(c[0])] = b
	return scroll


func _land_panel() -> Control:
	var textures: Array = []
	for c: Array in Consts.LAND:
		textures.append(_swatch(String(c[0])))
	return _picks_panel(Consts.Mode.LAND, Consts.LAND, textures)


func _ground_panel() -> Control:
	var ground: String = OverworldTerrain.sheet_path("ground")
	var water: String = OverworldTerrain.sheet_path("water")
	var soil: String = OverworldTerrain.sheet_path("soil")
	var textures: Array = [
		_atlas(ground, Rect2(0, 0, 16, 16)), _atlas(ground, Rect2(112, 48, 16, 16)),
		_atlas(water, Rect2(0, 64, 16, 16)), _atlas(ground, Rect2(64, 80, 16, 16)),
		_atlas(soil, Rect2(112, 16, 16, 16)),
	]
	return _picks_panel(Consts.Mode.GROUND, Consts.GROUND, textures)


func _feature_panel() -> Control:
	var cliffs: String = OverworldTerrain.sheet_path("cliffs")
	var ow: String = OverworldTerrain.OW
	var bridges: String = OverworldTerrain.BRIDGES_V3
	var textures: Array = []
	for c: Array in Consts.FEATURES:
		match String(c[0]):
			"S3", "S2", "S1":
				textures.append(_atlas(cliffs, Rect2(96, 0, 16, 48)))
			"W2", "W3":
				textures.append(_atlas(ow + "anim_cliff_waterfall_v2_4f.png", Rect2(0, 0, 32, 32)))
			"G":
				textures.append(_atlas(ow + "cliff_caves_v2_16px.png", Rect2(0, 0, 48, 32)))
			"X":
				textures.append(_atlas(ow + "cliff_caves_v2_16px.png", Rect2(48, 0, 48, 32)))
			"BV":
				textures.append(_atlas(bridges, Rect2(0, 0, 48, 64)))
			_:
				textures.append(_atlas(bridges, Rect2(48, 0, 64, 48)))
	return _picks_panel(Consts.Mode.FEATURES, Consts.FEATURES, textures)


func _decal_panel() -> Control:
	var choices: Array = []
	var textures: Array = []
	var ground: String = OverworldTerrain.sheet_path("ground")
	var base: Image = (load(ground) as Texture2D).get_image()
	for key: String in OverworldTerrain.DECALS:
		choices.append([key, key.capitalize().replace("_", " "), ""])
		var cell: Vector2i = OverworldTerrain.DECALS[key]
		var img: Image = base.get_region(Rect2i(0, 0, 16, 16))
		img.blend_rect(base, Rect2i(cell * 16, Vector2i(16, 16)), Vector2i.ZERO)
		textures.append(ImageTexture.create_from_image(img))
	return _picks_panel(Consts.Mode.DECALS, choices, textures)


func _object_panel() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	brush_set_row = HBoxContainer.new()
	brush_set_row.visible = false
	brush_set_label = Style.label("", 12, Style.TEAL)
	brush_set_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brush_set_row.add_child(brush_set_label)
	_button(brush_set_row, "Clear set", func() -> void: m.clear_brush_set(), "Paint with the single picked sprite again")
	box.add_child(brush_set_row)
	browser = SpriteBrowser.new()
	browser.name = "SpriteBrowser"
	browser.size_flags_vertical = Control.SIZE_EXPAND_FILL
	browser.picked.connect(func(id: String) -> void: m.on_sprite_picked(id))
	browser.multi_picked.connect(func(ids: PackedStringArray) -> void: m.on_sprite_set(ids))
	box.add_child(browser)
	return box


func _tile_panel() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	sheet_menu = OptionButton.new()
	sheet_menu.focus_mode = Control.FOCUS_NONE
	sheet_menu.clip_text = true
	box.add_child(sheet_menu)
	var row := HBoxContainer.new()
	box.add_child(row)
	_button(row, "Zoom -", func() -> void: picker.set_zoom(picker.zoom - 1.0))
	_button(row, "Zoom +", func() -> void: picker.set_zoom(picker.zoom + 1.0))
	row.add_child(Style.label("Drag over tiles to pick a block", 12, Style.DIM))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	picker = TilePicker.new()
	picker.picked.connect(func(r: Rect2i) -> void: m.tile_region = r)
	scroll.add_child(picker)
	for sheet: String in m.tile_sheets():
		sheet_menu.add_item(sheet.get_base_dir().get_file() + " / " + sheet.get_file().get_basename())
		sheet_menu.set_item_metadata(sheet_menu.item_count - 1, sheet)
	sheet_menu.item_selected.connect(func(i: int) -> void: m.select_sheet(sheet_menu.get_item_metadata(i)))
	return box


func _prefab_panel() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	var row := HBoxContainer.new()
	box.add_child(row)
	_button(row, "Save selection as prefab", func() -> void: m.run_action("prefab_save"),
			"Select an area with the Select tool (M) first")
	_button(row, "Refresh", func() -> void: refresh_prefabs())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	prefab_box = VBoxContainer.new()
	prefab_box.name = "PrefabList"
	prefab_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prefab_box.add_theme_constant_override("separation", 4)
	scroll.add_child(prefab_box)
	_button(box, "Delete the stamped prefab", func() -> void: m.delete_current_prefab(), "Removes its file")
	return box


## Lists data/maps/prefabs as big buttons (name, size). Click one to stamp it.
func refresh_prefabs() -> void:
	if prefab_box == null:
		return
	for c: Node in prefab_box.get_children():
		prefab_box.remove_child(c)
		c.queue_free()
	prefab_buttons.clear()
	var list: Array[Dictionary] = m.clip.list_prefabs()
	if list.is_empty():
		var empty: Label = Style.label("No prefabs yet.\nSelect an area (M), then \"Save selection as prefab\".", 12, Style.DIM)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		prefab_box.add_child(empty)
		return
	for p: Dictionary in list:
		var b := Button.new()
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "  %s    %d x %d" % [String(p["name"]).capitalize().replace("_", " "), p["size"].x, p["size"].y]
		b.custom_minimum_size.y = 36
		b.tooltip_text = p["path"]
		Style.style_button(b, 10, 6)
		var path: String = p["path"]
		b.pressed.connect(func() -> void: m.stamp_prefab(path))
		b.button_pressed = path == m.clip.prefab_path and m.clip.armed
		prefab_box.add_child(b)
		prefab_buttons[path] = b


## A little picture for the Land palette, drawn in code.
static func _swatch(kind: String) -> Texture2D:
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	var grass := Color("#8fc774")
	var light := Color("#b8de90")
	var dark := Color("#335e43")
	var leaf := Color("#4e824c")
	var rock := Color("#9c8164")
	var shade := Color("#6e5646")
	var base := Color("#4a3830")
	match kind:
		"0":
			img.fill(grass)
			for p: Vector2i in [Vector2i(5, 6), Vector2i(6, 6), Vector2i(6, 5), Vector2i(16, 15), Vector2i(17, 15), Vector2i(17, 14)]:
				img.set_pixelv(p, Color("#6da35e"))
		"1":
			img.fill(grass)
			img.fill_rect(Rect2i(0, 0, 24, 14), light)
			img.fill_rect(Rect2i(0, 14, 24, 8), rock)
			img.fill_rect(Rect2i(0, 14, 24, 1), Color("#6da35e"))
			img.fill_rect(Rect2i(0, 19, 24, 3), shade)
			img.fill_rect(Rect2i(0, 21, 24, 1), base)
		"2":
			img.fill(grass)
			img.fill_rect(Rect2i(0, 0, 24, 6), Color("#d6f3ff").lerp(light, 0.7))
			img.fill_rect(Rect2i(0, 6, 24, 5), rock)
			img.fill_rect(Rect2i(0, 11, 24, 6), light)
			img.fill_rect(Rect2i(0, 17, 24, 5), rock)
			img.fill_rect(Rect2i(0, 20, 24, 2), shade)
			img.fill_rect(Rect2i(0, 21, 24, 1), base)
		"T":
			img.fill(dark)
			for p: Vector2i in [Vector2i(6, 6), Vector2i(17, 7), Vector2i(10, 16), Vector2i(19, 18), Vector2i(4, 18)]:
				for y: int in range(-3, 4):
					for x: int in range(-3, 4):
						if Vector2(x, y).length() <= 3.2:
							img.set_pixel(clampi(p.x + x, 0, 23), clampi(p.y + y, 0, 23), leaf if x + y > 0 else Color("#6da35e"))
	return ImageTexture.create_from_image(img)


# ------------------------------------------------------------------ right column

func _build_right() -> void:
	right_col = VBoxContainer.new()
	right_col.name = "RightColumn"
	right_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_col.anchor_left = 1.0
	right_col.anchor_right = 1.0
	right_col.offset_left = -RIGHT_W - 8.0
	right_col.offset_right = -8.0
	right_col.add_theme_constant_override("separation", 6)
	root.add_child(right_col)

	var map_panel: PanelContainer = _panel(6)
	map_panel.name = "MinimapPanel"
	right_col.add_child(map_panel)
	var map_box := VBoxContainer.new()
	map_box.add_theme_constant_override("separation", 4)
	map_panel.add_child(map_box)
	map_box.add_child(Style.label("Map", 13, Style.GOLD))
	minimap = Minimap.new()
	minimap.name = "Minimap"
	minimap.custom_minimum_size = Vector2(RIGHT_W - 14.0, 140.0)
	minimap.navigate.connect(func(pos: Vector2) -> void: m.center_view_on(pos))
	map_box.add_child(minimap)

	inspector = Inspector.new()
	inspector.name = "Inspector"
	inspector.about_to_change.connect(func() -> void: m.inspector_begin())
	inspector.changed.connect(func() -> void: m.inspector_changed())
	inspector.delete_requested.connect(func() -> void: m.run_action("delete"))
	inspector.duplicate_requested.connect(func() -> void: m.run_action("duplicate"))
	right_col.add_child(inspector)

	var layers: PanelContainer = _panel(6)
	layers.name = "LayersPanel"
	right_col.add_child(layers)
	var lbox := VBoxContainer.new()
	lbox.add_theme_constant_override("separation", 2)
	layers.add_child(lbox)
	var head := Button.new()
	head.text = "Layers  (eye = show, padlock = lock)"
	head.flat = true
	head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.focus_mode = Control.FOCUS_NONE
	head.add_theme_color_override("font_color", Style.GOLD)
	head.add_theme_font_size_override("font_size", 12)
	lbox.add_child(head)
	layers_body = VBoxContainer.new()
	layers_body.name = "LayerRows"
	lbox.add_child(layers_body)
	head.pressed.connect(func() -> void: layers_body.visible = not layers_body.visible)
	for entry: Array in [["terrain", "Terrain", true], ["detail", "Details and shadows", false], ["tiles", "Stamped tiles", true],
			["objects", "Sprites", true]]:
		_layer_row(entry[0], entry[1], entry[2])
	for entry: Array in [["grid", "Grid"], ["screens", "Screen guides"], ["heights", "Height tints"], ["warnings", "Warnings"]]:
		var row := HBoxContainer.new()
		layers_body.add_child(row)
		var box := CheckBox.new()
		box.text = entry[1]
		box.focus_mode = Control.FOCUS_NONE
		box.add_theme_font_size_override("font_size", 12)
		box.add_theme_color_override("font_color", Style.TEXT)
		var key: String = entry[0]
		box.toggled.connect(func(on: bool) -> void: m.set_layer_visible(key, on))
		box.name = "Layer_" + key
		row.add_child(box)
		_layer_boxes["vis:" + key] = box


func _layer_row(key: String, text: String, lockable: bool) -> void:
	var row := HBoxContainer.new()
	layers_body.add_child(row)
	var vis := CheckBox.new()
	vis.text = text
	vis.focus_mode = Control.FOCUS_NONE
	vis.add_theme_font_size_override("font_size", 12)
	vis.add_theme_color_override("font_color", Style.TEXT)
	vis.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vis.name = "Layer_" + key
	vis.toggled.connect(func(on: bool) -> void: m.set_layer_visible(key, on))
	row.add_child(vis)
	_layer_boxes["vis:" + key] = vis
	if lockable:
		var lock := CheckBox.new()
		lock.text = "lock"
		lock.focus_mode = Control.FOCUS_NONE
		lock.add_theme_font_size_override("font_size", 11)
		lock.add_theme_color_override("font_color", Style.DIM)
		lock.name = "Lock_" + key
		lock.toggled.connect(func(on: bool) -> void: m.set_layer_locked(key, on))
		row.add_child(lock)
		_layer_boxes["lock:" + key] = lock


# ---------------------------------------------------------------------- status

func _build_status() -> void:
	status_panel = _panel(5)
	status_panel.name = "StatusBar"
	status_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	status_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(status_panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 1)
	status_panel.add_child(rows)
	status_line = Style.label("", 12, Style.TEXT)
	status_line.clip_text = true
	rows.add_child(status_line)
	status_hint = Style.label("", 12, Style.DIM)
	status_hint.clip_text = true
	status_hint.custom_minimum_size.y = 18
	rows.add_child(status_hint)


func set_status(line: String, hint: String) -> void:
	status_line.text = line
	status_hint.text = hint


func set_title(text: String) -> void:
	title_label.text = text


# ----------------------------------------------------------------- state sync

## Shows the mode's panel and the tools that belong to it.
func set_mode(index: int) -> void:
	for i: int in mode_buttons.size():
		mode_buttons[i].set_pressed_no_signal(i == index)
		mode_panels[i].visible = i == index
	hint_label.text = Consts.MODE_HINTS[index]
	if index == Consts.Mode.PREFABS:
		refresh_prefabs()
	sync_tools()


## Shows only the tools of the current mode and the options of the current tool.
func sync_tools() -> void:
	var allowed: Array = Consts.TOOLS_BY_MODE[m.mode]
	for tool_id: int in tool_buttons:
		var b: Button = tool_buttons[tool_id]
		b.visible = allowed.has(tool_id)
		b.set_pressed_no_signal(m.tool == tool_id)
		if m.mode == Consts.Mode.OBJECTS and tool_id == Consts.Tool.PENCIL:
			b.text = " Place"
		else:
			b.text = " " + String(Consts.TOOL_NAMES[tool_id])
	var terrain_like: bool = m.mode in [Consts.Mode.LAND, Consts.Mode.GROUND, Consts.Mode.DECALS]
	var shaped: bool = m.tool in [Consts.Tool.RECT, Consts.Tool.ELLIPSE]
	opt_brush.visible = terrain_like and m.tool in [Consts.Tool.PENCIL, Consts.Tool.LINE]
	opt_shape.visible = m.mode != Consts.Mode.OBJECTS and m.mode != Consts.Mode.FEATURES and shaped
	opt_paint.visible = m.mode == Consts.Mode.OBJECTS and m.tool == Consts.Tool.PAINT
	opt_tiles.visible = m.mode == Consts.Mode.TILES
	opt_paste.visible = m.clip.armed
	_layer_menu.select(m.tile_layer)


## Copies the controller's values into the option widgets (after loading settings).
func sync_options() -> void:
	(_spins["BrushSize"] as SpinBox).set_value_no_signal(m.brush)
	(_boxes["BrushRound"] as CheckBox).set_pressed_no_signal(m.brush_round)
	(_boxes["ShapeFilled"] as CheckBox).set_pressed_no_signal(m.shape_filled)
	(_spins["PaintRadius"] as SpinBox).set_value_no_signal(m.paint_radius)
	(_spins["PaintSpacing"] as SpinBox).set_value_no_signal(m.paint_spacing)
	(_spins["PaintDensity"] as SpinBox).set_value_no_signal(m.paint_density)
	(_spins["PaintJitter"] as SpinBox).set_value_no_signal(m.paint_jitter)
	(_boxes["PasteTransparent"] as CheckBox).set_pressed_no_signal(m.clip.transparent)
	_layer_menu.select(m.tile_layer)
	sync_checks()


func select_pick(mode: int, value: String) -> void:
	for key: String in pick_buttons.get(mode, {}):
		(pick_buttons[mode][key] as Button).set_pressed_no_signal(key == value)


func select_sheet(sheet: String) -> void:
	for i: int in sheet_menu.item_count:
		if sheet_menu.get_item_metadata(i) == sheet:
			sheet_menu.select(i)
	picker.show_sheet(load(sheet) as Texture2D)


func show_brush_set(ids: PackedStringArray) -> void:
	brush_set_row.visible = ids.size() > 1
	brush_set_label.text = "Brush set: %d sprites (Paint picks at random)" % ids.size()


func show_inspector(indices: Array[int], data: RefCounted) -> void:
	inspector.show_objects(indices, data)


# ------------------------------------------------------------------- help sheet

static func help_sections() -> Array:
	return [
		["Modes and tools", [["1 - 7", "Land, Ground, Features, Decals, Objects, Tiles, Prefabs"],
				["B", "Brush, or Place in Objects mode"], ["L / R / E", "Line, rectangle, oval"],
				["F / X", "Fill, swap every matching cell"], ["M", "Select (tiles or sprites)"],
				["P / T", "Paint scatter brush / erase sprites"], ["Alt + click", "Pick up what is under the mouse"],
				["[ / ]", "Smaller or bigger brush"]]],
		["Moving around", [["Space + drag / Middle drag", "Pan"], ["W A S D / Arrows", "Pan with the keyboard"],
				["Mouse wheel", "Zoom"], ["Home", "Fit the whole map"], ["Tab", "Hide or show the panels"],
				["G / K / H", "Grid, screen guides, height tints"]]],
		["Selecting and clipboard", [["Ctrl + A", "Select everything"], ["Shift + click", "Add to the selection"],
				["Ctrl + C / X / V", "Copy, cut, paste (then click to stamp)"], ["Delete", "Remove the selection"],
				["Ctrl + D", "Duplicate sprites"], ["Ctrl + arrows", "Nudge selected sprites"],
				["Esc", "Cancel stamping or clear the selection"], ["Ctrl + Shift + P", "Save the selection as a prefab"]]],
		["Painting sprites", [["Place", "Click to put one sprite down; fences and crops lay lines"],
				["Paint", "Hold and drag to scatter; right-drag erases inside the circle"],
				["Select", "Click or box-select, drag to move, Shift adds"],
				["Ctrl / Shift + click a sprite", "Build a brush set in the sprite list"],
				["Ctrl + F", "Search sprites"]]],
		["Files", [["Ctrl + N / O", "New / open"], ["Ctrl + S", "Save"], ["Ctrl + Shift + S", "Save as"],
				["Ctrl + Z / Y", "Undo / redo"], ["F5", "Walk the map"], ["F6", "Walk from the mouse"],
				["F1", "This sheet"]]],
	]
