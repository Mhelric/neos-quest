extends SceneTree
## The map maker's widgets (docs/map_maker_v2_contract.md): the sprite browser, the minimap, the
## inspector and the help overlay, driven with real injected mouse and key events.
## Preferences go to user://map_widgets_test/, never to the real ones. Screenshots:
## tests/shots/widgets_*.png.

const OUT: String = "res://tests/shots/"
const STORE: String = "user://map_widgets_test/"
const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const Session := preload("res://scripts/tools/map_maker/map_session.gd")
const SpriteBrowser := preload("res://scripts/tools/map_maker/sprite_browser.gd")
const Minimap := preload("res://scripts/tools/map_maker/minimap.gd")
const Inspector := preload("res://scripts/tools/map_maker/inspector.gd")
const HelpOverlay := preload("res://scripts/tools/map_maker/help_overlay.gd")

var passed: int = 0
var failed: int = 0
var host: Control
var MapData: GDScript


## A stand-in with the same surface as MapData, used only if the real one can't load right now.
class FakeMap extends RefCounted:
	var heights := PackedStringArray()
	var surfaces := PackedStringArray()
	var features := PackedStringArray()
	var stamps: Dictionary = {}
	var objects: Array[Dictionary] = []
	func size() -> Vector2i:
		return Vector2i(heights[0].length(), heights.size())
	func find_faces() -> Dictionary:
		return {}


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("PASS ", label)
	else:
		failed += 1
		print("FAIL ", label)


func frames(n: int) -> void:
	for i: int in n:
		await process_frame


func mouse(at: Vector2, button: int, pressed: bool, ctrl: bool = false, shift: bool = false) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = at
	e.global_position = at
	e.ctrl_pressed = ctrl
	e.shift_pressed = shift
	Input.parse_input_event(e)
	await frames(2)


func move(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	Input.parse_input_event(e)
	await frames(2)


func click(at: Vector2, button: int = MOUSE_BUTTON_LEFT, ctrl: bool = false, shift: bool = false) -> void:
	await move(at)
	await mouse(at, button, true, ctrl, shift)
	await mouse(at, button, false, ctrl, shift)


func wheel(at: Vector2, up: bool, ctrl: bool) -> void:
	await move(at)
	await mouse(at, MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN, true, ctrl)
	await mouse(at, MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN, false, ctrl)


func key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		Input.parse_input_event(e)
		await frames(2)


func shot(shot_name: String) -> void:
	await frames(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "widgets_" + shot_name + ".png")


func new_map(w: int, h: int) -> RefCounted:
	if MapData != null:
		return MapData.blank(w, h)
	var m := FakeMap.new()
	for y: int in h:
		m.heights.append("0".repeat(w))
		m.surfaces.append(".".repeat(w))
		m.features.append(".".repeat(w))
	return m


func put(m: RefCounted, grid_name: String, c: Vector2i, ch: String) -> void:
	var rows: PackedStringArray = m.get(grid_name)
	rows[c.y] = rows[c.y].substr(0, c.x) + ch + rows[c.y].substr(c.x + 1)
	m.set(grid_name, rows)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(STORE)
	for file: String in DirAccess.get_files_at(STORE):
		DirAccess.remove_absolute(STORE + file)
	Session.store_dir = STORE
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1400, 900)
	await frames(3)
	var real = load("res://scripts/tools/map_maker/map_data.gd")
	MapData = real if real is GDScript and real.can_instantiate() else null
	print("using ", "the real MapData" if MapData != null else "a fake map (MapData didn't load)")

	var back := ColorRect.new()
	back.color = Color("#15131c")
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(back)
	host = Control.new()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(host)

	await _browser_checks()
	await _minimap_checks()
	await _inspector_checks()
	await _help_checks()

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)


# ============================================================== sprite browser

func _browser_checks() -> void:
	var catalog_size: int = Catalog.entries().size()
	check(catalog_size > 20, "the catalog has sprites to show (%d)" % catalog_size)
	var panel := PanelContainer.new()
	panel.position = Vector2(10, 10)
	panel.size = Vector2(340, 880)
	panel.add_theme_stylebox_override("panel", SpriteBrowser.Style.box(SpriteBrowser.Style.PANEL, 0, Color(0, 0, 0, 0), 0, 6))
	host.add_child(panel)
	var browser = SpriteBrowser.new()
	panel.add_child(browser)
	await frames(6)

	var all_ids: Array[String] = browser.visible_ids()
	check(all_ids.size() == catalog_size, "the browser lists every catalog entry (%d)" % all_ids.size())
	check(browser.thumb_size == 96, "thumbnails start at 96 px")
	await shot("browser_default")

	# ---- integer scaling
	var fit: Callable = SpriteBrowser._Grid.fit_scale
	var box := Vector2(88, 88)
	check(fit.call(Vector2(16, 16), box) == 5.0 and fit.call(Vector2(32, 40), box) == 2.0,
			"small sprites scale up by whole numbers")
	check(fit.call(Vector2(144, 116), box) == 0.5 and fit.call(Vector2(8, 8), box) == 8.0,
			"big ones shrink by whole divisors, tiny ones stop at 8x")
	check(fit.call(Vector2(32, 32), Vector2(300, 88)) == 2.0, "a wide box is limited by its short side")

	# ---- clicking
	var picks: Array[String] = []
	var multis: Array = []
	browser.picked.connect(func(id: String) -> void: picks.append(id))
	browser.multi_picked.connect(func(ids: PackedStringArray) -> void: multis.append(ids.duplicate()))
	var first: String = all_ids[0]
	await click(browser.card_center(first))
	check(picks == [first] and browser.selected_id == first, "a click picks the sprite (%s)" % first)
	var second: String = all_ids[1]
	await click(browser.card_center(second), MOUSE_BUTTON_LEFT, true)
	check(multis.size() == 1 and multis[0] == PackedStringArray([first, second]),
			"Ctrl-click starts a brush set with the current pick and the new one")
	check(picks.size() == 1, "...without a plain pick signal")
	var fourth: String = all_ids[3]
	await click(browser.card_center(fourth), MOUSE_BUTTON_LEFT, false, true)
	check(multis.size() == 2 and multis[1] == PackedStringArray([second, all_ids[2], fourth]),
			"Shift-click selects the range from the last click (%s)" % [multis[1]])
	await click(browser.card_center(second), MOUSE_BUTTON_LEFT, true)
	check(browser.multi_ids() == PackedStringArray([all_ids[2], fourth]), "Ctrl-click again takes a sprite out of the set (%s)" % [browser.multi_ids()])
	await shot("browser_multi")
	browser.clear_multi()
	check(browser.multi_ids().is_empty() and (multis.back() as PackedStringArray).is_empty(), "Clear set empties it and says so")
	await click(browser.card_center(first))

	# ---- search
	browser.set_search("tree")
	await frames(2)
	var found: Array[String] = browser.visible_ids()
	var all_match: bool = not found.is_empty()
	for id: String in found:
		var e: Dictionary = Catalog.entry(id)
		var hay: String = (id + String(e["label"]) + String(e["group"]) + " ".join(e.get("tags", PackedStringArray()))).to_lower()
		all_match = all_match and hay.contains("tree")
	check(all_match, "search 'tree' finds only matching sprites (%d)" % found.size())
	browser.set_search("zzzz-nothing-matches")
	check(browser.visible_ids().is_empty(), "a search with no match shows nothing")
	await shot("browser_empty")
	browser.set_search("")
	check(browser.visible_ids().size() == catalog_size, "clearing the search brings everything back")

	# ---- groups
	var groups: Array[String] = Catalog.groups()
	check(groups.size() >= 2, "the catalog has groups (%d)" % groups.size())
	browser.set_group(groups[0])
	var in_group: bool = not browser.visible_ids().is_empty()
	for id: String in browser.visible_ids():
		in_group = in_group and Catalog.entry(id)["group"] == groups[0]
	check(in_group, "the group filter keeps only '%s'" % groups[0])
	browser._step_group(1)
	check(browser.get_group() == groups[1], "the > stepper moves to the next group")
	browser._step_group(-1)
	browser._step_group(-1)
	check(browser.get_group() == "", "the < stepper wraps back to All groups")
	browser.set_group("")

	# ---- favorites
	var star: Vector2 = browser.card_center(first) + Vector2(browser.thumb_size / 2.0 - 4, -browser.thumb_size / 2.0 - 8)
	await click(star)
	check(browser.is_favorite(first) and picks.size() == 2, "clicking the star favorites without picking (%s)" % [browser.favorites])
	await click(browser.card_center(second), MOUSE_BUTTON_RIGHT)
	check(browser.is_favorite(second), "right-click favorites too")
	browser.set_view("fav")
	check(browser.visible_ids() == [first, second], "the Favorites view lists them in order")
	await shot("browser_favorites")
	await click(browser.card_center(second), MOUSE_BUTTON_RIGHT)
	check(not browser.is_favorite(second) and browser.visible_ids() == [first], "right-click again removes it")
	var again = SpriteBrowser.new()
	var probe := PanelContainer.new()
	probe.add_child(again)
	host.add_child(probe)
	await frames(3)
	check(again.is_favorite(first) and not again.is_favorite(second), "favorites are remembered by a fresh browser")
	probe.queue_free()
	browser.set_view("all")

	# ---- recent
	for i: int in 14:
		browser.add_recent(all_ids[i])
	browser.add_recent(all_ids[3])
	check(browser.recent.size() == 12 and browser.recent[0] == all_ids[3] and browser.recent.count(all_ids[3]) == 1,
			"Recent keeps 12, newest first, no repeats")
	browser.set_view("recent")
	check(browser.visible_ids().size() == 12 and browser.visible_ids()[0] == all_ids[3], "the Recent view shows them")
	browser.set_view("all")

	# ---- size
	var before: Rect2 = browser._grid.rect_of(first)
	browser.set_thumb_size(128)
	await frames(2)
	check(browser.thumb_size == 128 and browser._grid.rect_of(first).size.y > before.size.y, "a bigger size makes bigger cards")
	browser.set_thumb_size(4)
	check(browser.thumb_size == 48, "the size never goes under 48")
	browser.set_thumb_size(999)
	check(browser.thumb_size == 160, "or over 160")
	browser.set_thumb_size(96)
	await wheel(browser.card_center(first), true, true)
	check(browser.thumb_size == 104, "Ctrl + wheel changes the size by one step (%d)" % browser.thumb_size)
	var cfg := ConfigFile.new()
	check(cfg.load(STORE + "map_maker_ui.cfg") == OK and int(cfg.get_value("browser", "thumb", 0)) == 104, "the size is saved")
	browser.set_thumb_size(160)
	await frames(2)
	await shot("browser_160")
	browser.set_thumb_size(96)

	# ---- select() from the editor
	browser.set_group(groups[0])
	var elsewhere: String = ""
	for id: String in Catalog.entries():
		if Catalog.entry(id)["group"] != groups[0]:
			elsewhere = id
			break
	browser.select(elsewhere)
	check(browser.selected_id == elsewhere and browser.visible_ids().has(elsewhere) and browser.get_group() == "",
			"select() of a hidden sprite resets the filters so it shows")
	check(picks.size() == 2, "...and never emits picked")
	browser.set_group("")

	# ---- the preview follows the mouse
	browser.select(first)
	await frames(2)
	var hover_target: String = all_ids[5]
	await move(browser.card_center(hover_target))
	check(browser._name.text == String(Catalog.entry(hover_target)["label"]), "hovering a sprite shows it big in the preview")
	await move(Vector2(1300, 600))
	await frames(2)
	check(browser._name.text == String(Catalog.entry(first)["label"]), "moving away shows the pick again")

	# ---- Enter in the search box picks the first match
	browser.set_search("tree")
	var picks_before: int = picks.size()
	browser._search.text_submitted.emit("tree")
	check(picks.size() == picks_before + 1 and picks.back() == browser.visible_ids()[0], "Enter in the search picks the first match (%s)" % picks.back())
	browser.set_search("")

	# ---- collapsing groups
	var g0: String = groups[0]
	var total: int = browser.visible_ids().size()
	var group_size: int = Catalog.ids_in(g0).size()
	var header_at: Vector2 = browser._grid.get_global_transform() * browser._grid.header_rect(g0).get_center()
	await click(header_at)
	check(browser.collapsed_groups() == PackedStringArray([g0]) and browser.visible_ids().size() == total - group_size,
			"clicking a group header folds it (%d fewer sprites)" % group_size)
	cfg = ConfigFile.new()
	cfg.load(STORE + "map_maker_ui.cfg")
	check(PackedStringArray(cfg.get_value("browser", "collapsed", PackedStringArray())) == PackedStringArray([g0]), "folded groups are remembered")
	await shot("browser_folded")
	await click(header_at)
	check(browser.collapsed_groups().is_empty() and browser.visible_ids().size() == total, "clicking again unfolds it")
	await click(header_at, MOUSE_BUTTON_LEFT, true)
	check(browser.visible_ids().is_empty() and browser.collapsed_groups().size() == groups.size(), "Ctrl-click on a header folds every group")
	await click(header_at, MOUSE_BUTTON_LEFT, true)
	check(browser.collapsed_groups().is_empty() and browser.visible_ids().size() == total, "and again unfolds them all")
	browser._on_header_clicked(g0, false)
	browser.select(Catalog.ids_in(g0)[0])
	check(browser.collapsed_groups().is_empty(), "select() unfolds a folded group")

	# ---- empty states say what to do
	var kept: PackedStringArray = browser.favorites
	browser.favorites = PackedStringArray()
	browser.set_view("fav")
	check(browser._grid.empty_text.contains("No favorites yet"), "an empty Favorites view explains how to add one")
	browser.favorites = kept
	browser.set_view("recent")
	browser.recent = PackedStringArray()
	browser.refresh()
	check(browser._grid.empty_text.contains("place"), "an empty Recent view explains itself")
	browser.set_view("all")
	browser.set_search("qqqq")
	check(browser._grid.empty_text.contains("Nothing matches \"qqqq\""), "a search with no match says so")
	browser.set_search("")

	# ---- speed with a big catalog: 840 entries over 42 groups
	var base: Array = Catalog.entries().keys().slice(0, 20)
	var made: Array[String] = []
	for n: int in 840:
		var src: Dictionary = (Catalog.entries()[base[n % base.size()]] as Dictionary).duplicate(true)
		var id: String = "zz_stress_%03d" % n
		src["id"] = id
		src["label"] = "Stress sprite %d" % n
		src["group"] = "Stress %02d" % (n % 42)
		Catalog._entries[id] = src
		made.append(id)
	browser.set_search("")
	browser.set_group("")
	browser.refresh()
	check(browser.visible_ids().size() == catalog_size + 840, "840 extra sprites list (%d)" % browser.visible_ids().size())
	check(browser.rebuild_ms < 100.0, "a full refresh with %d sprites takes %.1f ms" % [browser.visible_ids().size(), browser.rebuild_ms])
	browser.set_search("stress sprite 41")
	check(browser.rebuild_ms < 100.0 and not browser.visible_ids().is_empty(), "a search over them takes %.1f ms" % browser.rebuild_ms)
	var t0: int = Time.get_ticks_usec()
	browser._step_group(1)
	check((Time.get_ticks_usec() - t0) / 1000.0 < 100.0, "stepping groups stays quick")
	browser.set_search("")
	browser.set_group("Stress 07")
	await frames(2)
	await shot("browser_stress")
	for id: String in made:
		Catalog._entries.erase(id)
	browser.set_group("")
	browser.refresh()
	check(browser.visible_ids().size() == catalog_size, "removing them restores the list")

	# ---- the preview names what is picked
	browser.select(first)
	await frames(2)
	check(browser._name.text == String(Catalog.entry(first)["label"]), "the preview names the pick")
	browser.get_parent().queue_free()
	await frames(2)


# ===================================================================== minimap

func _minimap_checks() -> void:
	var map: RefCounted = new_map(40, 24)
	for y: int in range(4, 10):
		for x: int in range(5, 14):
			put(map, "surfaces", Vector2i(x, y), "~")
	for y: int in range(14, 22):
		for x: int in range(26, 38):
			put(map, "heights", Vector2i(x, y), "T")
	for x: int in range(2, 12):
		put(map, "surfaces", Vector2i(x, 18), "d")
	map.objects.append({"id": "neo_start", "pos": Vector2(60, 330), "extra": {}})
	map.objects.append({"id": "tree_oak", "pos": Vector2(300, 100), "extra": {}})
	var mini = Minimap.new()
	mini.position = Vector2(370, 20)
	mini.size = Vector2(420, 280)
	host.add_child(mini)
	await frames(3)
	check(mini.map_rect().size.x > 0.0, "an empty minimap still has a rectangle")
	mini.set_data(map)
	mini.set_view(Rect2(80, 60, 320, 180))
	await frames(3)
	var r: Rect2 = mini.map_rect()
	var ratio: float = r.size.x / r.size.y
	check(absf(ratio - 40.0 / 24.0) < 0.05, "the map keeps its shape (%.2f)" % ratio)
	check(r.position.x >= 0.0 and r.end.x <= mini.size.x and r.position.y >= 0.0 and r.end.y <= mini.size.y,
			"and fits inside the widget")
	var centre_world: Vector2 = mini.widget_to_world(r.get_center())
	check(centre_world.distance_to(Vector2(40 * 16, 24 * 16) / 2.0) < 6.0, "the middle of the picture is the middle of the map")
	var probe := Vector2(123, 77)
	check(mini.widget_to_world(mini.world_to_widget(probe)).distance_to(probe) < 0.01, "world and widget positions convert both ways")
	check(mini.widget_to_world(Vector2(-50, -50)) == Vector2.ZERO, "outside the map clamps to its corner")
	var img: Image = mini._tex.get_image()
	check(img.get_size() == Vector2i(40, 24), "one pixel per tile")
	check(img.get_pixel(8, 6).b > img.get_pixel(8, 6).r, "water is blue")
	check(img.get_pixel(30, 18).g < 0.5 and img.get_pixel(30, 18).g > img.get_pixel(30, 18).r, "forest is dark green")
	check(img.get_pixel(5, 18).r > 0.7, "dirt is tan")
	check(img.get_pixel(20, 3).g > 0.7, "grass is bright green")
	await shot("minimap")

	# ---- navigation
	var nav: Array[Vector2] = []
	mini.navigate.connect(func(p: Vector2) -> void: nav.append(p))
	var at: Vector2 = mini.get_global_position() + mini.world_to_widget(Vector2(200, 100))
	await click(at)
	check(nav.size() == 1 and nav[0].distance_to(Vector2(200, 100)) < 6.0, "a click navigates to that map position (%s)" % [nav[0] if nav.size() > 0 else "none"])
	nav.clear()
	var from: Vector2 = mini.get_global_position() + mini.world_to_widget(Vector2(100, 100))
	var to: Vector2 = mini.get_global_position() + mini.world_to_widget(Vector2(400, 250))
	await move(from)
	await mouse(from, MOUSE_BUTTON_LEFT, true)
	await move((from + to) / 2.0)
	await move(to)
	await mouse(to, MOUSE_BUTTON_LEFT, false)
	check(nav.size() >= 3 and nav.back().distance_to(Vector2(400, 250)) < 6.0, "dragging keeps navigating (%d events)" % nav.size())
	var n: int = nav.size()
	await move(from)
	check(nav.size() == n, "moving without the button does nothing")

	# ---- refresh coalescing
	await frames(30)
	var count: int = mini.rebuild_count
	put(map, "surfaces", Vector2i(20, 3), "~")
	for i: int in 25:
		mini.refresh()
	check(mini.rebuild_count - count <= 1, "25 refreshes in one frame rebuild at most once (%d)" % (mini.rebuild_count - count))
	await create_timer(0.5).timeout
	check(mini.rebuild_count - count <= 2, "and at most one more once the burst settles (%d)" % (mini.rebuild_count - count))
	check(mini._tex.get_image().get_pixel(20, 3).b > 0.6, "the picture shows the change")
	# a big map rebuilds quickly enough to follow painting
	var big: RefCounted = new_map(160, 120)
	for y: int in range(10, 100):
		for x: int in range(20, 140):
			if (x * 7 + y * 3) % 11 == 0:
				put(big, "surfaces", Vector2i(x, y), "~")
	mini.set_data(big)
	var t_big: int = Time.get_ticks_usec()
	mini.rebuild_now()
	var big_ms: float = (Time.get_ticks_usec() - t_big) / 1000.0
	check(big_ms < 120.0, "a 160 x 120 map rebuilds in %.1f ms" % big_ms)
	mini.set_data(map)
	# the field draft, if there is one: a look at a real map
	if MapData != null and FileAccess.file_exists("res://data/maps/dawnhearth_field_v2.gd"):
		var field: RefCounted = MapData.load_file("res://data/maps/dawnhearth_field_v2.gd")
		if field != null:
			mini.set_data(field)
			mini.set_view(Rect2(300, 150, 320, 180))
			await frames(3)
			check(mini.map_rect().size.x > 100.0 and mini._tex != null, "the field draft draws (%s tiles)" % [field.size()])
			await shot("minimap_field")
			mini.set_data(map)
	var rate_start: int = mini.rebuild_count
	var t_end: int = Time.get_ticks_msec() + 1000
	while Time.get_ticks_msec() < t_end:
		mini.refresh()
		await process_frame
	check(mini.rebuild_count - rate_start <= 6, "a steady stream of refreshes rebuilds about 5 times a second (%d in 1 s)" % (mini.rebuild_count - rate_start))
	mini.queue_free()
	await frames(2)


# =================================================================== inspector

func _register_test_entries() -> void:
	var base: Dictionary = (Catalog.entries()[Catalog.entries().keys()[0]] as Dictionary).duplicate(true)
	var chest: Dictionary = base.duplicate(true)
	chest["id"] = "zz_chest"
	chest["label"] = "Test chest"
	chest["group"] = "Tests"
	chest["schema"] = [
		{"key": "sols", "label": "Sols", "type": "int", "default": 20, "min": 0, "max": 999},
		{"key": "flag", "label": "Flag", "type": "string", "default": ""},
		{"key": "lines", "label": "Text", "type": "text", "default": []},
		{"key": "open", "label": "Open", "type": "bool", "default": false},
		{"key": "size", "label": "Size", "type": "choice", "default": "small", "choices": ["small", "big"]},
	]
	Catalog._entries["zz_chest"] = chest
	var plain: Dictionary = base.duplicate(true)
	plain["id"] = "zz_plain"
	plain["label"] = "Test plain"
	plain["group"] = "Tests"
	plain.erase("schema")
	Catalog._entries["zz_plain"] = plain


func _inspector_checks() -> void:
	_register_test_entries()
	var map: RefCounted = new_map(30, 20)
	map.objects.append({"id": "zz_chest", "pos": Vector2(100, 120), "extra": {"sols": 40}})
	map.objects.append({"id": "zz_chest", "pos": Vector2(180, 120), "extra": {"sols": 40, "flag": "same"}})
	map.objects.append({"id": "zz_plain", "pos": Vector2(60, 200), "extra": {}})
	var insp = Inspector.new()
	insp.position = Vector2(820, 20)
	insp.size = Vector2(300, 400)
	host.add_child(insp)
	var changes: Array[int] = [0]
	var warnings: Array[int] = [0]
	var deletes: Array[int] = [0]
	var dupes: Array[int] = [0]
	insp.changed.connect(func() -> void: changes[0] += 1)
	insp.about_to_change.connect(func() -> void: warnings[0] += 1)
	insp.delete_requested.connect(func() -> void: deletes[0] += 1)
	insp.duplicate_requested.connect(func() -> void: dupes[0] += 1)
	var none: Array[int] = []
	insp.show_objects(none, map)
	check(not insp.visible, "no selection hides the inspector")
	insp.show_objects([0], map)
	await frames(3)
	check(insp.visible, "a selection shows it")
	check(insp.field_keys() == PackedStringArray(["sols", "flag", "lines", "open", "size"]), "it builds the fields the catalog describes (%s)" % [insp.field_keys()])
	var sols: SpinBox = insp.field_control("sols")
	check(sols.value == 40, "an existing value is shown")
	check((insp.field_control("size") as OptionButton).selected == 0, "a missing one shows the schema default")
	await shot("inspector_one")

	# edits land in the objects
	sols.value = 55
	check(map.objects[0]["extra"]["sols"] == 55 and changes[0] == 1, "editing Sols changes the object and emits changed")
	check(warnings[0] == 1, "about_to_change is sent before the first change")
	var flag: LineEdit = insp.field_control("flag")
	flag.text = "chest_a"
	flag.text_changed.emit("chest_a")
	check(map.objects[0]["extra"]["flag"] == "chest_a" and warnings[0] == 1, "a second edit in the same burst doesn't warn again")
	var text: TextEdit = insp.field_control("lines")
	text.text = "Hello there\nSecond bubble\n\n"
	text.text_changed.emit()
	check(map.objects[0]["extra"]["lines"] == ["Hello there", "Second bubble"], "a list text field stores one entry per line (%s)" % [map.objects[0]["extra"]["lines"]])
	(insp.field_control("open") as CheckBox).button_pressed = true
	check(map.objects[0]["extra"]["open"] == true, "a checkbox stores a bool")
	var size_menu: OptionButton = insp.field_control("size")
	size_menu.item_selected.emit(1)
	check(map.objects[0]["extra"]["size"] == "big", "a choice stores its value")
	await create_timer(1.2).timeout
	sols.value = 56
	check(warnings[0] == 2, "after a quiet second a new burst warns again (%d)" % warnings[0])

	# position
	var px: SpinBox = insp.find_child("PosX", true, false)
	px.value = 130
	check((map.objects[0]["pos"] as Vector2) == Vector2(130, 120), "the position fields move the object")

	# same selection again only refreshes
	var before: Control = insp.field_control("sols")
	map.objects[0]["extra"]["sols"] = 77
	insp.show_objects([0], map)
	check(insp.field_control("sols") == before and (insp.field_control("sols") as SpinBox).value == 77,
			"showing the same selection again refreshes values without rebuilding the fields")

	# many objects
	insp.show_objects([0, 1], map)
	await frames(2)
	check(insp.field_keys().size() == 5 and (insp.field_control("flag") as LineEdit).placeholder_text == "(mixed)",
			"two chests share the fields and differing values read (mixed)")
	var pos0: Vector2 = map.objects[0]["pos"]
	var pos1: Vector2 = map.objects[1]["pos"]
	(insp.find_child("PosX", true, false) as SpinBox).value += 10
	check((map.objects[0]["pos"] as Vector2) == pos0 + Vector2(10, 0) and (map.objects[1]["pos"] as Vector2) == pos1 + Vector2(10, 0),
			"the position of several objects moves them together")
	(insp.field_control("sols") as SpinBox).value = 12
	check(map.objects[0]["extra"]["sols"] == 12 and map.objects[1]["extra"]["sols"] == 12, "a field edit applies to every selected object")
	await shot("inspector_two")
	insp.show_objects([0, 2], map)
	await frames(2)
	check(insp.field_keys().is_empty(), "objects of different kinds only share what both have (nothing)")
	insp.show_objects([2], map)
	await frames(2)
	check(insp.field_keys().is_empty(), "a sprite with no schema has no fields")

	# buttons
	(insp.find_child("Delete", true, false) as Button).pressed.emit()
	(insp.find_child("Duplicate", true, false) as Button).pressed.emit()
	check(deletes[0] == 1 and dupes[0] == 1, "Delete and Duplicate send their signals")
	var stale: Array[int] = [0, 99]
	insp.show_objects(stale, map)
	check(insp.visible, "an index past the end is ignored")
	# the catalog's own schemas (chest, sign and building) build their fields too
	for real_id: String in ["chest", "sign", "building_arthurs_house"]:
		var schema: Array = Catalog.entry(real_id).get("schema", [])
		if schema.is_empty():
			continue
		map.objects.append({"id": real_id, "pos": Vector2(10, 10), "extra": {}})
		insp.show_objects([map.objects.size() - 1], map)
		check(insp.field_keys().size() == schema.size(), "the catalog's '%s' schema builds %d fields (%s)" % [real_id, schema.size(), insp.field_keys()])
		await shot("inspector_" + real_id)
	Catalog._entries.erase("zz_chest")
	Catalog._entries.erase("zz_plain")
	insp.queue_free()
	await frames(2)


# ================================================================ help overlay

func _help_checks() -> void:
	var help = HelpOverlay.new()
	host.add_child(help)
	await frames(2)
	check(not help.visible, "the sheet starts closed")
	help.set_rows([["Test section", [["Ctrl+Z", "Undo it"], ["A / B", "Two ways"], ["F5", "One key"]]],
			["Second", [["Shift + Click", "Select"]]]])
	help.toggle()
	await frames(3)
	check(help.visible, "toggle() opens it")
	var caps: int = help.find_children("*", "PanelContainer", true, false).size() - 1   # minus the sheet itself
	check(caps == 2 + 2 + 1 + 2, "key combinations become caps (%d)" % caps)
	await shot("help_custom")
	await key(KEY_F1)
	check(not help.visible, "F1 closes it")
	help.set_rows([])
	help.toggle()
	await frames(3)
	check(help.visible and help.find_children("*", "Label", true, false).size() > 20, "with no rows it shows the default shortcuts")
	await shot("help_default")
	await key(KEY_ESCAPE)
	check(not help.visible, "Escape closes it")
	help.toggle()
	await frames(3)
	await click(Vector2(60, 60))
	check(not help.visible, "a click closes it")
	help.queue_free()
