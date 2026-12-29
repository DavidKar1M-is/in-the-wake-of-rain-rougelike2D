shader_type canvas_item;
uniform float flash = 0.0;
void fragment() {
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0,0.95,0.78),flash);
}
