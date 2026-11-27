shader_type canvas_item;
// Gentle height-weighted wind sway + touch bending for AtlasProp sprites.
// AtlasProp places the sprite foot at local VERTEX.y = 0 and the top at -sprite_height,
// so using VERTEX.y works cleanly even with AtlasTexture sub-regions.

uniform float sprite_height = 48.0;
uniform float sway_amount = 1.6;
uniform float sway_speed = 1.8;
uniform float phase = 0.0;
uniform float bend = 0.0;

void vertex() {
	float h = clamp(-VERTEX.y / max(sprite_height, 1.0), 0.0, 1.0);
	float weight = h * h;
	float wind = sin(TIME * sway_speed + phase) * sway_amount;
	VERTEX.x += (wind + bend) * weight;
}
