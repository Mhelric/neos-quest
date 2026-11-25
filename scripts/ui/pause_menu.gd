extends CanvasLayer
## Esc / Start pause menu with simple settings (registered as the
## `PauseMenu` autoload). Keyboard and gamepad: up/down to pick a row,
## left/right to change it, E / A to activate, Esc / Start to close.

const ROWS: Array[StringName] = [&"resume", &"hud_style", &"hud_autofade", &"ari_chatter", &"run_mode", &"quit"]

var is_open: bool = false
var _selected: int = 0
var _labels: Array[Label] = []
var _root: Control
var _hint: Label


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_root.visible = false
	Settings.changed.connect(func(_k: StringName) -> void: _refresh())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if is_open:
			close()
		elif _can_open():
			open()
		get_viewport().set_input_as_handled()
		return
	if not is_open:
		return
	if event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up"):
		_selected = (_selected - 1 + ROWS.size()) % ROWS.size()
		_refresh()
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down"):
		_selected = (_selected + 1) % ROWS.size()
		_refresh()
	elif event.is_action_pressed(&"move_left") or event.is_action_pressed(&"ui_left"):
		_change(-1)
	elif event.is_action_pressed(&"move_right") or event.is_action_pressed(&"ui_right"):
		_change(1)
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"attack"):
		_activate()
	else:
		return
	get_viewport().set_input_as_handled()


func open() -> void:
	is_open = true
	_selected = 0
	get_tree().paused = true
	_root.visible = true
	_refresh()


func close() -> void:
	is_open = false
	_root.visible = false
	get_tree().paused = false


func _can_open() -> bool:
	var dialogue: Node = get_node_or_null(^"/root/Dialogue")
	if dialogue != null and dialogue.call(&"is_talking"):
		return false
	return get_tree().get_first_node_in_group(&"player") != null


func _change(step: int) -> void:
	match ROWS[_selected]:
		&"hud_style":
			Settings.cycle_hud_style(step)
		&"hud_autofade":
			Settings.hud_autofade = not Settings.hud_autofade
		&"ari_chatter":
			Settings.ari_chatter = not Settings.ari_chatter
		&"run_mode":
			Settings.run_mode = Settings.RunMode.HOLD if Settings.run_mode == Settings.RunMode.TOGGLE else Settings.RunMode.TOGGLE


func _activate() -> void:
	match ROWS[_selected]:
		&"resume":
			close()
		&"quit":
			get_tree().quit()
		_:
			_change(1)


func _row_text(row: StringName) -> String:
	match row:
		&"resume":
			return "Resume"
		&"hud_style":
			return "HUD style    <  %s  >" % Settings.hud_style_name()
		&"hud_autofade":
			return "HUD fades when calm    %s" % ("On" if Settings.hud_autofade else "Off")
		&"ari_chatter":
			return "Ari's chatter    %s" % ("On" if Settings.ari_chatter else "Off")
		&"run_mode":
			return "Run (Shift)    %s" % ("Hold" if Settings.run_mode == Settings.RunMode.HOLD else "Toggle")
		&"quit":
			return "Quit game"
	return ""


func _refresh() -> void:
	for i: int in _labels.size():
		var picked: bool = i == _selected
		_labels[i].text = ("> " if picked else "   ") + _row_text(ROWS[i])
		_labels[i].add_theme_color_override(&"font_color", UiStyle.GOLD_DARK if picked else UiStyle.INK)
	_hint.text = "Up/Down choose    Left/Right change    E select    Esc close"


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(UiStyle.INK, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	var box: StyleBoxFlat = UiStyle.panel(UiStyle.PARCHMENT, UiStyle.INK, 6)
	box.content_margin_left = 48
	box.content_margin_right = 48
	box.content_margin_top = 30
	box.content_margin_bottom = 30
	box.shadow_size = 1
	panel.add_theme_stylebox_override(&"panel", box)
	center.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 14)
	panel.add_child(col)

	var title: Label = UiStyle.label("Paused", 44, UiStyle.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var rule := ColorRect.new()
	rule.color = UiStyle.GOLD
	rule.custom_minimum_size = Vector2(0, 4)
	col.add_child(rule)

	for row: StringName in ROWS:
		var l: Label = UiStyle.label("", 32, UiStyle.INK)
		col.add_child(l)
		_labels.append(l)

	_hint = UiStyle.label("", 20, UiStyle.INK_SOFT)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_hint)
