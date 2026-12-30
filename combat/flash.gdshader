shader_type canvas_item;
uniform float flash = 0.0;
uniform bool white_scarf = false;
void fragment() {
	if (white_scarf) {
		// Separate crimson fabric from the warm skin and leather in Neil's original art.
		float red = COLOR.r - max(COLOR.g, COLOR.b);
		float cloth = smoothstep(0.095, 0.24, red) * (1.0 - smoothstep(0.32, 0.46, COLOR.g / max(COLOR.r, 0.01)));
		vec3 ivory = mix(vec3(0.40, 0.47, 0.55), vec3(1., 0.99, 0.93), smoothstep(0.15,0.86,COLOR.r));
		COLOR.rgb = mix(COLOR.rgb, ivory, cloth);
	}
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0,0.95,0.78),flash);
}
