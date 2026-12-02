extends PanelContainer
## Edits the selected object(s) (docs/map_maker_v2_contract.md): position, and the per-kind
## fields the catalog describes in an entry's `schema` (chest Sols and flag, sign text, ...).
## It changes `map.objects[i]["pos"]` and `["extra"]` in place and emits `changed()`.
## With several objects selected only the fields they all share are shown, and position moves
## them together.

const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const Style := preload("res://scripts/tools/map_maker/widget_style.gd")

## A field was edited (the object dictionaries in the map were changed in place).
signal changed()
signal delete_requested()
signal duplicate_requested()
## Sent once before the first change of an editing burst (a change after 0.9 s of quiet starts
## a new burst), so the editor can take ONE undo snapshot per burst instead of one per keystroke.
signal about_to_change()

const IDLE_MS: int = 900

var _map: RefCounted
var _indices: Array[int] = []
var _signature: String = ""
var _building: bool = false
var _edit_until: int = 0
var _centroid := Vector2.ZERO
var _fields: Array[Dictionary] = []

var _icon: TextureRect
var _title: Label
var _sub: Label
var _pos_x: SpinBox
var _pos_y: SpinBox
var _grid: GridContainer
var _note: Label
var _delete: Button
var _duplicate: Button


func _init() -> void:
	visible = false
	add_theme_stylebox_override("panel", Style.box(Style.PANEL, 8, Style.BORDER, 1, 10))
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	add_child(root)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	root.add_child(head)
	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(44, 44)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	head.add_child(_icon)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_theme_constant_override("separation", 0)
	head.add_child(names)
	_title = Style.label("", 15, Style.GOLD)
	_title.clip_text = true
	names.add_child(_title)
	_sub = Style.label("", 11, Style.DIM)
	_sub.clip_text = true
	names.add_child(_sub)

	root.add_child(HSeparator.new())
	var pos_row := HBoxContainer.new()
	pos_row.add_theme_constant_override("separation", 6)
	root.add_child(pos_row)
	pos_row.add_child(Style.label("Position", 12, Style.DIM))
	_pos_x = _spin(-99999, 99999, 1)
	_pos_x.name = "PosX"
	_pos_x.prefix = "x "
	_pos_y = _spin(-99999, 99999, 1)
	_pos_y.name = "PosY"
	_pos_y.prefix = "y "
	_pos_x.value_changed.connect(_on_pos_changed)
	_pos_y.value_changed.connect(_on_pos_changed)
	pos_row.add_child(_pos_x)
	pos_row.add_child(_pos_y)

	_grid = GridContainer.new()
	_grid.name = "Fields"
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 5)
	root.add_child(_grid)
	_note = Style.label("No extra settings for this one.", 11, Style.DIM)
	root.add_child(_note)

	root.add_child(HSeparator.new())
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 6)
	root.add_child(buttons)
	_duplicate = Button.new()
	_duplicate.name = "Duplicate"
	_duplicate.text = "Duplicate"
	_duplicate.tooltip_text = "Copy the selection next to itself (Ctrl+D)"
	_duplicate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Style.style_button(_duplicate, 8, 4)
	_duplicate.pressed.connect(func() -> void: duplicate_requested.emit())
	buttons.add_child(_duplicate)
	_delete = Button.new()
	_delete.name = "Delete"
	_delete.text = "Delete"
	_delete.tooltip_text = "Remove the selection (Delete)"
	_delete.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Style.style_button(_delete, 8, 4)
	_delete.add_theme_color_override("font_color", Color(0.9, 0.5, 0.5))
	_delete.pressed.connect(func() -> void: delete_requested.emit())
	buttons.add_child(_delete)


func _spin(min_v: float, max_v: float, step: float) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size.x = 70
	Style.style_input(s.get_line_edit())
	return s


## Shows the inspector for the objects at `indices` of `map.objects`; an empty list hides it.
## Calling it again with the same kind of selection only refreshes the values, so it is safe
## to call after every edit, even while a field has the keyboard.
func show_objects(indices: Array, map: RefCounted) -> void:
	var valid: Array[int] = []
	if map != null:
		for raw: Variant in indices:
			var i: int = int(raw)
			if i >= 0 and i < map.objects.size() and not valid.has(i):
				valid.append(i)
	if valid.is_empty():
		_map = null
		_indices = []
		_signature = ""
		visible = false
		return
	var ids := PackedStringArray()
	for i: int in valid:
		ids.append(String(map.objects[i]["id"]))
	var sig: String = ",".join(ids)
	var same: bool = map == _map and sig == _signature
	_map = map
	_indices = valid
	_signature = sig
	visible = true
	if same:
		_refresh_values()
	else:
		_rebuild_fields()


## Re-reads the values from the objects (after the editor moved or changed them).
func refresh() -> void:
	if _map != null:
		show_objects(_indices, _map)


## The field editors currently shown, by schema key (for the tests).
func field_control(key: String) -> Control:
	for f: Dictionary in _fields:
		if f["key"] == key:
			return f["control"]
	return null


func field_keys() -> PackedStringArray:
	var out := PackedStringArray()
	for f: Dictionary in _fields:
		out.append(String(f["key"]))
	return out


# ------------------------------------------------------------------ building

func _common_schema(ids: PackedStringArray) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var first: Array = Catalog.entry(ids[0]).get("schema", [])
	for raw: Variant in first:
		var f: Dictionary = raw
		var keep: bool = true
		for id: String in ids:
			var found: bool = false
			for other: Variant in Catalog.entry(id).get("schema", []):
				if String((other as Dictionary).get("key", "")) == String(f.get("key", "")) \
						and String((other as Dictionary).get("type", "string")) == String(f.get("type", "string")):
					found = true
			keep = keep and found
		if keep and String(f.get("key", "")) != "":
			out.append(f)
	return out


func _rebuild_fields() -> void:
	for c: Node in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	_fields.clear()
	var ids := PackedStringArray()
	var distinct: Dictionary = {}
	for i: int in _indices:
		var id: String = String(_map.objects[i]["id"])
		ids.append(id)
		distinct[id] = true
	var schema: Array[Dictionary] = _common_schema(PackedStringArray(distinct.keys()))
	for f: Dictionary in schema:
		var fd: Dictionary = {"key": String(f["key"]), "type": String(f.get("type", "string")),
				"default": f.get("default", null), "choices": f.get("choices", []), "values": []}
		fd["list"] = f.get("default") is Array or f.get("default") is PackedStringArray or fd["key"] == "lines"
		var label: Label = Style.label(String(f.get("label", fd["key"])), 12, Style.DIM)
		label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		_grid.add_child(label)
		var editor: Control = _make_editor(fd, f)
		editor.name = "Field_" + String(fd["key"])
		editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grid.add_child(editor)
		fd["control"] = editor
		_fields.append(fd)
	_note.visible = _fields.is_empty()
	_refresh_values()


func _make_editor(fd: Dictionary, f: Dictionary) -> Control:
	match String(fd["type"]):
		"int", "float":
			var is_int: bool = fd["type"] == "int"
			var s: SpinBox = _spin(float(f.get("min", 0)), float(f.get("max", 9999)), 1.0 if is_int else 0.1)
			s.value_changed.connect(func(v: float) -> void: _on_field(fd, int(v) if is_int else v))
			return s
		"bool":
			var c := CheckBox.new()
			c.focus_mode = Control.FOCUS_NONE
			c.add_theme_color_override("font_color", Style.TEXT)
			for state: String in ["unchecked", "checked", "unchecked_disabled", "checked_disabled"]:
				c.add_theme_icon_override(state, Style.check_icon(state.begins_with("checked")))
			c.toggled.connect(func(on: bool) -> void: _on_field(fd, on))
			return c
		"choice":
			var o := OptionButton.new()
			o.focus_mode = Control.FOCUS_NONE
			Style.style_button(o, 8, 3)
			var values: Array = []
			for ch: Variant in fd["choices"]:
				if ch is Dictionary:
					o.add_item(String((ch as Dictionary).get("label", str((ch as Dictionary).get("value", "")))))
					values.append((ch as Dictionary).get("value"))
				else:
					o.add_item(str(ch))
					values.append(ch)
			fd["values"] = values
			o.item_selected.connect(func(i: int) -> void: _on_field(fd, values[i] if i < values.size() else null))
			return o
		"text":
			var t := TextEdit.new()
			t.custom_minimum_size = Vector2(150, 62)
			t.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
			Style.style_input(t)
			t.text_changed.connect(func() -> void: _on_field(fd, _text_to_value(fd, t.text)))
			return t
		_:
			var l := LineEdit.new()
			Style.style_input(l)
			l.text_changed.connect(func(text: String) -> void: _on_field(fd, text))
			return l


func _text_to_value(fd: Dictionary, text: String) -> Variant:
	if not fd["list"]:
		return text
	var lines: Array = Array(text.split("\n"))
	while not lines.is_empty() and String(lines[lines.size() - 1]).strip_edges() == "":
		lines.pop_back()
	return lines


func _value_to_text(fd: Dictionary, value: Variant) -> String:
	if value is Array or value is PackedStringArray:
		return "\n".join(PackedStringArray(value))
	return "" if value == null else str(value)


# -------------------------------------------------------------------- values

func _extra(i: int) -> Dictionary:
	var o: Dictionary = _map.objects[i]
	if not (o.get("extra") is Dictionary):
		o["extra"] = {}
	return o["extra"]


func _refresh_values() -> void:
	_building = true
	var first: Dictionary = _map.objects[_indices[0]]
	var e: Dictionary = Catalog.entry(String(first["id"]))
	if _indices.size() == 1:
		_title.text = String(e.get("label", first["id"]))
		_sub.text = String(first["id"])
	else:
		var counts: Dictionary = {}
		for i: int in _indices:
			var id: String = String(_map.objects[i]["id"])
			counts[id] = int(counts.get(id, 0)) + 1
		_title.text = "%d objects" % _indices.size()
		var parts := PackedStringArray()
		for id: String in counts:
			if parts.size() < 3:
				parts.append("%dx %s" % [counts[id], String(Catalog.entry(id).get("label", id))])
		_sub.text = ", ".join(parts) + ("" if counts.size() <= 3 else ", +%d more" % (counts.size() - 3))
	_icon.texture = Catalog.texture_of(e) if e.has("sheet") and e.has("region") else null
	var sum := Vector2.ZERO
	for i: int in _indices:
		sum += _map.objects[i]["pos"] as Vector2
	_centroid = sum / _indices.size()
	_pos_x.set_value_no_signal(_centroid.x)
	_pos_y.set_value_no_signal(_centroid.y)
	for fd: Dictionary in _fields:
		_show_field(fd)
	_building = false


func _show_field(fd: Dictionary) -> void:
	var values: Array = []
	for i: int in _indices:
		values.append(_extra(i).get(fd["key"], fd["default"]))
	var mixed: bool = false
	for v: Variant in values:
		mixed = mixed or str(v) != str(values[0])
	var shown: Variant = values[0]
	var c: Control = fd["control"]
	if c is SpinBox:
		(c as SpinBox).set_value_no_signal(float(shown if shown != null else 0))
	elif c is CheckBox:
		(c as CheckBox).set_pressed_no_signal(bool(shown))
	elif c is OptionButton:
		var at: int = (fd["values"] as Array).find(shown)
		(c as OptionButton).select(maxi(at, 0))
	elif c is TextEdit:
		var t: String = "" if mixed else _value_to_text(fd, shown)
		if (c as TextEdit).text != t:
			(c as TextEdit).text = t
		(c as TextEdit).placeholder_text = "(mixed)" if mixed else ""
	elif c is LineEdit:
		var s: String = "" if mixed else _value_to_text(fd, shown)
		if (c as LineEdit).text != s:
			(c as LineEdit).text = s
		(c as LineEdit).placeholder_text = "(mixed)" if mixed else ""


func _begin_edit() -> void:
	var now: int = Time.get_ticks_msec()
	if now > _edit_until:
		about_to_change.emit()
	_edit_until = now + IDLE_MS


func _on_field(fd: Dictionary, value: Variant) -> void:
	if _building or _map == null:
		return
	_begin_edit()
	for i: int in _indices:
		if i < _map.objects.size():
			_extra(i)[fd["key"]] = value
	changed.emit()


func _on_pos_changed(_v: float) -> void:
	if _building or _map == null:
		return
	_begin_edit()
	var target := Vector2(_pos_x.value, _pos_y.value)
	if _indices.size() == 1:
		_map.objects[_indices[0]]["pos"] = target
	else:
		var delta: Vector2 = target - _centroid
		for i: int in _indices:
			_map.objects[i]["pos"] = (_map.objects[i]["pos"] as Vector2) + delta
	_centroid = target
	changed.emit()
