class_name ShadowTexture
extends RefCounted
## Soft pixel ellipse used as a ground shadow under enemies and projectiles.

const COLOR: Color = Color("#181822", 0.35)

static var _cache: Dictionary[Vector2i, Texture2D] = {}


static func get_ellipse(size: Vector2i) -> Texture2D:
	if _cache.has(size):
		return _cache[size]
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var r: Vector2 = Vector2(size) / 2.0
	for y: int in size.y:
		for x: int in size.x:
			var d: Vector2 = (Vector2(x, y) + Vector2(0.5, 0.5) - r) / r
			if d.length_squared() <= 1.0:
				img.set_pixel(x, y, COLOR)
	var tex := ImageTexture.create_from_image(img)
	_cache[size] = tex
	return tex
