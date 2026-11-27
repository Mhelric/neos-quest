class_name PixelPause
extends CanvasLayer
## Esc / Start pause menu for the 16 px reboot's 320x180 view (added by
## `Level` when `pixel_view` is on). Pages: main (Resume, Settings,
## Controls, Quit), Settings (volume, run mode, Ari chatter, screen shake,
## fullscreen) and Controls. Up/down picks, left/right changes a setting,
## E / A / J activates, Esc or K goes back.

enum Page { MAIN, SETTINGS, CONTROLS }

const MAIN_ROWS: Array[String] = ["Resume", "Settings", "Controls", "Quit"]
const SETTING_ROWS: Array[StringName] = [&"volume", &"run_mode", &"ari_chatter", &"screen_shake", &"fullscreen", &"back"]
const CONTROLS: Array = [
	["Move", "WASD / Arrows"], ["Talk, open", "E"], ["Sword", "J / Left click"],
	["Shield (tap: parry)", "K / Right click"], ["Roll", "Space"], ["Run", "Shift"],
	["Tool", "L"], ["Switch item", "Q"], ["Pause", "Esc"],
]

var is_open: bool = false
var page: Page = Page.MAIN
var _selected: int = 0
var _dim: ColorRect
var _panel: PanelContainer
var _title: Label
var _list: VBoxContainer
var _hint: Label


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_set_visible(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if is_open:
			if page == Page.MAIN:
				close()
			else:
				_go(Page.MAIN)
		elif _can_open():
			open()
		get_viewport().set_input_as_handled()
		return
	if not is_open:
		return
	var rows: int = _row_count()
	if event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up"):
		_selected = (_selected - 1 + rows) % rows
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down"):
		_selected = (_selected + 1) % rows
	elif event.is_action_pressed(&"move_left") or event.is_action_pressed(&"ui_left"):
		_change(-1)
	elif event.is_action_pressed(&"move_right") or event.is_action_pressed(&"ui_right"):
		_change(1)
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"attack"):
		_activate()
	elif event.is_action_pressed(&"shield") or event.is_action_pressed(&"ui_cancel"):
		if page == Page.MAIN:
			close()
		else:
			_go(Page.MAIN)
	else:
		return
	_refresh()
	get_viewport().set_input_as_handled()


func open() -> void:
	is_open = true
	get_tree().paused = true
	_go(Page.MAIN)
	_set_visible(true)


func close() -> void:
	is_open = false
	_set_visible(false)
	get_tree().paused = false


## Row labels as shown (for tests).
func row_texts() -> PackedStringArray:
	var out := PackedStringArray()
	for c: Node in _list.get_children():
		if c is Label:
			out.append((c as Label).text)
		elif c is HBoxContainer:
			out.append(((c as HBoxContainer).get_child(0) as Label).text)
	return out


func _can_open() -> bool:
	if Dialogue.is_talking() or SceneTransition.is_transitioning or get_tree().paused:
		return false
	return get_tree().get_first_node_in_group(&"player") != null


func _go(p: Page) -> void:
	page = p
	_selected = 0
	_refresh()


func _row_count() -> int:
	match page:
		Page.MAIN:
			return MAIN_ROWS.size()
		Page.SETTINGS:
			return SETTING_ROWS.size()
	return 1


func _activate() -> void:
	match page:
		Page.MAIN:
			match MAIN_ROWS[_selected]:
				"Resume":
					close()
				"Settings":
					_go(Page.SETTINGS)
				"Controls":
					_go(Page.CONTROLS)
				"Quit":
					get_tree().quit()
		Page.SETTINGS:
			if SETTING_ROWS[_selected] == &"back":
				_go(Page.MAIN)
			else:
				_change(1)
		Page.CONTROLS:
			_go(Page.MAIN)


func _change(step: int) -> void:
	if page != Page.SETTINGS:
		return
	match SETTING_ROWS[_selected]:
		&"volume":
			Settings.volume += step
		&"run_mode":
			Settings.run_mode = Settings.RunMode.HOLD if Settings.run_mode == Settings.RunMode.TOGGLE else Settings.RunMode.TOGGLE
		&"ari_chatter":
			Settings.ari_chatter = not Settings.ari_chatter
		&"screen_shake":
			Settings.screen_shake = not Settings.screen_shake
		&"fullscreen":
			Settings.fullscreen = not Settings.fullscreen


func _setting_value(key: StringName) -> String:
	match key:
		&"volume":
			return "%s %d" % ["|".repeat(Settings.volume) + ".".repeat(10 - Settings.volume), Settings.volume]
		&"run_mode":
			return "Hold" if Settings.run_mode == Settings.RunMode.HOLD else "Toggle"
		&"ari_chatter":
			return "On" if Settings.ari_chatter else "Off"
		&"screen_shake":
			return "On" if Settings.screen_shake else "Off"
		&"fullscreen":
			return "On" if Settings.fullscreen else "Off"
	return ""


const SETTING_NAMES: Dictionary = {
	&"volume": "Volume", &"run_mode": "Run", &"ari_chatter": "Ari chatter",
	&"screen_shake": "Screen shake", &"fullscreen": "Fullscreen", &"back": "Back",
}


func _refresh() -> void:
	for c: Node in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	match page:
		Page.MAIN:
			_title.text = "Paused"
			for i: int in MAIN_ROWS.size():
				_list.add_child(_row_label(MAIN_ROWS[i], i == _selected))
			_hint.text = "E select   Esc resume"
		Page.SETTINGS:
			_title.text = "Settings"
			for i: int in SETTING_ROWS.size():
				var key: StringName = SETTING_ROWS[i]
				if key == &"back":
					_list.add_child(_row_label("Back", i == _selected))
					continue
				var row := HBoxContainer.new()
				row.add_theme_constant_override(&"separation", 6)
				var name_label: Label = _row_label(SETTING_NAMES[key], i == _selected)
				name_label.custom_minimum_size = Vector2(80, 0)
				row.add_child(name_label)
				var value: Label = PixelUi.label("< %s >" % _setting_value(key) if i == _selected else _setting_value(key), UiStyle.GOLD_DARK)
				row.add_child(value)
				_list.add_child(row)
			_hint.text = "Left/Right change   Esc back"
		Page.CONTROLS:
			_title.text = "Controls"
			for c: Array in CONTROLS:
				var row := HBoxContainer.new()
				var a: Label = PixelUi.label(String(c[0]), UiStyle.INK)
				a.custom_minimum_size = Vector2(96, 0)
				row.add_child(a)
				row.add_child(PixelUi.label(String(c[1]), UiStyle.GOLD_DARK))
				_list.add_child(row)
			_hint.text = "E / Esc back"
	_panel.reset_size()
	_panel.position = ((Vector2(320, 180) - _panel.size) / 2.0).round()


func _row_label(text: String, selected: bool) -> Label:
	var l: Label = PixelUi.label(("▶ " if selected else "  ") + text, UiStyle.INK if selected else Color(UiStyle.INK, 0.6))
	return l


func _set_visible(v: bool) -> void:
	_dim.visible = v
	_panel.visible = v


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(PixelUi.NIGHT, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_panel = PanelContainer.new()
	var style: StyleBoxFlat = PixelUi.panel(UiStyle.PARCHMENT, UiStyle.INK, 7)
	style.shadow_size = 1
	_panel.add_theme_stylebox_override(&"panel", style)
	add_child(_panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 4)
	_panel.add_child(col)
	var tag := PanelContainer.new()
	var ts: StyleBoxFlat = PixelUi.panel(UiStyle.GOLD, UiStyle.INK, 2)
	ts.content_margin_left = 6
	ts.content_margin_right = 6
	tag.add_theme_stylebox_override(&"panel", ts)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_title = PixelUi.label("Paused", UiStyle.INK)
	tag.add_child(_title)
	col.add_child(tag)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override(&"separation", 1)
	_list.custom_minimum_size = Vector2(150, 0)
	col.add_child(_list)
	_hint = PixelUi.label("", Color(UiStyle.INK, 0.5))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_hint)
	_refresh()
