extends CanvasLayer
## Conversations and speech bubbles (registered as the `Dialogue` autoload).
##
## - `talk(owner, lines, speaker_id)`: a conversation. The world pauses and
##   the text types out; `interact` (E / A) finishes the line or goes to the
##   next one. Important speakers (data/dialogue/speakers.json) use the
##   bottom box with a pixel portrait that changes with each line's mood;
##   everyone else gets a bubble over their head. Emits `line_started` per
##   line (speakers use it for moods) and `finished` at the end.
## - `bark(speaker, text)`: a short comment that floats over the speaker
##   for a few seconds without pausing anything. Ignored during a talk.
##
## A line is a Dictionary: {"text": String, "mood": String, "speaker": "neo"}.
## `speaker` is optional (defaults to the conversation owner). Moods:
## neutral, happy, angry, surprised, sad, embarrassed.

signal line_started(speaker: Node2D, line: Dictionary)
signal finished(speaker: Node2D)

const CHARS_PER_SEC: float = 48.0

# Layout metrics. The 1080p values are the legacy 64 px demo's; the 16 px
# reboot's 320x180 view swaps in the small set (`_px`) with the NeoPixel font.
var _px: bool = false
var BUBBLE_MIN_W: float = 280.0
var BUBBLE_MAX_W: float = 620.0
var BARK_MAX_W: float = 460.0
var ABOVE_SPEAKER: float = 62.0  # world px above the speaker's origin
var BOX_W: float = 1560.0
var BOX_H: float = 260.0
var BOX_BOTTOM: float = 36.0
var PORTRAIT_SCALE: float = 3.0
var PORTRAIT_PX: float = 192.0
var EDGE: float = 24.0  # screen margin bubbles keep
const MOOD_COLORS: Dictionary = {
	"neutral": Color("#3b3f58"),
	"happy": Color("#c98a2e"),
	"angry": Color("#a8423e"),
	"surprised": Color("#b8a03a"),
	"sad": Color("#3e5a96"),
	"embarrassed": Color("#b65a7c"),
}

var _owner: Node2D
var _owner_id: String = ""
var _line_node: Node2D
var _lines: Array = []
var _index: int = -1
var _typing: bool = false
var _chars: float = 0.0
var _talking: bool = false
var _box_mode: bool = false
var _owner_mode: ProcessMode = PROCESS_MODE_INHERIT
var _input_block_until: int = 0
var _portrait_right: bool = false
var _current_portrait: String = ""

# Bubble (unimportant speakers).
var _bubble: PanelContainer
var _name: Label
var _name_tag: PanelContainer
var _text: Label
var _next_marker: Label
var _tail: Polygon2D

# Bottom box (important speakers).
var _box: PanelContainer
var _box_row: HBoxContainer
var _portrait_frame: PanelContainer
## Where the portrait sits in the box row: the frame itself (1080p) or a
## spacer the free-floating bust frame lines up with (16 px view).
var _portrait_slot: Control
var _portrait_holder: Control
var _portrait_bg: ColorRect
var _portrait: TextureRect
var _badge: MoodBadge
var _box_text: Label
var _box_name: Label
var _box_name_tag: PanelContainer
var _box_next: Label

# Barks.
var _bark_bubble: PanelContainer
var _bark_text: Label
var _bark_tail: Polygon2D
var _bark_speaker: Node2D
var _bark_left: float = 0.0


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_px = PixelUi.is_pixel_view(self)
	if _px:
		BUBBLE_MIN_W = 30.0
		BUBBLE_MAX_W = 150.0
		BARK_MAX_W = 130.0
		ABOVE_SPEAKER = 28.0
		BOX_W = 304.0
		BOX_H = 44.0
		BOX_BOTTOM = 4.0
		PORTRAIT_SCALE = 1.0
		PORTRAIT_PX = 64.0
		EDGE = 3.0
	_build()


## Text label in the current UI scale (`big` = 1080p font size).
func _lbl(text: String, big: int, color: Color) -> Label:
	return PixelUi.label(text, color) if _px else UiStyle.label(text, big, color)


## Panel style in the current UI scale.
func _panel(fill: Color, border: Color, big_border: int, big_margins: Vector4, px_margins: Vector4) -> StyleBoxFlat:
	var box: StyleBoxFlat = PixelUi.panel(fill, border) if _px else UiStyle.panel(fill, border, big_border)
	var m: Vector4 = px_margins if _px else big_margins
	box.content_margin_left = m.x
	box.content_margin_top = m.y
	box.content_margin_right = m.z
	box.content_margin_bottom = m.w
	box.shadow_size = 1
	return box


func is_talking() -> bool:
	return _talking


## True while the bottom box is up (the HUD hides its lower half).
func is_box_open() -> bool:
	return _talking and _box_mode


## True right after a talk ends, so the closing key press doesn't also hit
## the player (e.g. start the same talk again).
func blocks_input() -> bool:
	return _talking or Time.get_ticks_msec() < _input_block_until


## `speaker_id` picks the name, portrait and box/bubble style from
## data/dialogue/speakers.json (e.g. "ari"). Unknown ids get a bubble.
func talk(talker: Node2D, lines: Array, speaker_id: String = "") -> void:
	if _talking or lines.is_empty() or talker == null:
		return
	_hide_bark()
	_talking = true
	_owner = talker
	_owner_id = speaker_id if speaker_id != "" else String(talker.name).to_snake_case()
	_lines = lines
	_index = -1
	_box_mode = Portraits.is_important(_owner_id)
	_owner_mode = talker.process_mode
	talker.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	_current_portrait = ""
	if _box_mode:
		var player: Node2D = _player()
		_portrait_right = player != null and talker.global_position.x >= player.global_position.x
		_box.visible = true
		_box_name_tag.visible = true
		_portrait_frame.visible = true
		for fade: CanvasItem in [_box, _portrait_frame, _box_name_tag]:
			fade.modulate.a = 0.0
			fade.create_tween().tween_property(fade, "modulate:a", 1.0, 0.12)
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
			_active_label().visible_characters = -1
		else:
			_next_line()


func _process(delta: float) -> void:
	if _talking and not is_instance_valid(_owner):
		_end()  # the speaker left the scene (area change, retry)
	if _talking:
		var label: Label = _active_label()
		if _typing:
			_chars += CHARS_PER_SEC * delta
			label.visible_characters = int(_chars)
			if _chars >= label.get_total_character_count():
				_typing = false
				label.visible_characters = -1
		var marker: Label = _box_next if _box_mode else _next_marker
		marker.visible = not _typing
		marker.modulate.a = 0.55 + 0.45 * sin(Time.get_ticks_msec() / 160.0)
		if _box_mode:
			_layout_box()
		else:
			_bubble.reset_size()
			_follow(_bubble, _tail, _line_node)
			if _px:
				_name_tag.position = _bubble.position + Vector2(4, -_name_tag.size.y + 3)
				_next_marker.position = _bubble.position + _bubble.size - Vector2(8, 9)
			else:
				_name_tag.position = _bubble.position + Vector2(22, -_name_tag.size.y + 8)
				_next_marker.position = _bubble.position + _bubble.size - Vector2(30, 34)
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


func _active_label() -> Label:
	return _box_text if _box_mode else _text


func _next_line() -> void:
	_index += 1
	if _index >= _lines.size():
		_end()
		return
	var line: Dictionary = _lines[_index]
	var id: String = String(line.get("speaker", _owner_id))
	var mood: String = Portraits.normalize_mood(String(line.get("mood", "neutral")))
	_line_node = _owner
	if id == "neo" and _owner_id != "neo":
		var player: Node2D = _player()
		if player != null:
			_line_node = player
	var label: Label = _active_label()
	label.text = String(line.get("text", ""))
	label.visible_characters = 0
	_chars = 0.0
	_typing = true
	if _box_mode:
		_show_portrait(id, mood)
	else:
		_name.text = Portraits.display_name(id)
		_bubble.visible = true
		_tail.visible = true
		_name_tag.visible = true
		_fit(_bubble, _text, BUBBLE_MIN_W, BUBBLE_MAX_W)
	line_started.emit(_line_node, line)


func _end() -> void:
	var talker: Node2D = _owner
	_talking = false
	for item: CanvasItem in [_bubble, _tail, _name_tag, _next_marker, _box, _box_name_tag, _box_next]:
		item.visible = false
	if _px:
		_portrait_frame.visible = false
	if is_instance_valid(talker):
		talker.process_mode = _owner_mode
	get_tree().paused = false
	_input_block_until = Time.get_ticks_msec() + 250
	finished.emit(talker)


func _hide_bark() -> void:
	_bark_bubble.visible = false
	_bark_tail.visible = false
	_bark_speaker = null


func _player() -> Node2D:
	return get_tree().get_first_node_in_group(&"player") as Node2D


# --------------------------------------------------------------- bottom box

## Portrait side alternates like a back-and-forth: the conversation owner
## sits on the side they're on relative to Neo, Neo on the other.
func _show_portrait(id: String, mood: String) -> void:
	var right: bool = _portrait_right if id != "neo" or _owner_id == "neo" else not _portrait_right
	_box_row.move_child(_portrait_slot, 1 if right else 0)
	_box_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_box_name.text = Portraits.display_name(id)
	_portrait.texture = Portraits.get_texture(id, mood)
	_portrait.flip_h = right  # portraits face right; on the right they look left
	_portrait_bg.color = MOOD_COLORS.get(mood, MOOD_COLORS["neutral"])
	_badge.mood = mood if Portraits.is_placeholder(id) else ""
	_badge.queue_redraw()
	var key: String = "%s/%s/%s" % [id, mood, right]
	if key != _current_portrait:
		_current_portrait = key
		# Small pop whenever the face changes.
		_portrait_holder.pivot_offset = _portrait_holder.size / 2.0
		_portrait_holder.scale = Vector2(1.08, 1.08)
		_portrait_holder.create_tween().tween_property(_portrait_holder, "scale", Vector2.ONE, 0.14)
	_layout_box()


func _layout_box() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var w: float = minf(BOX_W, view.x - (16.0 if _px else 48.0))
	_box.size = Vector2(w, BOX_H)
	_box.position = Vector2(roundf((view.x - w) / 2.0), view.y - BOX_H - BOX_BOTTOM)
	var right: bool = _portrait_slot.get_index() == 1
	if _px:
		# The bust stands in the box's corner and rises above its top edge.
		var fw: float = _portrait_frame.size.x
		var fx: float = _box.position.x + (w - fw - 3.0 if right else 3.0)
		_portrait_frame.position = Vector2(fx, _box.position.y + BOX_H - _portrait_frame.size.y - 3.0)
		var text_x: float = _box.position.x + (8.0 if right else fw + 10.0)
		_box_name_tag.position = Vector2(text_x, _box.position.y - _box_name_tag.size.y + 3.0)
		var mx: float = _box.position.x + w - 10.0 - (fw + 6.0 if right else 0.0)
		_box_next.position = Vector2(mx, _box.position.y + BOX_H - 10.0 + roundf(sin(Time.get_ticks_msec() / 160.0)))
		return
	var tag_x: float = _box.position.x + (w - _box_name_tag.size.x - 30.0 if right else 30.0)
	_box_name_tag.position = Vector2(tag_x, _box.position.y - _box_name_tag.size.y + 10.0)
	var marker_x: float = _box.position.x + w - 52.0 - (PORTRAIT_PX + 40.0 if right else 0.0)
	_box_next.position = Vector2(marker_x, _box.position.y + BOX_H - 50.0)


# --------------------------------------------------------------- bubbles

## Sizes a bubble to its text: as wide as the text up to `max_w`, wrapping
## beyond that. The wrap width is set on the label before measuring so an
## autowrap label never measures itself at a stale narrow width (which made
## bubbles very tall).
func _fit(bubble: PanelContainer, label: Label, min_w: float, max_w: float) -> void:
	var font: Font = label.get_theme_font(&"font")
	var font_size: int = label.get_theme_font_size(&"font_size")
	var w: float = font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + (1.0 if _px else 6.0)
	w = clampf(ceilf(w), min_w, max_w)
	label.custom_minimum_size = Vector2(w, 0)
	label.size = Vector2(w, label.size.y)
	bubble.size = Vector2.ZERO
	bubble.reset_size()


## Keeps a bubble above its speaker on screen, clamped inside the view; the
## tail always points at the speaker.
func _follow(bubble: Control, tail: Polygon2D, speaker_ref: Variant) -> void:
	if not is_instance_valid(speaker_ref) or not (speaker_ref as Node2D).is_inside_tree():
		return
	var speaker: Node2D = speaker_ref as Node2D
	var xf: Transform2D = speaker.get_viewport().get_canvas_transform()
	var head: Vector2 = xf * (speaker.global_position + Vector2(0, -ABOVE_SPEAKER))
	var view: Vector2 = get_viewport().get_visible_rect().size
	var size: Vector2 = bubble.size
	var k: float = 0.25 if _px else 1.0  # tail and gap scale
	var pos := Vector2(head.x - size.x / 2.0, head.y - size.y - roundf(26.0 * k))
	pos.x = clampf(pos.x, EDGE, view.x - size.x - EDGE)
	pos.y = clampf(pos.y, EDGE + (8.0 if _px else 0.0), view.y - size.y - EDGE)
	bubble.position = pos.round()
	var tip_x: float = roundf(clampf(head.x, pos.x + 30.0 * k + 2.0, pos.x + size.x - 30.0 * k - 2.0))
	var base_y: float = pos.y + size.y - (1.0 if _px else 4.0)
	if _px:
		tail.polygon = PackedVector2Array([Vector2(tip_x - 3, base_y), Vector2(tip_x + 3, base_y), Vector2(tip_x, base_y + 5)])
	else:
		tail.polygon = PackedVector2Array([
			Vector2(tip_x - 16, base_y), Vector2(tip_x + 16, base_y), Vector2(tip_x + 2, base_y + 24),
		])


# --------------------------------------------------------------- build

func _build() -> void:
	# Conversation bubble.
	_bubble = PanelContainer.new()
	_bubble.add_theme_stylebox_override(&"panel", _panel(UiStyle.PARCHMENT, UiStyle.INK, 5, Vector4(22, 24, 34, 18), Vector4(5, 5, 6, 3)))
	_bubble.visible = false
	_text = _lbl("", 30, UiStyle.INK)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(BUBBLE_MIN_W, 0)
	_bubble.add_child(_text)
	_tail = _make_tail()
	add_child(_tail)
	add_child(_bubble)
	_name = _lbl("", 24, UiStyle.INK)
	_name_tag = _make_tag(_name)
	add_child(_name_tag)
	# The "next" arrow sits in the corner, outside the layout.
	_next_marker = _lbl("▼" if _px else "v", 22, UiStyle.GOLD_DARK)
	_next_marker.visible = false
	add_child(_next_marker)

	_build_box()

	# Bark bubble (smaller, no name tag).
	_bark_bubble = PanelContainer.new()
	_bark_bubble.add_theme_stylebox_override(&"panel", _panel(UiStyle.PARCHMENT, UiStyle.INK, 4, Vector4(16, 10, 16, 10), Vector4(4, 3, 4, 2)))
	(_bark_bubble.get_theme_stylebox(&"panel") as StyleBoxFlat).shadow_size = 0
	_bark_bubble.visible = false
	_bark_text = _lbl("", 24, UiStyle.INK)
	_bark_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bark_bubble.add_child(_bark_text)
	_bark_tail = _make_tail()
	add_child(_bark_tail)
	add_child(_bark_bubble)


func _build_box() -> void:
	_box = PanelContainer.new()
	_box.add_theme_stylebox_override(&"panel", _panel(UiStyle.PARCHMENT, UiStyle.INK, 6, Vector4(28, 28, 28, 24), Vector4(6, 7, 6, 4)))
	_box.visible = false
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)

	_box_row = HBoxContainer.new()
	_box_row.add_theme_constant_override(&"separation", 4 if _px else 30)
	_box.add_child(_box_row)

	_portrait_frame = PanelContainer.new()
	var frame_style: StyleBoxFlat = PixelUi.panel(UiStyle.INK, UiStyle.INK, 1) if _px else UiStyle.panel(UiStyle.INK, UiStyle.GOLD_DARK, 4)
	if not _px:
		frame_style.set_content_margin_all(4)
	_portrait_frame.add_theme_stylebox_override(&"panel", frame_style)
	_portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if _px:
		# The bust floats over the box's corner; a spacer keeps the text clear of it.
		_portrait_slot = Control.new()
		_portrait_slot.custom_minimum_size = Vector2(PORTRAIT_PX - 2.0, 0)
		_box_row.add_child(_portrait_slot)
		_portrait_frame.visible = false
		_portrait_frame.z_index = 1
	else:
		_portrait_slot = _portrait_frame
		_box_row.add_child(_portrait_frame)

	_portrait_holder = Control.new()
	_portrait_holder.custom_minimum_size = Vector2(PORTRAIT_PX, PORTRAIT_PX)
	_portrait_holder.clip_contents = _px
	_portrait_frame.add_child(_portrait_holder)
	_portrait_bg = ColorRect.new()
	_portrait_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait_holder.add_child(_portrait_bg)
	var shade := ColorRect.new()  # darker lower half, like a vignette
	shade.color = Color(UiStyle.INK, 0.35)
	shade.anchor_top = 0.62
	shade.anchor_right = 1.0
	shade.anchor_bottom = 1.0
	_portrait_holder.add_child(shade)
	_portrait = TextureRect.new()
	_portrait.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_holder.add_child(_portrait)
	_badge = MoodBadge.new()
	_badge.unit = PORTRAIT_SCALE
	_badge.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait_holder.add_child(_badge)
	if _px:
		add_child(_portrait_frame)

	_box_text = _lbl("", 36, UiStyle.INK)
	_box_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_box_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_box_text.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_box_text.add_theme_constant_override(&"line_spacing", 1 if _px else 6)
	_box_text.custom_minimum_size = Vector2(120 if _px else 400, 0)
	_box_row.add_child(_box_text)

	_box_name = _lbl("", 30, UiStyle.INK)
	_box_name_tag = _make_tag(_box_name)
	add_child(_box_name_tag)
	_box_next = _lbl("▼" if _px else "v", 28, UiStyle.GOLD_DARK)
	_box_next.visible = false
	add_child(_box_next)


func _make_tag(label: Label) -> PanelContainer:
	var tag := PanelContainer.new()
	var tag_box: StyleBoxFlat = _panel(UiStyle.GOLD, UiStyle.INK, 4, Vector4(14, 2, 14, 2), Vector4(3, 1, 3, 0))
	tag_box.shadow_size = 0
	tag.add_theme_stylebox_override(&"panel", tag_box)
	tag.add_child(label)
	tag.visible = false
	return tag


func _make_tail() -> Polygon2D:
	var tail := Polygon2D.new()
	tail.color = UiStyle.PARCHMENT
	tail.visible = false
	tail.antialiased = false
	var edge := Line2D.new()
	edge.width = 1.0 if _px else 4.0
	edge.default_color = UiStyle.INK
	edge.joint_mode = Line2D.LINE_JOINT_SHARP
	edge.antialiased = false
	tail.add_child(edge)
	var px: bool = _px
	tail.draw.connect(func() -> void:
		var p: PackedVector2Array = tail.polygon
		if p.size() == 3:
			var d: Vector2 = Vector2(0, 0.5) if px else Vector2(0, 2)
			edge.points = PackedVector2Array([p[0] + d + (Vector2(0.5, 0) if px else Vector2.ZERO), p[2] + (Vector2(0.5, 0) if px else Vector2.ZERO), p[1] + d + (Vector2(-0.5, 0) if px else Vector2.ZERO)]))
	return tail


## Placeholder-portrait emote drawn in the corner (anger vein, "!", sweat
## drop, blush, sparkles) so moods read before the real faces exist.
## Drawn in portrait pixels (`unit` screen px each).
class MoodBadge extends Control:
	var mood: String = ""
	var unit: float = 3.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _px(x: float, y: float, w: float, h: float, c: Color) -> void:
		draw_rect(Rect2(x * unit, y * unit, w * unit, h * unit), c)

	func _draw() -> void:
		var ink := Color("#181822")
		match mood:
			"angry":
				var red := Color("#e5484d")
				for r: Rect2 in [Rect2(50, 6, 2, 3), Rect2(56, 6, 2, 3), Rect2(50, 12, 2, 3), Rect2(56, 12, 2, 3), Rect2(52, 9, 4, 1), Rect2(52, 11, 4, 1)]:
					_px(r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, ink)
				for r: Rect2 in [Rect2(50, 6, 2, 3), Rect2(56, 6, 2, 3), Rect2(50, 12, 2, 3), Rect2(56, 12, 2, 3), Rect2(52, 9, 4, 1), Rect2(52, 11, 4, 1)]:
					_px(r.position.x, r.position.y, r.size.x, r.size.y, red)
			"surprised":
				_px(53, 3, 4, 10, ink)
				_px(54, 4, 2, 8, Color("#ffd75e"))
				_px(53, 14, 4, 4, ink)
				_px(54, 15, 2, 2, Color("#ffd75e"))
			"sad":
				_px(53, 6, 3, 2, ink)
				_px(52, 8, 5, 6, ink)
				_px(53, 8, 3, 5, Color("#8fd3ff"))
				_px(54, 6, 1, 2, Color("#8fd3ff"))
			"embarrassed":
				var pink := Color("#ff7aa8", 0.9)
				for x: float in [20.0, 24.0, 38.0, 42.0]:
					_px(x, 36, 2, 1, pink)
					_px(x - 1, 37, 2, 1, pink)
			"happy":
				var gold := Color("#ffe38a")
				for c: Vector2 in [Vector2(54, 8), Vector2(8, 14)]:
					_px(c.x, c.y - 2, 1, 5, gold)
					_px(c.x - 2, c.y, 5, 1, gold)
