shader_type canvas_item;
// Enemy death: the sprite flashes, gets chunkier (1 -> 2 -> 4 -> 8 texel
// blocks) and its blocks blink out in random order. Driven by `progress`
// 0..1 (see scripts/components/pixel_dissolve.gd). Block sizes are powers of
// two, so blocks never cross a 64x64 atlas cell edge.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float block = exp2(floor(clamp(progress, 0.0, 0.999) * 4.0));
	vec2 texel = UV / TEXTURE_PIXEL_SIZE;
	vec2 cell = floor(texel / block);
	vec2 uv = (cell + 0.5) * block * TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, uv);
	// Each block disappears at a random moment; bigger blocks go last.
	float t = hash(cell + block * 17.0);
	if (t < progress * 1.15 - 0.1) {
		discard;
	}
	// White flash at the start, fading as it breaks up.
	float flash = clamp(1.0 - progress * 3.0, 0.0, 1.0);
	c.rgb = mix(c.rgb, flash_color.rgb, flash * 0.85);
	COLOR = c * COLOR;
}
