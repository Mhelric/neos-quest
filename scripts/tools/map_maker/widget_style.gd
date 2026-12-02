extends RefCounted
## The shared look of the map maker's widgets (sprite browser, minimap, inspector, help
## overlay): the dark palette the maker uses, rounded panels, button styles and a star icon.

const PANEL := Color(0.1451, 0.1333, 0.1961)    # #252232, the maker's panel colour
const DARK := Color(0.0824, 0.0745, 0.1098)     # #15131c
const CARD := Color(0.1765, 0.1647, 0.2392)     # #2d2a3d
const HOVER := Color(0.2275, 0.2118, 0.3216)    # #3a3652
const BORDER := Color(0.2314, 0.2078, 0.3137)   # #3b3550
const GOLD := Color(1.0, 0.8235, 0.3529)        # #ffd25a
const GOLD_DARK := Color(0.8392, 0.5961, 0.2196)  # #d69838
const TEAL := Color(0.4235, 0.6902, 0.8706)     # #6cb0de
const TEXT := Color(0.8863, 0.9216, 0.9608)     # #e2ebf5
const DIM := Color(0.6039, 0.6667, 0.7686)      # #9aaac4
const BACKDROP := Color(0.3098, 0.4784, 0.2863)  # a calm ground tone sprites are judged on

static var _stars: Dictionary = {}


## A rounded flat box. `margin` is the inner padding on every side.
static func box(bg: Color, radius: int = 6, border: Color = Color(0, 0, 0, 0), border_width: int = 0,
		margin: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(border_width)
	sb.border_color = border
	sb.set_content_margin_all(margin)
	return sb


## Gives a button the maker's look. `toggled_look` makes the pressed state read as "selected".
static func style_button(b: BaseButton, margin_x: int = 8, margin_y: int = 4) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", _button_box(CARD, BORDER, margin_x, margin_y))
	b.add_theme_stylebox_override("hover", _button_box(HOVER, BORDER, margin_x, margin_y))
	b.add_theme_stylebox_override("pressed", _button_box(HOVER, GOLD, margin_x, margin_y))
	b.add_theme_stylebox_override("hover_pressed", _button_box(HOVER, GOLD, margin_x, margin_y))
	b.add_theme_stylebox_override("disabled", _button_box(PANEL, BORDER, margin_x, margin_y))
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", GOLD)
	b.add_theme_color_override("font_hover_pressed_color", GOLD)
	b.add_theme_color_override("font_disabled_color", DIM.darkened(0.35))


static func _button_box(bg: Color, border: Color, mx: int, my: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = box(bg, 5, border, 1, 4)
	sb.content_margin_left = mx
	sb.content_margin_right = mx
	sb.content_margin_top = my
	sb.content_margin_bottom = my
	return sb


static func label(text: String, size: int = 13, colour: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	return l


## Styles a SpinBox / LineEdit / TextEdit input the same way.
static func style_input(c: Control) -> void:
	for state: String in ["normal", "focus", "read_only"]:
		c.add_theme_stylebox_override(state, box(DARK, 4, GOLD if state == "focus" else BORDER, 1, 4))
	c.add_theme_color_override("font_color", TEXT)


## A 16 px tick box (the default theme's one vanishes on the dark panels). Cached.
static func check_icon(checked: bool) -> ImageTexture:
	var key: String = "check_%s" % checked
	if _stars.has(key):
		return _stars[key]
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in 16:
		for x: int in 16:
			var edge: bool = x < 1 or y < 1 or x > 14 or y > 14
			var corner: bool = (x < 2 or x > 13) and (y < 2 or y > 13)
			if corner:
				continue
			img.set_pixel(x, y, GOLD if (edge and checked) else (DIM if edge else DARK))
	if checked:
		for p: Vector2i in [Vector2i(4, 8), Vector2i(5, 9), Vector2i(6, 10), Vector2i(7, 9), Vector2i(8, 8), Vector2i(9, 7), Vector2i(10, 6), Vector2i(11, 5)]:
			img.set_pixel(p.x, p.y, GOLD)
			img.set_pixel(p.x, p.y + 1, GOLD)
	var tex := ImageTexture.create_from_image(img)
	_stars[key] = tex
	return tex


## A small 5-point star (14 px by default), filled gold or an empty outline. Cached.
static func star_icon(filled: bool, px: int = 14) -> ImageTexture:
	var key: String = "%s_%d" % [filled, px]
	if _stars.has(key):
		return _stars[key]
	var img := Image.create(px, px, false, Image.FORMAT_RGBA8)
	var centre := Vector2(px / 2.0, px / 2.0 + 0.4)
	var outer: float = px * 0.48
	var inner: float = outer * 0.45
	var pts := PackedVector2Array()
	for i: int in 10:
		var r: float = outer if i % 2 == 0 else inner
		var a: float = -PI / 2.0 + i * PI / 5.0
		pts.append(centre + Vector2(cos(a), sin(a)) * r)
	var core := PackedVector2Array()
	for p: Vector2 in pts:
		core.append(centre + (p - centre) * 0.62)
	for y: int in px:
		for x: int in px:
			var p := Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(p, pts):
				continue
			if filled:
				img.set_pixel(x, y, GOLD if Geometry2D.is_point_in_polygon(p, core) else GOLD_DARK)
			elif not Geometry2D.is_point_in_polygon(p, core):
				img.set_pixel(x, y, DIM)
	var tex := ImageTexture.create_from_image(img)
	_stars[key] = tex
	return tex
