shader_type canvas_item;
// Crisp pixel-art dancing flame shader for Arthur's forge, torches & campfires.
// Snaps UV to pixel grid so flames match the 1x nearest pixel density of the world.

uniform vec2 pixel_size = vec2(24.0, 17.0);
uniform float intensity = 1.0;
uniform float speed = 5.5;
uniform bool firebox_backdrop = false;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	// Snap UV to crisp whole art pixels.
	vec2 uv = (floor(UV * pixel_size) + 0.5) / pixel_size;
	// y = 0 at bottom of firebox (top of logs), 1 at top of arch.
	float y = 1.0 - uv.y;
	float x = (uv.x - 0.5) * 2.0;

	// Stone arch cavity mask: straight vertical sides up to y = 0.55,
	// rounded arch ceiling at top so it fits inside the forge stone rim.
	float arch_y = max(0.0, (y - 0.52) / 0.48);
	bool inside_arch = (x * x + arch_y * arch_y) <= 1.04;
	if (firebox_backdrop && !inside_arch) {
		discard;
	}

	// Rising turbulent wobble.
	float t = TIME * speed;
	float sway = sin(y * 5.0 - t * 1.3) * 0.14 * y;
	float n1 = noise(vec2((uv.x + sway) * 5.5, y * 4.0 - t * 0.9));
	float n2 = noise(vec2((uv.x - sway) * 9.0, y * 6.5 - t * 1.4));
	float n = n1 * 0.65 + n2 * 0.35;

	// Taper flame cleanly into dancing tongues toward top.
	float width = mix(0.82, 0.16, pow(y, 0.85));
	float shape = 1.0 - abs(x + sway) / max(width, 0.05);
	float glow_mult = clamp(intensity, 0.75, 1.3);
	float heat = (shape * 0.72 + n * 0.58 - y * 0.55) * glow_mult;

	if (heat < 0.26 || y > 0.94) {
		if (!firebox_backdrop) {
			discard;
		} else {
			// Warm flickering dark soot/ember firebox wall covering the static
			// painted flame underneath, feathering gently at the bottom into the logs.
			float bg_glow = clamp((1.0 - y * 0.72) * (1.0 - abs(x) * 0.35) * glow_mult, 0.0, 1.0);
			vec3 soot = vec3(0.28, 0.08, 0.05);
			vec3 ember = vec3(0.64, 0.19, 0.07);
			vec3 wall = mix(soot, ember, bg_glow * 0.85 + n1 * 0.15);
			float bottom_fade = smoothstep(0.0, 0.18, y);
			COLOR = vec4(wall, bottom_fade);
		}
	} else {
		vec3 col_outer  = vec3(0.82, 0.20, 0.09); // deep crimson-orange edge
		vec3 col_orange = vec3(0.98, 0.45, 0.12); // warm forge orange
		vec3 col_gold   = vec3(1.00, 0.78, 0.22); // bright golden flame
		vec3 col_core   = vec3(1.00, 0.96, 0.72); // hot cream-white heart

		vec3 c = col_outer;
		if (heat > 0.72) {
			c = col_core;
		} else if (heat > 0.54) {
			c = col_gold;
		} else if (heat > 0.38) {
			c = col_orange;
		}
		COLOR = vec4(c, 1.0);
	}
}
