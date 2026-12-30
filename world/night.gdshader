shader_type canvas_item;
render_mode unshaded;
uniform bool is_valley = false;
uniform sampler2D ridge : filter_linear, repeat_disable;
uniform float bank_y;
uniform float edge_fade;
uniform float softness : hint_range(0.0, 3.0) = 0.94;
uniform float exposure : hint_range(0.1, 1.0) = 0.68;

void fragment() {
	vec2 r = TEXTURE_PIXEL_SIZE * softness;
	vec4 c = texture(TEXTURE, UV) * 0.28;
	c += (texture(TEXTURE, UV + r) + texture(TEXTURE, UV - r)
		+ texture(TEXTURE, UV + vec2(r.x,-r.y)) + texture(TEXTURE, UV + vec2(-r.x,r.y))) * 0.18;
	if (is_valley) {
		float y = UV.y / TEXTURE_PIXEL_SIZE.y;
		float crest = texture(ridge,vec2(UV.x,0.5)).r / TEXTURE_PIXEL_SIZE.y;
		c.a *= smoothstep(crest-edge_fade,crest-3.,y);
		// The old lower ridge lies below the new shoreline.
		c.a *= 1.-smoothstep(bank_y,bank_y+2.,y);
		c.rgb = mix(c.rgb,vec3(0.09,0.33,0.41),0.55*smoothstep(bank_y-26.,bank_y,y));
	}
	float leaf = smoothstep(0.01,0.18,c.g - max(c.r,c.b));
	float lantern = smoothstep(0.10,0.5,c.r - c.b)*smoothstep(0.0,0.14,c.r-c.g);
	vec3 night = c.rgb * vec3(0.81, 0.93, 1.10) * exposure * (1.0 - 0.38*leaf);
	night += vec3(0.007,0.019,0.045);
	COLOR = vec4(mix(night, c.rgb * 0.87, lantern), c.a);
}
