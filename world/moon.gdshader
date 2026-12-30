shader_type canvas_item;
render_mode unshaded;
uniform vec2 center;
uniform float radius = 43.0;
uniform float halo_size = 155.0;

float noise2(vec2 p) {
	vec2 a = floor(p);
	vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(p));
	vec4 k = dot(a,vec2(1.0,79.0)) + vec4(0.0,1.0,79.0,80.0);
	vec4 v = fract(sin(k)*13653.54);
	return mix(mix(v.x,v.y,f.x),mix(v.z,v.w,f.x),f.y);
}
void fragment() {
	vec2 p = UV * vec2(1280.,720.) - center;
	float d = length(p);
	float disc = 1.0-smoothstep(radius-1.0,radius+0.8,d);
	float halo = exp(-max(d-radius,0.)*4.0/halo_size);
	float haze = (1.-smoothstep(0.0,350.,UV.y*720.))*0.55;
	vec3 sky = vec3(0.004,0.022,0.075);
	vec3 glow = vec3(0.23,0.8,0.81);
	float alpha = haze + (1.0-haze)*halo*0.8;
	vec3 atmosphere = mix(sky,glow,halo*0.77);
	float maria = noise2(p/12.)*0.53 + noise2(p/5.)*0.28 + noise2(p/2.)*0.19;
	vec3 moon = mix(vec3(0.49,0.84,0.79),vec3(0.91,1.,0.90),smoothstep(0.18,0.75,maria));
	moon += vec3(0.09,0.06,0.05)*smoothstep(radius-4.,radius,d);
	COLOR = vec4(mix(atmosphere, moon, disc),mix(alpha,1.0,disc));
}
