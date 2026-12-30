shader_type canvas_item;
uniform float water_time;
void fragment(){
	float row = floor(UV.y*74.0);
	float phase = water_time*1.8+row*2.11;
	float x = UV.x+0.08*sin(phase)+0.1*cos(phase*0.41);
	float light = pow(max(0.0,cos(19.0*x+row*1.3)),8.0);
	float rim = 1.0-smoothstep(0.0,0.022,UV.y+0.008*sin(24.0*x+phase));
	vec3 deep = mix(vec3(0.16,0.39,0.46), vec3(0.022,0.09,0.13), smoothstep(0.0,0.40,UV.y));
	deep += (0.18*light+0.42*rim)*vec3(0.72,0.94,1.0);
	float channel = smoothstep(0.05,0.15,UV.x)*(1.0-smoothstep(0.86,0.95,UV.x));
	COLOR = vec4(deep,channel*0.94);
}
