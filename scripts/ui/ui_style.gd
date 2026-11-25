class_name UiStyle
extends RefCounted
## Shared palette and widget styles for the HUD, Ari's speech bubble and
## menus, so all UI speaks the same visual language (ink outline, warm
## parchment, dawn gold, starlight aqua).

const INK: Color = Color("#181822")
const INK_SOFT: Color = Color("#2a2a3a")
const PARCHMENT: Color = Color("#f6ecd6")
const PARCHMENT_SHADE: Color = Color("#e2d2b0")
const GOLD: Color = Color("#e8b04a")
const GOLD_DARK: Color = Color("#9c6a22")
const AQUA: Color = Color("#7fe3e8")
const IRON: Color = Color("#2d3040")
const IRON_LIGHT: Color = Color("#4a4f66")
const IRON_HIGHLIGHT: Color = Color("#7d84a3")
const RUBY: Color = Color("#e0404f")


## Chunky pixel-style panel: hard corners, thick ink border, inner gold line
## is drawn by callers that want it.
static func panel(fill: Color = PARCHMENT, border: Color = INK, border_px: int = 4) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(border_px)
	box.set_corner_radius_all(0)
	box.anti_aliasing = false
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 14
	box.content_margin_bottom = 14
	box.shadow_color = Color(INK, 0.45)
	box.shadow_size = 0
	box.shadow_offset = Vector2(6, 6)
	return box


static func label(text: String = "", size: int = 28, color: Color = INK, outline: Color = Color(0, 0, 0, 0), outline_px: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override(&"font_size", size)
	l.add_theme_color_override(&"font_color", color)
	if outline_px > 0:
		l.add_theme_color_override(&"font_outline_color", outline)
		l.add_theme_constant_override(&"outline_size", outline_px)
	return l


## Region of a horizontal strip sheet as an AtlasTexture.
static func cell(sheet: Texture2D, col: int, size: Vector2i, row: int = 0) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = sheet
	t.region = Rect2(col * size.x, row * size.y, size.x, size.y)
	return t
