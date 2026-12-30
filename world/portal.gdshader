shader_type canvas_item;
uniform sampler2D pulse : filter_linear, repeat_disable;
uniform float fps : hint_range(1.0, 20.0) = 9.0;
float sample_frame(vec2 p, float frame) {
	return texture(pulse, vec2((clamp(p.x,0.03,0.97)+mod(frame,6.0))/6.0, clamp(p.y,0.02,0.98))).r;
}
void fragment(){
	vec2 p = (UV - vec2(0.50,0.55)) * vec2(2.16,1.46);
	float radius = length(p);
	float surface = (1.0-smoothstep(0.38,0.5,radius))*smoothstep(0.05,0.27,COLOR.g-COLOR.r);
	float t = TIME * fps;
	float ripple = mix(sample_frame(p+0.5,floor(t)),sample_frame(p+0.5,floor(t)+1.0),fract(t));
	vec2 flow = vec2(sin(p.y*32.0+TIME*4.0), cos(p.x*29.0-TIME*3.0));
	COLOR.rgb = mix(COLOR.rgb, texture(TEXTURE,UV+flow*(0.006+0.01*ripple)).rgb, surface);
	COLOR.rgb += surface*(ripple*0.40+0.12*sin(43.0*radius-TIME*5.0))*vec3(0.55,0.87,0.92);
}
