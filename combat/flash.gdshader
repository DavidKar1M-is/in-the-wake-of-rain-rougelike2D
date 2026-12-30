shader_type canvas_item;
uniform float flash = 0.0;
uniform bool white_scarf = false;
uniform float breath = 0.0;
uniform bool blink = false;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	// Only the upper body breathes. Use the same stationary boots even while blinking.
	if (white_scarf && (abs(breath) > 0.001 || blink)) {
		vec2 uv = UV;
		float row = UV.y / TEXTURE_PIXEL_SIZE.y;
		uv.y += breath * TEXTURE_PIXEL_SIZE.y * (1.0 - smoothstep(114.0, 235.0, row));
		if (blink && row > 117.0) {
			uv.x -= 362.0 * TEXTURE_PIXEL_SIZE.x;
		}
		COLOR = texture(TEXTURE, uv) * tint;
	}
	if (white_scarf) {
		// Separate crimson fabric from the warm skin and leather in Neil's original art.
		float red = COLOR.r - max(COLOR.g, COLOR.b);
		float cloth = smoothstep(0.095, 0.24, red) * (1.0 - smoothstep(0.32, 0.46, COLOR.g / max(COLOR.r, 0.01)));
		vec3 ivory = mix(vec3(0.40, 0.47, 0.55), vec3(1., 0.99, 0.93), smoothstep(0.15,0.86,COLOR.r));
		COLOR.rgb = mix(COLOR.rgb, ivory, cloth);
	}
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0,0.95,0.78),flash);
}
