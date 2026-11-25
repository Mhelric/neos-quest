extends CanvasLayer
## Speech bubbles (registered as the `Dialogue` autoload).
##
## - `talk(speaker, lines)`: a conversation. The world pauses, a bubble
##   floats over the speaker, text types out; `interact` (E / A) finishes the
##   line or goes to the next one. Emits `line_started` per line (speakers
##   use it for moods) and `finished` at the end.
## - `bark(speaker, text)`: a short comment that floats over the speaker
##   for a few seconds without pausing anything. Ignored during a talk.
##
## A line is a Dictionary: {"text": String, "mood": String (optional)}.

signal line_started(speaker: Node2D, line: Dictionary)
signal finished(speaker: Node2D)

const CHARS_PER_SEC: float = 48.0
const BUBBLE_MIN_W: float = 280.0
const BUBBLE_MAX_W: float = 620.0
const BARK_MAX_W: float = 460.0
const ABOVE_SPEAKER: float = 62.0  # world px above the speaker's origin

var _speaker: Node2D
var _lines: Array = []
var _index: int = -1
var _typing: bool = false
var _chars: float = 0.0
var _talking: bool = false
var _speaker_mode: ProcessMode = PROCESS_MODE_INHERIT
var _input_block_until: int = 0

var _bubble: PanelContainer
var _name: Label
var _text: Label
var _next_marker: Label
var _tail: Polygon2D

var _bark_bubble: PanelContainer
var _bark_text: Label
var _bark_tail: Polygon2D
var _bark_speaker: Node2D
var _bark_left: float = 0.0


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func is_talking() -> bool:
	return _talking


## True right after a talk ends, so the closing key press doesn't also hit
## the player (e.g. start the same talk again).
func blocks_input() -> bool:
	return _talking or Time.get_ticks_msec() < _input_block_until


func talk(speaker: Node2D, lines: Array, speaker_name: String = "Ari") -> void:
	if _talking or lines.is_empty() or speaker == null:
		return
	_hide_bark()
	_talking = true
	_speaker = speaker
	_lines = lines
	_index = -1
	_name.text = speaker_name
	_speaker_mode = speaker.process_mode
	speaker.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	_bubble.visible = true
	_tail.visible = true
	_name_tag.visible = true
	_next_line()


func bark(speaker: Node2D, text: String, duration: float = 2.8) -> void:
	if _talking or speaker == null or text.is_empty():
		return
	_bark_speaker = speaker
	_bark_text.text = text
	_fit(_bark_bubble, _bark_text, 0.0, BARK_MAX_W)
	_bark_left = duration
	_bark_bubble.visible = true
	_bark_tail.visible = true
	_bark_bubble.modulate.a = 0.0
	_bark_bubble.create_tween().tween_property(_bark_bubble, "modulate:a", 1.0, 0.12)


func _input(event: InputEvent) -> void:
	if not _talking:
		return
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"attack"):
		get_viewport().set_input_as_handled()
		if _typing:
			_typing = false
			_text.visible_characters = -1
			_next_marker.visible = true
		else:
			_next_line()


func _process(delta: float) -> void:
	if _talking:
		if _typing:
			_chars += CHARS_PER_SEC * delta
			_text.visible_characters = int(_chars)
			if _chars >= _text.get_total_character_count():
				_typing = false
				_text.visible_characters = -1
				_next_marker.visible = true
		_next_marker.modulate.a = 0.55 + 0.45 * sin(Time.get_ticks_msec() / 160.0)
		_bubble.reset_size()
		_follow(_bubble, _tail, _speaker)
		_next_marker.position = _bubble.position + _bubble.size - Vector2(30, 34)
		_name_tag.position = _bubble.position + Vector2(22, -_name_tag.size.y + 8)
	if _bark_bubble.visible:
		if not is_instance_valid(_bark_speaker) or get_tree().paused:
			if not is_instance_valid(_bark_speaker):
				_hide_bark()
			return
		_bark_left -= delta
		_bark_bubble.reset_size()
		_follow(_bark_bubble, _bark_tail, _bark_speaker)
		if _bark_left <= 0.0:
			_hide_bark()


func _next_line() -> void:
	_index += 1
	if _index >= _lines.size():
		_end()
		return
	var line: Dictionary = _lines[_index]
	_text.text = String(line.get("text", ""))
	_text.visible_characters = 0
	_chars = 0.0
	_typing = true
	_next_marker.visible = false
	_fit(_bubble, _text, BUBBLE_MIN_W, BUBBLE_MAX_W)
	line_started.emit(_speaker, line)


func _end() -> void:
	var speaker: Node2D = _speaker
	_talking = false
	_bubble.visible = false
	_tail.visible = false
	_name_tag.visible = false
	_next_marker.visible = false
	if is_instance_valid(speaker):
		speaker.process_mode = _speaker_mode
	get_tree().paused = false
	_input_block_until = Time.get_ticks_msec() + 250
	finished.emit(speaker)


## Sizes a bubble to its text: as wide as the text up to `max_w`, wrapping
## beyond that. The wrap width is set on the label before measuring so an
## autowrap label never measures itself at a stale narrow width (which made
## bubbles very tall).
func _fit(bubble: PanelContainer, label: Label, min_w: float, max_w: float) -> void:
	var font: Font = label.get_theme_font(&"font")
	var font_size: int = label.get_theme_font_size(&"font_size")
	var w: float = font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 6.0
	w = clampf(ceilf(w), min_w, max_w)
	label.custom_minimum_size = Vector2(w, 0)
	label.size = Vector2(w, label.size.y)
	bubble.size = Vector2.ZERO
	bubble.reset_size()


func _hide_bark() -> void:
	_bark_bubble.visible = false
	_bark_tail.visible = false
	_bark_speaker = null


## Keeps a bubble above its speaker on screen, clamped inside the view; the
## tail always points at the speaker.
func _follow(bubble: Control, tail: Polygon2D, speaker: Node2D) -> void:
	if not is_instance_valid(speaker):
		return
	var xf: Transform2D = speaker.get_viewport().get_canvas_transform()
	var head: Vector2 = xf * (speaker.global_position + Vector2(0, -ABOVE_SPEAKER))
	var view: Vector2 = get_viewport().get_visible_rect().size
	var size: Vector2 = bubble.size
	var pos := Vector2(head.x - size.x / 2.0, head.y - size.y - 26.0)
	pos.x = clampf(pos.x, 24.0, view.x - size.x - 24.0)
	pos.y = clampf(pos.y, 24.0, view.y - size.y - 24.0)
	bubble.position = pos.round()
	var tip_x: float = clampf(head.x, pos.x + 30.0, pos.x + size.x - 30.0)
	var base_y: float = pos.y + size.y - 4.0
	tail.polygon = PackedVector2Array([
		Vector2(tip_x - 16, base_y), Vector2(tip_x + 16, base_y), Vector2(tip_x + 2, base_y + 24),
	])


func _build() -> void:
	# Conversation bubble.
	_bubble = PanelContainer.new()
	var box: StyleBoxFlat = UiStyle.panel(UiStyle.PARCHMENT, UiStyle.INK, 5)
	box.content_margin_top = 24
	box.content_margin_bottom = 18
	box.content_margin_right = 34
	box.shadow_size = 1
	_bubble.add_theme_stylebox_override(&"panel", box)
	_bubble.visible = false

	_text = UiStyle.label("", 30, UiStyle.INK)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(BUBBLE_MIN_W, 0)
	_bubble.add_child(_text)
	# The "next" arrow sits in the bubble's bottom-right corner, outside the
	# layout, so it doesn't add a row of height.
	_next_marker = UiStyle.label("v", 22, UiStyle.GOLD_DARK)
	_next_marker.visible = false

	_tail = _make_tail()
	add_child(_tail)
	add_child(_bubble)
	add_child(_next_marker)

	# Name tag sits on the bubble's top edge.
	_name = UiStyle.label("Ari", 24, UiStyle.INK)
	var tag := PanelContainer.new()
	var tag_box: StyleBoxFlat = UiStyle.panel(UiStyle.GOLD, UiStyle.INK, 4)
	tag_box.content_margin_top = 2
	tag_box.content_margin_bottom = 2
	tag_box.content_margin_left = 14
	tag_box.content_margin_right = 14
	tag.add_theme_stylebox_override(&"panel", tag_box)
	tag.add_child(_name)
	tag.visible = false
	add_child(tag)
	_name_tag = tag

	# Bark bubble (smaller, no name tag).
	_bark_bubble = PanelContainer.new()
	var bark_box: StyleBoxFlat = UiStyle.panel(UiStyle.PARCHMENT, UiStyle.INK, 4)
	bark_box.content_margin_top = 10
	bark_box.content_margin_bottom = 10
	bark_box.content_margin_left = 16
	bark_box.content_margin_right = 16
	_bark_bubble.add_theme_stylebox_override(&"panel", bark_box)
	_bark_bubble.visible = false
	_bark_text = UiStyle.label("", 24, UiStyle.INK)
	_bark_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bark_text.custom_minimum_size = Vector2(0, 0)
	_bark_bubble.add_child(_bark_text)
	_bark_tail = _make_tail()
	add_child(_bark_tail)
	add_child(_bark_bubble)


var _name_tag: PanelContainer


func _make_tail() -> Polygon2D:
	var tail := Polygon2D.new()
	tail.color = UiStyle.PARCHMENT
	tail.visible = false
	var edge := Line2D.new()
	edge.width = 4.0
	edge.default_color = UiStyle.INK
	edge.joint_mode = Line2D.LINE_JOINT_SHARP
	tail.add_child(edge)
	tail.draw.connect(func() -> void:
		var p: PackedVector2Array = tail.polygon
		if p.size() == 3:
			edge.points = PackedVector2Array([p[0] + Vector2(0, 2), p[2], p[1] + Vector2(0, 2)]))
	return tail
