shader_type canvas_item;
uniform bool arch = false;
uniform vec2 lamp;
void fragment(){
	vec2 d = (UV-lamp)*vec2(1.78,1.0);
	float pulse = 0.85+0.08*sin(6.0*TIME)+0.05*sin(11.0*TIME);
	COLOR.rgb += vec3(1.0,0.45,0.1)*exp(-15.0*length(d))*pulse*0.24;
	if(arch){
		float seam = UV.x + 0.005*sin(51.0*UV.y)+0.004*cos(29.0*UV.y);
		COLOR.a *= smoothstep(0.005,0.037,seam);
		COLOR.rgb *= 0.43+0.57*smoothstep(0.009,0.08,seam);
		float mist = 0.5+0.25*sin(10.0*UV.x+TIME*0.52+UV.y*14.0)+0.25*cos(22.0*UV.x+TIME*0.4-UV.y*32.0);
		COLOR.rgb += vec3(0.06,0.11,0.13)*mist*smoothstep(0.42,0.83,UV.y)*smoothstep(0.20,0.48,UV.x);
	}
}
