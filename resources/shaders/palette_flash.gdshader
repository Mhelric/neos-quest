shader_type canvas_item;
// GBA-style palette-slot hit flash: snaps dark #1b1926 outlines toward cool ice-blue
// and interior tones toward bright cream/white when `flash_amount > 0`.
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 outline_flash_color : source_color = vec4(0.839, 0.953, 1.0, 1.0); // #d6f3ff
uniform vec4 fill_flash_color : source_color = vec4(1.0, 0.941, 0.659, 1.0);   // #fff0a8
uniform vec4 hi_flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);         // #ffffff

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	if (c.a > 0.01 && flash_amount > 0.01) {
		float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		vec3 target = lum < 0.16 ? outline_flash_color.rgb
			: (lum > 0.65 ? hi_flash_color.rgb : fill_flash_color.rgb);
		c.rgb = mix(c.rgb, target, flash_amount);
	}
	COLOR = c;
}
