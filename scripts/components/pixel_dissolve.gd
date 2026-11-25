class_name PixelDissolve
extends RefCounted
## Pixel-break death effect for any CanvasItem (Sprite2D, AnimatedSprite2D):
##     var tween := PixelDissolve.play(body_sprite, 0.6)
##     tween.tween_callback(queue_free)
## The returned tween runs on the item; chain more steps onto it.

const SHADER: Shader = preload("res://resources/shaders/pixel_dissolve.gdshader")


static func play(item: CanvasItem, duration: float = 0.6, flash: Color = Color.WHITE) -> Tween:
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter(&"progress", 0.0)
	mat.set_shader_parameter(&"flash_color", flash)
	item.material = mat
	var tween: Tween = item.create_tween()
	tween.tween_method(func(v: float) -> void: mat.set_shader_parameter(&"progress", v), 0.0, 1.0, duration)
	return tween
