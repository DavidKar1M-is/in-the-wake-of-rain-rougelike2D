shader_type canvas_item;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;

void fragment() {
	float y = UV.y;
	float row = floor(y * 55.0);
	float ripple = sin(row * 81.1 + TIME * 2.0) + sin(row * 17.3 - TIME);
	float wave = sin(SCREEN_UV.x * 83.0 + ripple * 3.0 + TIME);
	vec2 sample_uv = SCREEN_UV;
	sample_uv.y -= y * 262.0 * SCREEN_PIXEL_SIZE.y;
	sample_uv.x += (ripple + wave) * (0.002 + y * 0.01);
	vec3 reflection = texture(scene, sample_uv).rgb;
	vec3 water = mix(vec3(0.01,0.16,0.21),vec3(0.013,0.058,0.12),y);
	water += reflection * (0.58 - 0.32 * y);
	water += vec3(0.35,0.82,0.85) * smoothstep(0.91,1.0,wave) * max(0.0, ripple - 0.8);
	water += vec3(0.28,0.62,0.61) * (1.0 - smoothstep(0.0,0.023,y));
	COLOR = vec4(water,0.86);
}
