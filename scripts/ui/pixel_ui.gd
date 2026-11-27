class_name PixelUi
extends RefCounted
## Styles for the 16 px reboot's 320x180 UI (dialogue box, HUD, pause and
## retry panels): the NeoPixel bitmap font (assets/fonts/neo_pixel.fnt,
## drawn by art_raw/scripts/build_pixel_font.py), 1 px ink borders and the
## same parchment / gold palette as UiStyle.

const FONT: FontFile = preload("res://assets/fonts/neo_pixel.fnt")
const FONT_SIZE: int = 10
const LINE: int = 10
const ICONS: Texture2D = preload("res://assets/ui/hud_16px_icons.png")
enum Icon { HEART_FULL, HEART_HALF, HEART_EMPTY, SOL, KEY_E, SKULL }

const NIGHT: Color = Color("#1e1b2e")
const NIGHT_SOFT: Color = Color("#2c2840")


## True when the game renders at the 16 px reboot's small view.
static func is_pixel_view(node: Node) -> bool:
	return node.get_viewport().get_visible_rect().size.y < 400.0


static func label(text: String = "", color: Color = UiStyle.INK, shadow: Color = Color(0, 0, 0, 0)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override(&"font", FONT)
	l.add_theme_font_size_override(&"font_size", FONT_SIZE)
	l.add_theme_color_override(&"font_color", color)
	l.add_theme_constant_override(&"line_spacing", 0)
	if shadow.a > 0.0:
		l.add_theme_color_override(&"font_shadow_color", shadow)
		l.add_theme_constant_override(&"shadow_offset_x", 1)
		l.add_theme_constant_override(&"shadow_offset_y", 1)
		l.add_theme_constant_override(&"shadow_outline_size", 0)
	l.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return l


## Hard-cornered 1 px panel with a lighter inner line (Minish-style box).
static func panel(fill: Color = UiStyle.PARCHMENT, border: Color = UiStyle.INK, margin: int = 4) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(0)
	box.anti_aliasing = false
	box.set_content_margin_all(margin)
	box.shadow_color = Color(UiStyle.INK, 0.5)
	box.shadow_size = 0
	box.shadow_offset = Vector2(1, 1)
	return box


static func icon(which: Icon) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = ICONS
	t.region = Rect2(int(which) * 10, 0, 10, 10)
	return t


static func text_width(text: String) -> float:
	return FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
