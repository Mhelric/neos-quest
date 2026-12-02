extends Node
## The map maker (docs/map_maker.md): paint land, ground, features, decals, sprites, tiles and
## prefabs, see them through OverworldTerrain as you go, and walk the result.
## Run scenes/tools/map_maker.tscn (F6 in the editor).
##
## This file is the controller: it owns the map, the view and the state. The pieces:
##   maker_consts.gd   shared names and tables      maker_ui.gd       menus, panels, status bar
##   maker_tools.gd    what each tool does          maker_clip.gd     clipboard and prefabs
##   maker_auto.gd     frame, scatter, smooth       maker_overlay.gd  grid, selections, previews
##   sprite_browser.gd, minimap.gd, inspector.gd, help_overlay.gd are the widgets.

const Consts := preload("res://scripts/tools/map_maker/maker_consts.gd")
const MapData := preload("res://scripts/tools/map_maker/map_data.gd")
const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const Builder := preload("res://scripts/tools/map_maker/map_builder.gd")
const Session := preload("res://scripts/tools/map_maker/map_session.gd")
const Tools := preload("res://scripts/tools/map_maker/maker_tools.gd")
const Clip := preload("res://scripts/tools/map_maker/maker_clip.gd")
const Auto := preload("res://scripts/tools/map_maker/maker_auto.gd")
const Overlay := preload("res://scripts/tools/map_maker/maker_overlay.gd")
const Ui := preload("res://scripts/tools/map_maker/maker_ui.gd")
const PLAY_SCENE: String = "res://scenes/tools/map_play.tscn"
const MAP_DIR: String = "res://data/maps/"
const TILE: int = 16
const ZOOMS: Array[float] = Consts.ZOOMS
const RECENT_MAX: int = 8

const Mode := Consts.Mode
const Tool := Consts.Tool

# ------------------------------------------------------------------ state
var data: RefCounted
var path: String = ""
var dirty: bool = false
var mode: int = Mode.LAND
var tool: int = Tool.PENCIL
var brush: int = 1
var brush_round: bool = false
var shape_filled: bool = true
var picks: Dictionary = {
	Mode.LAND: "1", Mode.GROUND: "d", Mode.FEATURES: "S3", Mode.DECALS: "daisy",
	Mode.OBJECTS: "tree_oak", Mode.TILES: "", Mode.PREFABS: "",
}
## Sprites painted at random by the Paint tool (empty = just the picked one).
var brush_set: PackedStringArray = PackedStringArray()
var paint_radius: float = 28.0
var paint_spacing: float = 14.0
var paint_density: int = 3
var paint_jitter: float = 0.0
var tile_sheet: String = ""
var tile_region := Rect2i(0, 0, 1, 1)
var tile_layer: int = 0
var layer_visible: Dictionary = {
	"terrain": true, "detail": true, "tiles": true, "objects": true, "grid": true,
	"screens": false, "heights": false, "warnings": true, "panels": true,
}
var layer_locked: Dictionary = {"terrain": false, "tiles": false, "objects": false}
## The tile selection (zero size = none) and the selected sprites (indices into data.objects).
var sel_rect := Rect2i()
var sel_objects: Array[int] = []
## Features that can't be built and shapes that look wrong.
var problems: Array[Dictionary] = []
var warnings: Array[Dictionary] = []
var last_build_ms: float = 0.0
var notice: String = ""
var stroke_changed: bool = false
var recent_files: PackedStringArray = PackedStringArray()
var ui_scale: float = 1.0
var rng := RandomNumberGenerator.new()

var camera: Camera2D
var world: Node2D
var tools: RefCounted
var clip: RefCounted
var ui: RefCounted
## The cliff faces of the map, recomputed when the terrain changes.
var faces: Dictionary:
	get:
		if _faces_dirty and data != null:
			_faces = data.find_faces()
			_faces_dirty = false
		return _faces

var _faces: Dictionary = {}
var _faces_dirty: bool = true
var _terrain_root: Node2D
var _stamp_root: Node2D
var _object_root: Node2D
var _overlay: Node2D
var _ghost: Sprite2D
var _need_terrain: bool = true
var _need_objects: bool = true
var _need_stamps: bool = true
var _need_check: bool = true
var _build_wait: float = 0.0
var _panning: bool = false
var _mouse := Vector2.ZERO
var _mode_tools: Dictionary = {}
var _undo: Array[Dictionary] = []
var _redo: Array[Dictionary] = []
var _autosave_t: float = 0.0
var _autosave_pending: bool = false
var _inspect_snap: Dictionary = {}
var _dialog: ConfirmationDialog
var _view_sent := Rect2()


# ------------------------------------------------------------------ setup

func _ready() -> void:
	get_tree().paused = false
	HUD.visible = false
	HUD.set_process(false)
	PauseMenu.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().auto_accept_quit = false
	rng.randomize()
	_load_settings()
	_setup_window()
	RenderingServer.set_default_clear_color(Color("#15131c"))
	clip = Clip.new(self)
	tools = Tools.new(self)
	_build_world()
	var layer := CanvasLayer.new()
	layer.name = "UiLayer"
	layer.layer = 50
	add_child(layer)
	ui = Ui.new()
	ui.m = self
	ui.build(layer)
	_tool_defaults()
	if Session.data != null:
		data = Session.data
		path = Session.path
		dirty = Session.dirty
		_undo = Session.undo
		_redo = Session.redo
		camera.position = Session.camera_pos
		_set_zoom(Session.zoom)
	else:
		_restore_last_session()
	ui.minimap.set_data(data)
	select_sheet(tile_sheets()[0] if not tile_sheets().is_empty() else "")
	for sheet: String in tile_sheets():
		if sheet.ends_with("overworld_ground_v3_16px.png"):
			select_sheet(sheet)
	ui.sync_options()
	select_mode(mode)
	ui.refresh_prefabs()
	_apply_layers()
	_update_title()
	_first_fit()


## The panels only get their size after the first frames: fit the map once they have it.
func _first_fit() -> void:
	ui.layout()
	await get_tree().process_frame
	await get_tree().process_frame
	ui.layout()
	if Session.data == null:
		fit_view()


func _tool_defaults() -> void:
	for md: int in Consts.TOOLS_BY_MODE:
		var list: Array = Consts.TOOLS_BY_MODE[md]
		_mode_tools[md] = list[0] if not list.is_empty() else Tool.PENCIL
	tool = _mode_tools[mode]


func _setup_window() -> void:
	var window: Window = get_window()
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	window.content_scale_factor = ui_scale
	window.title = "Neo's Quest - Map Maker"
	if window.mode == Window.MODE_WINDOWED:
		var usable: Rect2i = DisplayServer.screen_get_usable_rect(window.current_screen)
		window.size = Vector2i(1600, 900).min(usable.size - Vector2i(24, 56))
		window.position = usable.position + (usable.size - window.size) / 2


func _restore_last_session() -> void:
	var cfg := ConfigFile.new()
	cfg.load(Session.store_dir + "map_maker.cfg")
	var restored: RefCounted = MapData.load_file(Session.store_dir + "map_maker_autosave.gd")
	if restored != null:
		_use_map(restored, String(cfg.get_value("last", "path", "")))
		dirty = bool(cfg.get_value("last", "dirty", false))
		notice = "Picked up where you left off."
	else:
		_use_map(MapData.blank(40, 24), "")
		notice = "New 40 x 24 map. File > Open starts from the field draft."


func _use_map(map: RefCounted, map_path: String) -> void:
	data = map
	path = map_path
	dirty = false
	_undo.clear()
	_redo.clear()
	if tools != null:
		tools.cancel()
	if clip != null:
		clip.cancel()
	sel_rect = Rect2i()
	sel_objects = []
	refresh_all()
	if ui != null:
		ui.minimap.set_data(data)
		ui.show_inspector([] as Array[int], data)
	fit_view()
	_update_title()


func _build_world() -> void:
	world = Node2D.new()
	world.name = "World"
	add_child(world)
	_terrain_root = Node2D.new()
	_terrain_root.name = "TerrainRoot"
	world.add_child(_terrain_root)
	_stamp_root = Node2D.new()
	_stamp_root.name = "StampRoot"
	world.add_child(_stamp_root)
	_object_root = Node2D.new()
	_object_root.name = "ObjectRoot"
	_object_root.y_sort_enabled = true
	world.add_child(_object_root)
	_ghost = Sprite2D.new()
	_ghost.centered = false
	_ghost.modulate = Color(1, 1, 1, 0.55)
	_ghost.z_index = 50
	world.add_child(_ghost)
	_overlay = Overlay.new(self)
	world.add_child(_overlay)
	camera = Camera2D.new()
	world.add_child(camera)
	camera.make_current()


# ------------------------------------------------------------------ settings

func _cfg() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(Session.store_dir + "map_maker.cfg")
	return cfg


func _load_settings() -> void:
	var cfg: ConfigFile = _cfg()
	ui_scale = float(cfg.get_value("view", "ui_scale", 1.0))
	OverworldTerrain.art = String(cfg.get_value("view", "art", OverworldTerrain.art))
	for key: String in layer_visible:
		layer_visible[key] = bool(cfg.get_value("layers", key, layer_visible[key]))
	for key: String in layer_locked:
		layer_locked[key] = false
	recent_files = PackedStringArray()
	for f: Variant in cfg.get_value("recent", "files", []):
		if FileAccess.file_exists(String(f)):
			recent_files.append(String(f))
	brush = int(cfg.get_value("tools", "brush", 1))
	brush_round = bool(cfg.get_value("tools", "round", false))
	shape_filled = bool(cfg.get_value("tools", "filled", true))
	paint_radius = float(cfg.get_value("tools", "paint_radius", 28.0))
	paint_spacing = float(cfg.get_value("tools", "paint_spacing", 14.0))
	paint_density = int(cfg.get_value("tools", "paint_density", 3))
	paint_jitter = float(cfg.get_value("tools", "paint_jitter", 0.0))


func save_settings() -> void:
	var cfg: ConfigFile = _cfg()
	cfg.set_value("view", "ui_scale", ui_scale)
	cfg.set_value("view", "art", OverworldTerrain.art)
	for key: String in layer_visible:
		cfg.set_value("layers", key, layer_visible[key])
	cfg.set_value("recent", "files", recent_files)
	cfg.set_value("tools", "brush", brush)
	cfg.set_value("tools", "round", brush_round)
	cfg.set_value("tools", "filled", shape_filled)
	cfg.set_value("tools", "paint_radius", paint_radius)
	cfg.set_value("tools", "paint_spacing", paint_spacing)
	cfg.set_value("tools", "paint_density", paint_density)
	cfg.set_value("tools", "paint_jitter", paint_jitter)
	cfg.save(Session.store_dir + "map_maker.cfg")


# ---------------------------------------------------------------- mode and tool

func select_mode(index: int) -> void:
	tools.cancel()
	clip.cancel()
	mode = clampi(index, 0, Consts.MODE_NAMES.size() - 1)
	tool = int(_mode_tools.get(mode, Tool.PENCIL))
	ui.set_mode(mode)
	if picks.has(mode) and String(picks[mode]) != "":
		ui.select_pick(mode, String(picks[mode]))
	if mode == Mode.OBJECTS:
		ui.browser.select(String(picks[Mode.OBJECTS]))


func select_tool(index: int) -> void:
	var allowed: Array = Consts.TOOLS_BY_MODE[mode]
	if not allowed.has(index):
		return
	tools.cancel()
	clip.cancel()
	tool = index
	_mode_tools[mode] = index
	ui.sync_tools()


func select_pick(for_mode: int, value: String) -> void:
	picks[for_mode] = value
	ui.select_pick(for_mode, value)


func select_sheet(sheet: String) -> void:
	tile_sheet = sheet
	if sheet != "" and ui != null:
		ui.select_sheet(sheet)


## Every PNG in the 16 px tileset folders, so new sheets show up by themselves.
static func tile_sheets() -> PackedStringArray:
	var out := PackedStringArray()
	for folder: String in Consts.SHEET_DIRS:
		var dir_path: String = "res://assets/tilesets/%s/" % folder
		for file: String in DirAccess.get_files_at(dir_path):
			if file.ends_with(".png"):
				out.append(dir_path + file)
	return out


## The sprite list reported a plain click.
func on_sprite_picked(id: String) -> void:
	picks[Mode.OBJECTS] = id
	brush_set = PackedStringArray()
	ui.show_brush_set(brush_set)
	if mode == Mode.OBJECTS and (tool == Tool.SELECT or tool == Tool.ERASE):
		select_tool(Tool.PENCIL)


## The sprite list reported a brush set (Ctrl/Shift-click).
func on_sprite_set(ids: PackedStringArray) -> void:
	brush_set = ids if ids.size() > 1 else PackedStringArray()
	if not ids.is_empty():
		picks[Mode.OBJECTS] = ids[0]
	ui.show_brush_set(brush_set)
	if mode == Mode.OBJECTS and brush_set.size() > 1:
		select_tool(Tool.PAINT)


func clear_brush_set() -> void:
	brush_set = PackedStringArray()
	ui.show_brush_set(brush_set)
	ui.browser.set_multi(PackedStringArray([String(picks[Mode.OBJECTS])]))


## The sprites the Paint tool draws from.
func paint_ids() -> PackedStringArray:
	if brush_set.size() > 1:
		return brush_set
	var id: String = String(picks[Mode.OBJECTS])
	return PackedStringArray([id]) if id != "" else PackedStringArray()


func note_placed(id: String) -> void:
	if ui != null:
		ui.browser.add_recent(id)


func on_paste_state() -> void:
	ui.sync_tools()
	ui.refresh_prefabs()


func on_prefabs_changed() -> void:
	ui.refresh_prefabs()


func set_brush(size: int) -> void:
	brush = clampi(size, 1, 9)
	ui.sync_options()


# ------------------------------------------------------------- layers and view

func is_locked(layer_name: String) -> bool:
	return bool(layer_locked.get(layer_name, false))


func set_layer_visible(key: String, on: bool) -> void:
	layer_visible[key] = on
	_apply_layers()
	ui.sync_checks()
	save_settings()


func set_layer_locked(key: String, on: bool) -> void:
	layer_locked[key] = on
	ui.sync_checks()


func _apply_layers() -> void:
	_terrain_root.visible = bool(layer_visible["terrain"])
	var terrain: Node = _terrain_root.get_node_or_null("Terrain")
	if terrain != null and terrain.get("detail") != null:
		(terrain.detail as TileMapLayer).visible = bool(layer_visible["detail"])
	if terrain != null and terrain.get("terrace_shadows") != null:
		(terrain.terrace_shadows as TileMapLayer).visible = bool(layer_visible["detail"])
	_stamp_root.visible = bool(layer_visible["tiles"])
	_object_root.visible = bool(layer_visible["objects"])
	var panels: bool = bool(layer_visible["panels"])
	ui.side.visible = panels
	ui.right_col.visible = panels
	ui._handle.visible = panels


## Is a checkable menu item ticked?
func check_state(action: String) -> bool:
	var parts: PackedStringArray = action.split(":")
	match parts[0]:
		"vis":
			return bool(layer_visible.get(parts[1], false))
		"lock":
			return bool(layer_locked.get(parts[1], false))
		"art":
			return OverworldTerrain.art == parts[1]
		"ui":
			return is_equal_approx(ui_scale, float(parts[1]))
		"transparent":
			return clip.transparent
	return false


func canvas_hovered() -> bool:
	return get_viewport().gui_get_hovered_control() == null


func mouse_world() -> Vector2:
	return world_at(_mouse)


func world_at(screen: Vector2) -> Vector2:
	return world.get_viewport().get_canvas_transform().affine_inverse() * screen


static func cell_of(at: Vector2) -> Vector2i:
	return Vector2i((at / TILE).floor())


func _set_zoom(value: float) -> void:
	camera.zoom = Vector2(value, value)


func _zoom_index() -> int:
	var index: int = 0
	for i: int in ZOOMS.size():
		if absf(ZOOMS[i] - camera.zoom.x) < absf(ZOOMS[index] - camera.zoom.x):
			index = i
	return index


func _zoom_step(direction: int, around: Vector2) -> void:
	var before: Vector2 = world_at(around)
	_set_zoom(ZOOMS[clampi(_zoom_index() + direction, 0, ZOOMS.size() - 1)])
	# Keep the point under the mouse still.
	var view: Vector2 = get_viewport().get_visible_rect().size
	camera.position = before - (around - view / 2.0) / camera.zoom.x
	camera.force_update_scroll()


## Puts the map position `pos` (px) in the middle of the visible canvas.
func center_view_on(pos: Vector2) -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var centre: Vector2 = ui.canvas_rect().get_center()
	camera.position = pos - (centre - view / 2.0) / camera.zoom.x
	camera.force_update_scroll()


## Zooms so `rect` (map px) fills the visible canvas.
func zoom_to_rect(rect: Rect2) -> void:
	var free: Rect2 = ui.canvas_rect()
	var fit: float = minf(free.size.x / maxf(rect.size.x, 1.0), free.size.y / maxf(rect.size.y, 1.0))
	var best: float = ZOOMS[0]
	for z: float in ZOOMS:
		if z <= fit * 0.96:
			best = z
	_set_zoom(best)
	center_view_on(rect.get_center())


## Fits the whole map into the free part of the window.
func fit_view() -> void:
	if camera == null or data == null or ui == null:
		return
	zoom_to_rect(Rect2(Vector2.ZERO, Vector2(data.size() * TILE)))


# --------------------------------------------------------------------- title

func _update_title() -> void:
	if ui == null or data == null:
		return
	var s: Vector2i = data.size()
	var shown: String = path.get_file() if path != "" else "(not saved yet)"
	ui.set_title("%s%s   %d x %d" % [shown, " *" if dirty else "", s.x, s.y])
	get_window().title = "Neo's Quest - Map Maker - %s%s" % [shown, " *" if dirty else ""]


# ------------------------------------------------------------------- dialogs

func _open_dialog(title: String, content: Control, on_ok: Callable) -> void:
	if _dialog != null:
		_dialog.queue_free()
	_dialog = ConfirmationDialog.new()
	_dialog.title = title
	_dialog.add_child(content)
	_dialog.confirmed.connect(on_ok)
	add_child(_dialog)
	tools.cancel()
	_dialog.popup_centered(Vector2i(440, 0))


## Runs `then` now, or after the user agrees to drop unsaved work.
func _confirm_discard(then: Callable) -> void:
	if not dirty:
		then.call()
		return
	var label := Label.new()
	label.text = "This map has unsaved changes. Drop them?"
	_open_dialog("Unsaved changes", label, func() -> void: then.call_deferred())


func _size_fields(start: Vector2i) -> Array:
	var box := HBoxContainer.new()
	var spins: Array = [box]
	for i: int in 2:
		var label := Label.new()
		label.text = ["Width (tiles)", "Height"][i]
		box.add_child(label)
		var spin := SpinBox.new()
		spin.min_value = MapData.MIN_SIZE[i]
		spin.max_value = MapData.MAX_SIZE[i]
		spin.value = start[i]
		box.add_child(spin)
		spins.append(spin)
	return spins


func _ask_new() -> void:
	_confirm_discard(func() -> void:
		var f: Array = _size_fields(Vector2i(40, 24))
		_open_dialog("New map (one screen is 20 x 11)", f[0], func() -> void:
			_use_map(MapData.blank(int(f[1].value), int(f[2].value)), "")))


func _ask_resize() -> void:
	var f: Array = _size_fields(data.size())
	_open_dialog("Resize (right and bottom edges)", f[0], func() -> void:
		run_edit(func() -> bool:
			data.resize(int(f[1].value), int(f[2].value))
			return true))


func map_files() -> PackedStringArray:
	var out := PackedStringArray()
	for file: String in DirAccess.get_files_at(MAP_DIR):
		if file.ends_with(".gd"):
			out.append(MAP_DIR + file)
	return out


func _ask_open() -> void:
	_confirm_discard(func() -> void:
		var files: PackedStringArray = map_files()
		var list := ItemList.new()
		list.custom_minimum_size = Vector2(420, 240)
		for file: String in files:
			list.add_item(file.get_file())
		if list.item_count > 0:
			list.select(0)
		list.item_activated.connect(func(_i: int) -> void: _dialog.get_ok_button().pressed.emit())
		_open_dialog("Open a map (data/maps)", list, func() -> void:
			var chosen: PackedInt32Array = list.get_selected_items()
			if not chosen.is_empty():
				open_map(files[chosen[0]])))


func open_map(file: String) -> bool:
	var map: RefCounted = MapData.load_file(file)
	if map == null:
		notice = "Couldn't read %s as a map." % file.get_file()
		return false
	# A hand-written draft is never overwritten: it opens as an unsaved copy.
	var made_here: bool = FileAccess.get_file_as_string(file).contains("const MAP_MAKER")
	_use_map(map, file if made_here else "")
	notice = "Opened %s." % file.get_file() if made_here else \
			"Opened %s as a copy. Save asks for a new name, so the original stays as it is." % file.get_file()
	_add_recent(file)
	return true


func open_recent(index: int) -> void:
	if index < 0 or index >= recent_files.size():
		return
	var file: String = recent_files[index]
	_confirm_discard(func() -> void: open_map(file))


func _add_recent(file: String) -> void:
	var out := PackedStringArray([file])
	for f: String in recent_files:
		if f != file and out.size() < RECENT_MAX:
			out.append(f)
	recent_files = out
	save_settings()


func _ask_save_as() -> void:
	var field := LineEdit.new()
	field.text = path.get_file().get_basename() if path != "" else "my_map"
	field.placeholder_text = "map name"
	_open_dialog("Save as data/maps/<name>.gd", field, func() -> void:
		var base: String = field.text.strip_edges().to_snake_case().validate_filename()
		if base == "":
			notice = "Type a name to save."
			return
		var target: String = MAP_DIR + base + ".gd"
		if FileAccess.file_exists(target) and target != path:
			if not FileAccess.get_file_as_string(target).contains("const MAP_MAKER"):
				notice = "%s wasn't made by this tool. Pick another name." % target.get_file()
				return
			var label := Label.new()
			label.text = "%s already exists. Replace it?" % target.get_file()
			_open_dialog.call_deferred("Replace map", label, save_to.bind(target))
			return
		save_to(target))
	field.text_submitted.connect(func(_t: String) -> void: _dialog.get_ok_button().pressed.emit())
	field.grab_focus.call_deferred()
	field.select_all.call_deferred()


func save_current() -> void:
	if path == "":
		_ask_save_as()
	else:
		save_to(path)


func save_to(target: String) -> bool:
	var error: Error = data.save(target)
	if error != OK:
		notice = "Couldn't save %s: %s" % [target, error_string(error)]
		return false
	path = target
	dirty = false
	notice = "Saved %s." % target
	_add_recent(target)
	autosave()
	_update_title()
	return true


## The working copy, so closing the window or a crash loses nothing.
func autosave() -> void:
	if data == null:
		return
	data.save(Session.store_dir + "map_maker_autosave.gd")
	var cfg: ConfigFile = _cfg()
	cfg.set_value("last", "path", path)
	cfg.set_value("last", "dirty", dirty)
	cfg.save(Session.store_dir + "map_maker.cfg")
	_autosave_pending = false
	_autosave_t = 0.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		tools.cancel()
		autosave()
		save_settings()
		get_tree().quit()


func _exit_tree() -> void:
	get_tree().auto_accept_quit = true


## Walks the map. `here` starts Neo where the mouse is instead of at his start marker.
func play(here: bool = false) -> void:
	tools.cancel()
	autosave()
	save_settings()
	Session.data = data
	Session.path = path
	Session.dirty = dirty
	Session.undo = _undo
	Session.redo = _redo
	Session.camera_pos = camera.position
	Session.zoom = camera.zoom.x
	Session.play_here = here
	Session.play_from = mouse_world() if here else world_at(ui.canvas_rect().get_center())
	GameState.new_game()
	SceneTransition.last_spawn_id = &""
	var window: Window = get_window()
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	window.content_scale_factor = 1.0
	window.title = "Neo's Quest - walking your map (Esc to go back)"
	get_tree().auto_accept_quit = true
	get_tree().change_scene_to_file.call_deferred(PLAY_SCENE)


# ------------------------------------------------------------------ changing

func push_undo(snap: Dictionary) -> void:
	_undo.append(snap)
	if _undo.size() > 100:
		_undo.pop_front()
	_redo.clear()


func mark_changed() -> void:
	dirty = true
	_autosave_pending = true
	_update_title()
	ui.minimap.refresh()


## Runs one whole edit (`fn` returns true if it changed the map) with a single undo step.
func run_edit(fn: Callable) -> bool:
	var snap: Dictionary = data.snapshot()
	var changed: bool = bool(fn.call())
	if changed:
		push_undo(snap)
		mark_changed()
		refresh_all()
	return changed


func refresh_all() -> void:
	_need_terrain = true
	_need_objects = true
	_need_stamps = true
	_need_check = true
	_faces_dirty = true
	_clamp_selection()


## What the tools call when they change something. kind: "terrain", "objects" or "stamps".
func touched(kind: String) -> void:
	stroke_changed = true
	match kind:
		"terrain":
			_need_terrain = true
			_need_check = true
			_faces_dirty = true
		"objects":
			_need_objects = true
		"stamps":
			_need_stamps = true


func undo() -> void:
	tools.cancel()
	if _undo.is_empty():
		return
	_redo.append(data.snapshot())
	data.restore(_undo.pop_back())
	mark_changed()
	refresh_all()


func redo() -> void:
	tools.cancel()
	if _redo.is_empty():
		return
	_undo.append(data.snapshot())
	data.restore(_redo.pop_back())
	mark_changed()
	refresh_all()


# ----------------------------------------------------------------- selection

func _clamp_selection() -> void:
	var kept: Array[int] = []
	for i: int in sel_objects:
		if i < data.objects.size():
			kept.append(i)
	if kept.size() != sel_objects.size():
		sel_objects = kept
		if ui != null:
			ui.show_inspector(sel_objects, data)


func select_objects(indices: Array) -> void:
	var out: Array[int] = []
	for i: Variant in indices:
		var n: int = int(i)
		if n >= 0 and n < data.objects.size() and not out.has(n):
			out.append(n)
	out.sort()
	sel_objects = out
	if not out.is_empty():
		sel_rect = Rect2i()
	if ui != null:
		ui.show_inspector(sel_objects, data)


func toggle_object_selection(i: int) -> void:
	var next: Array = sel_objects.duplicate()
	if next.has(i):
		next.erase(i)
	else:
		next.append(i)
	select_objects(next)


func set_sel_rect(r: Rect2i) -> void:
	sel_rect = r.intersection(Rect2i(Vector2i.ZERO, data.size())) if r.has_area() else Rect2i()


func clear_selection() -> void:
	sel_rect = Rect2i()
	select_objects([])


func select_all() -> void:
	if mode == Mode.OBJECTS:
		var all: Array = []
		for i: int in data.objects.size():
			all.append(i)
		select_objects(all)
	else:
		select_objects([])
		sel_rect = Rect2i(Vector2i.ZERO, data.size())


## Which layers an edit may touch (the locked ones are left alone).
func layer_opts() -> Dictionary:
	var terrain: bool = not is_locked("terrain")
	return {"terrain": terrain, "features": terrain, "decals": terrain,
			"stamps": not is_locked("tiles"), "objects": not is_locked("objects")}


func delete_selection() -> void:
	var objects_first: bool = mode == Mode.OBJECTS
	if not sel_objects.is_empty() and (objects_first or not sel_rect.has_area()):
		delete_selected_objects()
	elif sel_rect.has_area():
		delete_region()
	else:
		notice = "Nothing is selected."


func delete_selected_objects() -> void:
	if is_locked("objects"):
		notice = "Sprites are locked."
		return
	var doomed: Array[int] = sel_objects.duplicate()
	doomed.sort()
	doomed.reverse()
	run_edit(func() -> bool:
		for i: int in doomed:
			if i < data.objects.size():
				data.objects.remove_at(i)
		return not doomed.is_empty())
	select_objects([])


func delete_region() -> void:
	var area: Rect2i = sel_rect
	run_edit(func() -> bool:
		data.clear_region(area, layer_opts())
		return true)
	notice = "Cleared %d x %d tiles." % [area.size.x, area.size.y]


func duplicate_selection() -> void:
	if sel_objects.is_empty():
		notice = "Select sprites first (Select tool, M)."
		return
	if is_locked("objects"):
		notice = "Sprites are locked."
		return
	var made: Array[int] = []
	run_edit(func() -> bool:
		for i: int in sel_objects.duplicate():
			var o: Dictionary = data.objects[i]
			var e: Dictionary = Catalog.entry(o["id"])
			var shift := Vector2(TILE, 0) if e.get("cell", false) else Vector2(8, 8)
			data.objects.append({"id": o["id"], "pos": (o["pos"] as Vector2) + shift,
					"extra": (o.get("extra", {}) as Dictionary).duplicate(true)})
			made.append(data.objects.size() - 1)
		return not made.is_empty())
	select_objects(made)


func nudge_selection(delta: Vector2) -> void:
	if sel_objects.is_empty() or is_locked("objects"):
		return
	run_edit(func() -> bool:
		for i: int in sel_objects:
			var e: Dictionary = Catalog.entry(data.objects[i]["id"])
			var step: Vector2 = delta * (float(TILE) if e.get("cell", false) else 1.0)
			data.objects[i]["pos"] = (data.objects[i]["pos"] as Vector2) + step
		return true)


func inspector_begin() -> void:
	_inspect_snap = data.snapshot()


func inspector_changed() -> void:
	if not _inspect_snap.is_empty():
		push_undo(_inspect_snap)
		_inspect_snap = {}
	_need_objects = true
	mark_changed()


func stamp_prefab(prefab_path: String) -> void:
	clip.arm_prefab(prefab_path)
	ui.refresh_prefabs()


func delete_current_prefab() -> void:
	if clip.prefab_path != "":
		clip.delete_prefab(clip.prefab_path)
	else:
		notice = "Click a prefab first."


# ----------------------------------------------------------------- features

## The lip under the mouse: any cell of a cliff face snaps up to its edge.
func _snap_to_lip(cell: Vector2i) -> Vector2i:
	if faces.has(cell):
		return faces[cell]["lip"]
	return cell


## What a click would place: {cells, kind, problem}.
func feature_at(cell: Vector2i) -> Dictionary:
	var pick: String = picks[Mode.FEATURES]
	var cells: Array[Vector2i] = []
	if pick.begins_with("B"):
		var kinds: Dictionary = OverworldTerrain.bridge_kinds()
		var block := Vector2i(3, 4) if pick == "BV" else Vector2i(4, 3)
		if not kinds.has(block):
			block = Vector2i(3, 4) if pick == "BV" else Vector2i(5, 2)
		var origin: Vector2i = cell - (block - Vector2i.ONE) / 2
		var why: String = ""
		for dy: int in block.y:
			for dx: int in block.x:
				var c: Vector2i = origin + Vector2i(dx, dy)
				cells.append(c)
				if not data.inside(c):
					why = "the bridge runs off the map"
				for d: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					if data.char_at("features", c + d) not in ["", "."]:
						why = "too close to another feature"
		return {"cells": cells, "kind": "B", "problem": why}
	var kind: String = pick[0]
	var width: int = int(pick.substr(1)) if pick.length() > 1 else 1
	var lip: Vector2i = _snap_to_lip(cell)
	var start: Vector2i = lip - Vector2i((width - 1) / 2, 0)
	for i: int in width:
		cells.append(start + Vector2i(i, 0))
	var problem: String
	if kind == "S" or kind == "W":
		problem = data.run_problem(faces, kind, start, width)
		for c: Vector2i in [start - Vector2i(1, 0), start + Vector2i(width, 0)]:
			if problem == "" and data.char_at("features", c) == kind:
				problem = "leave a gap beside the other one"
	else:
		problem = data.wall_problem(faces, lip)
	var reach: int = 1 if kind == "X" or kind == "G" else 0
	for i: int in range(-reach, width + reach):
		if problem == "" and data.char_at("features", start + Vector2i(i, 0)) not in ["", "."]:
			problem = "there's already a feature here"
	return {"cells": cells, "kind": kind, "problem": problem}


func place_feature(cell: Vector2i) -> bool:
	var f: Dictionary = feature_at(cell)
	if f["problem"] != "":
		notice = String(f["problem"]).capitalize() + "."
		return false
	for c: Vector2i in f["cells"]:
		data.put("features", c, f["kind"])
	if f["kind"] == "W":
		# Water has to come from somewhere: give the fall a stream on top of its cliff.
		var lips: Array[Vector2i] = []
		lips.assign(f["cells"])
		if Auto.add_stream_above(data, lips, 2) > 0:
			notice = "Added a stream above the waterfall."
	touched("terrain")
	return true


## Removes the whole feature under `cell`.
func erase_feature(cell: Vector2i) -> void:
	var target: Vector2i = cell
	if data.char_at("features", target) in ["", "."]:
		target = _snap_to_lip(cell)
	var kind: String = data.char_at("features", target)
	if kind in ["", "."]:
		return
	var cells: Array[Vector2i] = []
	if kind == "B":
		for b: Dictionary in data.bridge_blocks():
			if (b["cells"] as Array).has(target):
				cells.assign(b["cells"])
	else:
		for run: Dictionary in data.runs(kind):
			var from: Vector2i = run["cell"]
			if from.y == target.y and target.x >= from.x and target.x < from.x + int(run["width"]):
				for i: int in run["width"]:
					cells.append(from + Vector2i(i, 0))
		if kind == "X" or kind == "G":
			cells = [target]
	for c: Vector2i in cells:
		data.put("features", c, ".")
	touched("terrain")


# ------------------------------------------------------------------- sprites

## Where the picked sprite would go for a mouse position.
func object_spot(e: Dictionary, at: Vector2, fine: bool) -> Vector2:
	if e.get("cell", false):
		var cell := Vector2((at / TILE).floor()) * TILE
		return cell + (e.get("snap_offset", Vector2(8, 14)) as Vector2)
	var step: float = 1.0 if fine else 4.0
	return at.snappedf(step)


func place_object(id: String, pos: Vector2) -> bool:
	var px := Vector2(data.size() * TILE)
	if Catalog.entry(id).is_empty() or not Rect2(Vector2.ZERO, px + Vector2(1, 1)).has_point(pos):
		return false
	for i: int in range(data.objects.size() - 1, -1, -1):
		var o: Dictionary = data.objects[i]
		if id == "neo_start" and o["id"] == id:
			data.objects.remove_at(i)
		elif o["id"] == id and o["pos"] == pos:
			return false
	data.objects.append({"id": id, "pos": pos, "extra": {}})
	touched("objects")
	note_placed(id)
	return true


## The box a sprite occupies (for picking and for the selection outline).
func object_box(o: Dictionary) -> Rect2:
	var e: Dictionary = Catalog.entry(o["id"])
	var pos: Vector2 = o["pos"]
	if e.is_empty():
		return Rect2(pos - Vector2(8, 16), Vector2(16, 16))
	if String(e.get("kind", "")) == "fence":
		return Rect2((pos / TILE).floor() * TILE, Vector2(TILE, TILE))
	return Catalog.bounds(e, pos)


## The front-most sprite drawn under `at` (-1 = none).
func object_under(at: Vector2) -> int:
	var best: int = -1
	var best_y: float = -INF
	for i: int in data.objects.size():
		var o: Dictionary = data.objects[i]
		var pos: Vector2 = o["pos"]
		if object_box(o).has_point(at) and pos.y >= best_y:
			best = i
			best_y = pos.y
	return best


func erase_objects_in_circle(at: Vector2, radius: float) -> int:
	var count: int = 0
	for i: int in range(data.objects.size() - 1, -1, -1):
		if ((data.objects[i]["pos"] as Vector2) - Vector2(0, 4)).distance_to(at) <= radius:
			data.objects.remove_at(i)
			count += 1
	if count > 0:
		select_objects([])
		touched("objects")
	return count


## Alt+click: take the value under the mouse as the brush.
func eyedrop(at: Vector2) -> void:
	var c: Vector2i = cell_of(at)
	match mode:
		Mode.LAND:
			if data.inside(c):
				select_pick(mode, data.char_at("heights", c))
		Mode.GROUND:
			if data.inside(c):
				select_pick(mode, data.char_at("surfaces", c))
		Mode.DECALS:
			if data.decals.has(c):
				select_pick(mode, data.decals[c])
		Mode.OBJECTS:
			var i: int = object_under(at)
			if i >= 0:
				var id: String = data.objects[i]["id"]
				if not Catalog.entry(id).is_empty():
					picks[mode] = id
					ui.browser.select(id)
		Mode.TILES:
			for layer_index: int in [2, 1, 0]:
				var key := Vector3i(c.x, c.y, layer_index)
				if data.stamps.has(key):
					var st: Dictionary = data.stamps[key]
					select_sheet(st["sheet"])
					ui.picker.region = Rect2i(st["atlas"], Vector2i.ONE)
					tile_region = ui.picker.region
					ui.picker.queue_redraw()
					return


# ------------------------------------------------------------------ actions

## Every menu item and shortcut ends up here, by name.
func run_action(action: String) -> void:
	var head: String = action.get_slice(":", 0)
	var arg: String = action.get_slice(":", 1) if action.contains(":") else ""
	match head:
		"new":
			_ask_new()
		"open":
			_ask_open()
		"save":
			save_current()
		"save_as":
			_ask_save_as()
		"resize":
			_ask_resize()
		"export":
			_ask_export()
		"play":
			play(false)
		"play_here":
			play(true)
		"undo":
			undo()
		"redo":
			redo()
		"cut":
			if clip.copy_selection():
				delete_selection()
		"copy":
			clip.copy_selection()
		"paste":
			clip.begin_paste()
		"delete":
			delete_selection()
		"duplicate":
			duplicate_selection()
		"select_all":
			select_all()
		"deselect":
			clear_selection()
		"transparent":
			clip.transparent = not clip.transparent
			ui.sync_options()
		"prefab_save":
			_ask_prefab()
		"vis":
			set_layer_visible(arg, not bool(layer_visible.get(arg, false)))
		"lock":
			set_layer_locked(arg, not is_locked(arg))
		"art":
			set_art(arg)
		"zoom":
			_set_zoom(float(arg))
			center_view_on(world_at(ui.canvas_rect().get_center()))
		"zoom_selection":
			zoom_selection()
		"fit":
			fit_view()
		"ui":
			set_ui_scale(float(arg))
		"help":
			ui.help.toggle()
		"frame":
			_ask_frame()
		"scatter":
			_ask_scatter()
		"smooth":
			smooth_edges()
		"streams":
			add_streams()
		"clear_area":
			if sel_rect.has_area():
				delete_region()
			else:
				notice = "Select an area first (Select tool, M)."
		"clear_objects":
			run_edit(func() -> bool:
				var had: bool = not data.objects.is_empty()
				data.objects.clear()
				return had)
			select_objects([])
	ui.sync_checks()
	ui.sync_tools()


func set_art(version: String) -> void:
	if version != "v2" and version != "v3":
		return
	OverworldTerrain.art = version
	refresh_all()
	save_settings()
	notice = "Art: %s." % ("new (bright grass, tree forest)" if version == "v3" else "classic")


func set_ui_scale(value: float) -> void:
	ui_scale = clampf(value, 0.75, 2.0)
	var window: Window = get_window()
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	window.content_scale_factor = ui_scale
	save_settings()
	ui.layout.call_deferred()


func zoom_selection() -> void:
	if sel_rect.has_area():
		zoom_to_rect(Rect2(Vector2(sel_rect.position * TILE), Vector2(sel_rect.size * TILE)))
	elif not sel_objects.is_empty():
		var box := Rect2(data.objects[sel_objects[0]]["pos"] as Vector2, Vector2.ZERO)
		for i: int in sel_objects:
			box = box.expand(data.objects[i]["pos"] as Vector2)
		zoom_to_rect(box.grow(48.0))
	else:
		notice = "Nothing is selected."


func smooth_edges() -> void:
	var area: Rect2i = sel_rect if sel_rect.has_area() else Rect2i(Vector2i.ZERO, data.size())
	var count: Array[int] = [0]
	run_edit(func() -> bool:
		count[0] = Auto.smooth(data, area)
		return count[0] > 0)
	var n: int = count[0]
	notice = "Smoothed %d cells." % n if n > 0 else "Nothing to smooth."


## Adds a stream behind every waterfall that has none.
func add_streams() -> void:
	var lips: Array[Vector2i] = []
	for run: Dictionary in data.runs("W"):
		for i: int in int(run["width"]):
			lips.append((run["cell"] as Vector2i) + Vector2i(i, 0))
	var count: Array[int] = [0]
	run_edit(func() -> bool:
		count[0] = Auto.add_stream_above(data, lips, 2)
		return count[0] > 0)
	var n: int = count[0]
	notice = "Painted %d cells of stream." % n if n > 0 else "Every waterfall already has water above it."


func _ask_frame() -> void:
	var box := VBoxContainer.new()
	var kind := OptionButton.new()
	kind.add_item("Forest wall (planted trees)")
	kind.add_item("Cliff wall (level 2)")
	kind.add_item("Water")
	box.add_child(kind)
	var thick := HBoxContainer.new()
	thick.add_child(_label("Thickness (tiles)"))
	var spin := SpinBox.new()
	spin.min_value = 1
	spin.max_value = 12
	spin.value = 3
	thick.add_child(spin)
	box.add_child(thick)
	var irregular := CheckBox.new()
	irregular.text = "Wobbly edge"
	irregular.button_pressed = true
	box.add_child(irregular)
	var sides: Dictionary = {}
	var row := HBoxContainer.new()
	for s: Array in [["n", "North"], ["s", "South"], ["w", "West"], ["e", "East"]]:
		var c := CheckBox.new()
		c.text = s[1]
		c.button_pressed = true
		sides[s[0]] = c
		row.add_child(c)
	box.add_child(row)
	_open_dialog("Frame the map", box, func() -> void:
		var picked: Dictionary = {}
		for key: String in sides:
			picked[key] = (sides[key] as CheckBox).button_pressed
		frame_map(["forest", "cliff", "water"][kind.selected], int(spin.value), picked, irregular.button_pressed))


func frame_map(kind: String, thickness: int, sides: Dictionary, irregular: bool) -> int:
	var count: Array[int] = [0]
	run_edit(func() -> bool:
		count[0] = Auto.frame_map(data, kind, thickness, sides, irregular, rng)
		return count[0] > 0)
	select_objects([])
	var n: int = count[0]
	notice = "Framed the map (%d tiles)." % n
	return n


func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	return l


func _ask_scatter() -> void:
	var ids: PackedStringArray = paint_ids()
	if ids.is_empty():
		notice = "Pick a sprite (or several with Ctrl-click) in Objects mode first."
		return
	var box := VBoxContainer.new()
	box.add_child(_label("Scatter %s over %s" % [
			", ".join(ids) if ids.size() < 4 else "%d sprites" % ids.size(),
			"the selection" if sel_rect.has_area() else "the whole map"]))
	var density := HBoxContainer.new()
	density.add_child(_label("Per 100 tiles"))
	var dspin := SpinBox.new()
	dspin.min_value = 1
	dspin.max_value = 200
	dspin.value = 12
	density.add_child(dspin)
	box.add_child(density)
	var gap := HBoxContainer.new()
	gap.add_child(_label("Closest together (px)"))
	var gspin := SpinBox.new()
	gspin.min_value = 4
	gspin.max_value = 96
	gspin.value = maxf(paint_spacing, 14.0)
	gap.add_child(gspin)
	box.add_child(gap)
	var grass := CheckBox.new()
	grass.text = "Only on plain grass"
	grass.button_pressed = true
	box.add_child(grass)
	_open_dialog("Scatter sprites", box, func() -> void:
		scatter(ids, float(dspin.value), float(gspin.value), grass.button_pressed))


func scatter(ids: PackedStringArray, density: float, spacing: float, grass_only: bool = true) -> int:
	var area: Rect2i = sel_rect if sel_rect.has_area() else Rect2i(Vector2i.ZERO, data.size())
	var count: Array[int] = [0]
	run_edit(func() -> bool:
		count[0] = Auto.scatter(data, ids, area, density, spacing, rng, grass_only)
		return count[0] > 0)
	var n: int = count[0]
	notice = "Scattered %d sprites." % n if n > 0 else "Nowhere suitable to scatter here."
	return n


func _ask_prefab() -> void:
	if not sel_rect.has_area() and sel_objects.is_empty():
		notice = "Select an area (Select tool, M) or some sprites first."
		return
	var field := LineEdit.new()
	field.placeholder_text = "prefab name"
	field.text = "my_prefab"
	_open_dialog("Save the selection as a prefab", field, func() -> void:
		clip.save_prefab(field.text))
	field.text_submitted.connect(func(_t: String) -> void: _dialog.get_ok_button().pressed.emit())
	field.grab_focus.call_deferred()
	field.select_all.call_deferred()


func _ask_export() -> void:
	var box := VBoxContainer.new()
	var row := HBoxContainer.new()
	row.add_child(_label("Size"))
	var size_menu := OptionButton.new()
	size_menu.add_item("1x (one pixel per game pixel)")
	size_menu.add_item("2x")
	row.add_child(size_menu)
	box.add_child(row)
	box.add_child(_label("Saved in docs/previews/."))
	_open_dialog("Export the map as a picture", box, func() -> void:
		export_image(size_menu.selected + 1))


## Renders the whole map to a PNG (docs/previews/<map name>.png unless `file` is given).
func export_image(image_scale: int = 1, file: String = "") -> String:
	var map_px := Vector2i(data.size() * TILE)
	var view := SubViewport.new()
	view.size = map_px * image_scale
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var wrap := Node2D.new()
	wrap.scale = Vector2(image_scale, image_scale)
	view.add_child(wrap)
	Builder.terrain(wrap, data, data.engine_features(), true)
	Builder.stamps(wrap, data, false)
	var objs := Node2D.new()
	objs.y_sort_enabled = true
	wrap.add_child(objs)
	Builder.pictures(objs, data)
	add_child(view)
	for _i: int in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = view.get_texture().get_image()
	view.queue_free()
	var target: String = file
	if target == "":
		var base: String = path.get_file().get_basename() if path != "" else "map"
		target = "res://docs/previews/%s%s.png" % [base, "" if image_scale == 1 else "_%dx" % image_scale]
	DirAccess.make_dir_recursive_absolute(target.get_base_dir())
	var error: Error = img.save_png(target)
	notice = "Saved the picture %s." % target if error == OK else "Couldn't save the picture."
	return target if error == OK else ""


# ------------------------------------------------------------------ input

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_mouse = event.position
		_mouse_button(event)
	elif event is InputEventMouseMotion:
		_mouse = event.position
		if _panning:
			camera.position -= event.relative / camera.zoom.x
	elif event is InputEventKey and event.pressed:
		_key(event)


## A stroke keeps following the mouse (and ends with the button) even over the panels.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse = event.position
		if tools != null and tools.active():
			tools.drag(world_at(event.position), _mods(event))
	elif event is InputEventMouseButton and not event.pressed:
		if _panning and event.button_index in [MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_LEFT]:
			_panning = false
		if tools != null and tools.active() and event.button_index == tools.button:
			tools.release()
			if not sel_objects.is_empty():
				ui.inspector.refresh()


static func _mods(event: InputEvent) -> Dictionary:
	return {"shift": event.shift_pressed, "ctrl": event.ctrl_pressed, "alt": event.alt_pressed}


func _mouse_button(event: InputEventMouseButton) -> void:
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			if event.pressed:
				_zoom_step(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1, event.position)
		MOUSE_BUTTON_MIDDLE:
			_panning = event.pressed
		MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
			if not event.pressed:
				return
			if event.button_index == MOUSE_BUTTON_LEFT and Input.is_physical_key_pressed(KEY_SPACE):
				_panning = true
			elif event.alt_pressed:
				eyedrop(world_at(event.position))
			elif not tools.active():
				var focus: Control = get_viewport().gui_get_focus_owner()
				if focus != null:
					focus.release_focus()
				tools.press(event.button_index, world_at(event.position), _mods(event))


func _key(event: InputEventKey) -> void:
	var code: Key = event.keycode
	if event.ctrl_pressed or event.meta_pressed:
		match code:
			KEY_S:
				run_action("save_as" if event.shift_pressed else "save")
			KEY_Z:
				run_action("redo" if event.shift_pressed else "undo")
			KEY_Y:
				run_action("redo")
			KEY_C:
				run_action("copy")
			KEY_X:
				run_action("cut")
			KEY_V:
				run_action("paste")
			KEY_D:
				run_action("duplicate")
			KEY_A:
				run_action("select_all")
			KEY_N:
				run_action("new")
			KEY_O:
				run_action("open")
			KEY_P:
				if event.shift_pressed:
					run_action("prefab_save")
			KEY_F:
				if mode != Mode.OBJECTS:
					select_mode(Mode.OBJECTS)
				ui.browser.focus_search()
			KEY_LEFT:
				nudge_selection(Vector2(-4 if event.shift_pressed else -1, 0))
			KEY_RIGHT:
				nudge_selection(Vector2(4 if event.shift_pressed else 1, 0))
			KEY_UP:
				nudge_selection(Vector2(0, -4 if event.shift_pressed else -1))
			KEY_DOWN:
				nudge_selection(Vector2(0, 4 if event.shift_pressed else 1))
		return
	match code:
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7:
			select_mode(code - KEY_1)
		KEY_B, KEY_L, KEY_R, KEY_E, KEY_F, KEY_X, KEY_M, KEY_P, KEY_T:
			for t: int in Consts.TOOL_KEYS:
				if Consts.TOOL_KEYS[t] == code:
					select_tool(t)
		KEY_G:
			run_action("vis:grid")
		KEY_K:
			run_action("vis:screens")
		KEY_H:
			run_action("vis:heights")
		KEY_TAB:
			run_action("vis:panels")
		KEY_BRACKETLEFT:
			set_brush(brush - 1)
		KEY_BRACKETRIGHT:
			set_brush(brush + 1)
		KEY_HOME:
			fit_view()
		KEY_F1:
			run_action("help")
		KEY_F5:
			run_action("play")
		KEY_F6:
			run_action("play_here")
		KEY_DELETE, KEY_BACKSPACE:
			delete_selection()
		KEY_ESCAPE:
			_escape()


func _escape() -> void:
	if clip.armed:
		clip.cancel()
	elif tools.active():
		tools.cancel()
	elif sel_rect.has_area() or not sel_objects.is_empty():
		clear_selection()


# ----------------------------------------------------------------- frame

func _process(delta: float) -> void:
	if data == null:
		return
	_pan_with_keys(delta)
	_build_wait -= delta
	if _need_terrain and (not tools.active() or _build_wait <= 0.0):
		rebuild_terrain()
	if _need_stamps:
		rebuild_stamps()
	if _need_objects:
		rebuild_objects()
	if _need_check and not tools.active():
		problems = data.engine_features()["problems"]
		warnings = data.shape_warnings()
		_need_check = false
	_autosave_t += delta
	if _autosave_pending and not tools.active() and _autosave_t >= Consts.AUTOSAVE_EVERY:
		autosave()
	_update_ghost()
	_update_view_rect()
	_update_status()


func _pan_with_keys(delta: float) -> void:
	if get_viewport().gui_get_focus_owner() != null or Input.is_key_pressed(KEY_CTRL) \
			or not get_window().has_focus():
		return
	var move := Vector2.ZERO
	for pair: Array in [[KEY_A, Vector2.LEFT], [KEY_LEFT, Vector2.LEFT], [KEY_D, Vector2.RIGHT],
			[KEY_RIGHT, Vector2.RIGHT], [KEY_W, Vector2.UP], [KEY_UP, Vector2.UP],
			[KEY_S, Vector2.DOWN], [KEY_DOWN, Vector2.DOWN]]:
		if Input.is_physical_key_pressed(pair[0]):
			move += pair[1]
	camera.position += move.limit_length(1.0) * 600.0 * delta / camera.zoom.x


static func _clear(node: Node) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


func rebuild_terrain() -> void:
	var start: int = Time.get_ticks_usec()
	_clear(_terrain_root)
	Builder.terrain(_terrain_root, data, data.engine_features(), true)
	last_build_ms = (Time.get_ticks_usec() - start) / 1000.0
	# Big maps rebuild a few times a second while painting, not every frame.
	_build_wait = last_build_ms / 1000.0 * 3.0
	_need_terrain = false
	_apply_layers()


func rebuild_stamps() -> void:
	_clear(_stamp_root)
	Builder.stamps(_stamp_root, data, false)
	_need_stamps = false


func rebuild_objects() -> void:
	_clear(_object_root)
	Builder.pictures(_object_root, data)
	_need_objects = false


func _update_ghost() -> void:
	_ghost.visible = false
	if tools.active() or clip.armed or not canvas_hovered():
		if clip.armed:
			clip.update_ghost(world_at(_mouse))
		return
	var at: Vector2 = world_at(_mouse)
	if mode == Mode.OBJECTS and tool == Tool.PENCIL:
		var e: Dictionary = Catalog.entry(picks[mode])
		if e.is_empty():
			return
		_ghost.texture = load(e["sheet"])
		_ghost.region_enabled = true
		_ghost.region_rect = e["region"]
		_ghost.offset = -(e["pivot"] as Vector2)
		_ghost.position = object_spot(e, at, Input.is_key_pressed(KEY_SHIFT))
		_ghost.visible = true
	elif mode == Mode.TILES and tile_sheet != "" and tool in [Tool.PENCIL, Tool.LINE]:
		_ghost.texture = load(tile_sheet)
		_ghost.region_enabled = true
		_ghost.region_rect = Rect2(tile_region.position * TILE, tile_region.size * TILE)
		_ghost.offset = Vector2.ZERO
		_ghost.position = Vector2(cell_of(at) * TILE)
		_ghost.visible = true


func _update_view_rect() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size / camera.zoom.x
	var rect := Rect2(camera.position - view / 2.0, view)
	if rect != _view_sent:
		_view_sent = rect
		ui.minimap.set_view(rect)


func _update_status() -> void:
	var at: Vector2 = world_at(_mouse)
	var c: Vector2i = cell_of(at)
	var line: String = "tile %d, %d    px %d, %d    zoom %sx" % [c.x, c.y, int(at.x), int(at.y), camera.zoom.x]
	if data.inside(c):
		var h: String = data.char_at("heights", c)
		line += "    " + ("forest" if h == "T" else ("cliff face" if faces.has(c) else "level " + h))
	if sel_rect.has_area():
		line += "    selected %d x %d tiles" % [sel_rect.size.x, sel_rect.size.y]
	elif not sel_objects.is_empty():
		line += "    %d sprites selected" % sel_objects.size()
	line += "    |    %d can't be built, %d warnings" % [problems.size(), warnings.size()]
	var second: String = Consts.hint_for(mode, tool)
	if clip.armed:
		second = "Stamping: click to place, Esc or right-click to finish."
	for list: Array in [problems, warnings]:
		for item: Dictionary in list:
			if (item["rect"] as Rect2i).has_point(c) and (list == problems or bool(layer_visible["warnings"])):
				second = item["text"]
	if mode == Mode.FEATURES and data.inside(c):
		var f: Dictionary = feature_at(c)
		if f["problem"] != "" and data.char_at("features", _snap_to_lip(c)) == ".":
			second = "Can't place here: %s." % f["problem"]
	if notice != "":
		second = notice
	ui.set_status(line, second)
