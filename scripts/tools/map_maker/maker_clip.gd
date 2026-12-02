extends RefCounted
## The clipboard and the prefab library. A clip is a small map (MapData): a copied area of
## tiles with the sprites standing on it, or just a handful of sprites. Pasting arms a ghost
## that follows the mouse; each click stamps it. A prefab is a clip saved under data/maps/prefabs.

const Consts := preload("res://scripts/tools/map_maker/maker_consts.gd")
const MapData := preload("res://scripts/tools/map_maker/map_data.gd")
const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const Builder := preload("res://scripts/tools/map_maker/map_builder.gd")
const TILE: int = 16

var m                                      # the controller
var clip: RefCounted = null                # a MapData
## "region" (tiles and what stands on them), "objects" (sprites only) or "prefab".
var kind: String = ""
var transparent: bool = true
var prefab_path: String = ""
var armed: bool = false
var _ghost: Node2D = null
var _prefab_cache: Dictionary = {}


func _init(controller: Node) -> void:
	m = controller


func has_clip() -> bool:
	return clip != null


# ------------------------------------------------------------------ copy

## Copies the selection: the tile selection (with the sprites on it), or the selected sprites.
## In Objects mode the sprites win; elsewhere the tiles do.
func copy_selection() -> bool:
	var objects_first: bool = m.mode == Consts.Mode.OBJECTS
	if objects_first and not m.sel_objects.is_empty():
		return _copy_objects()
	if m.sel_rect.has_area():
		return _copy_region()
	if not m.sel_objects.is_empty():
		return _copy_objects()
	m.notice = "Nothing is selected. Use the Select tool (M) first."
	return false


func _copy_region() -> bool:
	clip = m.data.crop(m.sel_rect)
	kind = "region"
	prefab_path = ""
	m.notice = "Copied %d x %d tiles." % [m.sel_rect.size.x, m.sel_rect.size.y]
	return true


func _copy_objects() -> bool:
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	for i: int in m.sel_objects:
		var p: Vector2 = m.data.objects[i]["pos"]
		low = low.min(p)
		high = high.max(p)
	var origin := Vector2i((low - Vector2(0, 1)) / float(TILE)).max(Vector2i.ZERO)
	var far := Vector2i((high - Vector2(0, 1)) / float(TILE)).max(origin)
	var out: RefCounted = MapData.blank(far.x - origin.x + 1, far.y - origin.y + 1)
	var shift := Vector2(origin * TILE)
	for i: int in m.sel_objects:
		var o: Dictionary = m.data.objects[i]
		out.objects.append({"id": o["id"], "pos": (o["pos"] as Vector2) - shift,
				"extra": (o.get("extra", {}) as Dictionary).duplicate(true)})
	clip = out
	kind = "objects"
	prefab_path = ""
	m.notice = "Copied %d sprites." % m.sel_objects.size()
	return true


# ----------------------------------------------------------------- paste

## Arms the paste ghost with the current clip.
func begin_paste() -> bool:
	if clip == null:
		m.notice = "The clipboard is empty. Select something and press Ctrl+C."
		return false
	armed = true
	_build_ghost()
	m.on_paste_state()
	return true


func cancel() -> void:
	if not armed:
		return
	armed = false
	_free_ghost()
	m.on_paste_state()


func _free_ghost() -> void:
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.queue_free()
	_ghost = null


func _build_ghost() -> void:
	_free_ghost()
	var g := Node2D.new()
	g.name = "PasteGhost"
	g.modulate = Color(1, 1, 1, 0.72)
	g.z_index = 60
	if kind != "objects":
		Builder.terrain(g, clip, clip.engine_features(), true)
		Builder.stamps(g, clip, false)
	var objs := Node2D.new()
	objs.y_sort_enabled = true
	g.add_child(objs)
	Builder.pictures(objs, clip)
	m.world.add_child(g)
	_ghost = g


## Where the clip's top-left lands (px) when the mouse is at `at`: centred on the mouse and
## snapped to tiles (4 px for sprite-only clips without grid-bound pieces).
func origin_px(at: Vector2) -> Vector2:
	var size_px := Vector2(clip.size() * TILE)
	var top_left: Vector2 = at - size_px / 2.0
	if kind == "objects" and not _has_cell_objects():
		return top_left.snappedf(4.0)
	return (top_left / float(TILE)).round() * float(TILE)


func _has_cell_objects() -> bool:
	for o: Dictionary in clip.objects:
		if Catalog.entry(o["id"]).get("cell", false):
			return true
	return false


func update_ghost(at: Vector2) -> void:
	if _ghost == null or not is_instance_valid(_ghost) or clip == null:
		return
	_ghost.position = origin_px(at)


## Stamps the clip with its top-left at the ghost; stays armed so you can stamp again.
func commit(at: Vector2) -> bool:
	if clip == null:
		return false
	var origin: Vector2 = origin_px(at)
	var tile_origin := Vector2i((origin / float(TILE)).round())
	var count: int = clip.objects.size()
	var opts: Dictionary = m.layer_opts()
	opts["transparent"] = transparent
	if kind == "objects":
		opts["terrain"] = false
		opts["features"] = false
		opts["decals"] = false
		opts["stamps"] = false
	var done: Array[bool] = [false]
	m.run_edit(func() -> bool:
		var before: int = m.data.objects.size()
		var shift: Vector2 = origin - Vector2(tile_origin * TILE)
		var covered: Rect2i = m.data.paste(clip, tile_origin, opts)
		if shift != Vector2.ZERO and opts.get("objects", true):
			for i: int in range(before, m.data.objects.size()):
				m.data.objects[i]["pos"] = (m.data.objects[i]["pos"] as Vector2) + shift
		if opts.get("objects", true) and count > 0:
			var picked: Array[int] = []
			for i: int in range(before, m.data.objects.size()):
				picked.append(i)
			m.select_objects(picked)
		if kind != "objects":
			m.sel_rect = covered
		done[0] = true
		return true)
	m.notice = "Pasted."
	return done[0]


# --------------------------------------------------------------- prefabs

## [{path, name, size: Vector2i}] for every prefab file.
func list_prefabs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not DirAccess.dir_exists_absolute(Consts.PREFAB_DIR):
		return out
	var files: PackedStringArray = DirAccess.get_files_at(Consts.PREFAB_DIR)
	files.sort()
	for file: String in files:
		if not file.ends_with(".gd"):
			continue
		var path: String = Consts.PREFAB_DIR + file
		var stamp: int = FileAccess.get_modified_time(path)
		var cached: Dictionary = _prefab_cache.get(path, {})
		if cached.get("stamp", -1) != stamp:
			var map: RefCounted = MapData.load_file(path)
			cached = {"stamp": stamp, "size": map.size() if map != null else Vector2i.ZERO}
			_prefab_cache[path] = cached
		if cached["size"] != Vector2i.ZERO:
			out.append({"path": path, "name": file.get_basename(), "size": cached["size"]})
	return out


## Saves the selection as data/maps/prefabs/<name>.gd.
func save_prefab(prefab_name: String) -> bool:
	var base: String = prefab_name.strip_edges().to_snake_case().validate_filename()
	if base == "":
		m.notice = "Type a name for the prefab."
		return false
	if not copy_selection():
		return false
	var target: String = Consts.PREFAB_DIR + base + ".gd"
	var error: Error = clip.save(target)
	if error != OK:
		m.notice = "Couldn't save the prefab: %s" % error_string(error)
		return false
	_prefab_cache.erase(target)
	kind = "prefab"
	prefab_path = target
	m.notice = "Saved prefab %s." % base
	m.on_prefabs_changed()
	return true


func arm_prefab(path: String) -> bool:
	var map: RefCounted = MapData.load_file(path)
	if map == null:
		m.notice = "Couldn't read %s." % path.get_file()
		return false
	clip = map
	kind = "prefab"
	prefab_path = path
	return begin_paste()


func delete_prefab(path: String) -> bool:
	if not path.begins_with(Consts.PREFAB_DIR) or not FileAccess.file_exists(path):
		return false
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".uid")
	_prefab_cache.erase(path)
	if prefab_path == path:
		cancel()
	m.notice = "Deleted prefab %s." % path.get_file().get_basename()
	m.on_prefabs_changed()
	return true
