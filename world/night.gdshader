shader_type canvas_item;
render_mode unshaded;
uniform bool painted_moon = false;
uniform float softness : hint_range(0.0, 3.0) = 0.94;
uniform float exposure : hint_range(0.1, 1.0) = 0.68;

void fragment() {
	vec2 r = TEXTURE_PIXEL_SIZE * softness;
	vec4 c = texture(TEXTURE, UV) * 0.28;
	c += (texture(TEXTURE, UV + r) + texture(TEXTURE, UV - r)
		+ texture(TEXTURE, UV + vec2(r.x,-r.y)) + texture(TEXTURE, UV + vec2(-r.x,r.y))) * 0.18;
	// The middle valley already contains a full moon. Continue the cloud bank across it.
	if (painted_moon) {
		vec2 local = UV / TEXTURE_PIXEL_SIZE - vec2(1566.0,172.0);
		float mask = 1.0-smoothstep(76.,132.,length(local*vec2(0.9,1.2)));
		vec2 cloud = UV - vec2(566.,8.)*TEXTURE_PIXEL_SIZE;
		c = mix(c,texture(TEXTURE,cloud),mask);
	}
	float leaf = smoothstep(0.01,0.18,c.g - max(c.r,c.b));
	float lantern = smoothstep(0.10,0.5,c.r - c.b)*smoothstep(0.0,0.14,c.r-c.g);
	vec3 night = c.rgb * vec3(0.81, 0.93, 1.10) * exposure * (1.0 - 0.38*leaf);
	night += vec3(0.007,0.019,0.045);
	COLOR = vec4(mix(night, c.rgb * 0.87, lantern), c.a);
}
