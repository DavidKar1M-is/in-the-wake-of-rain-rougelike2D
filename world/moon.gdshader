shader_type canvas_item;
render_mode unshaded;
#include "res://world/clouds.gdshaderinc"
uniform float radius = 43.0;
uniform vec2 halo_size = vec2(205.,136.);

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
	// Use the distance from the rim to the outer ellipse in this direction.
	float outer = d / max(length(p / halo_size), 0.0001);
	float t = clamp((d-radius)/max(outer-radius,1.),0.,1.);
	float halo = (1.-smoothstep(0.,1.,t))*exp(-1.75*t);
	float y = UV.y*720.;
	float grain = noise2(p/2.0)*0.011 + noise2(p/32.0)*0.016;
	vec3 sky = mix(vec3(0.004,0.055,0.116),vec3(0.045,0.268,0.364),smoothstep(0.,345.,y));
	vec3 atmosphere = sky + vec3(0.21,0.66,0.59)*halo + grain;
	float maria = noise2(p/12.)*0.53 + noise2(p/5.)*0.28 + noise2(p/2.)*0.19;
	vec3 moon = mix(vec3(0.49,0.84,0.79),vec3(0.91,1.,0.90),smoothstep(0.18,0.75,maria));
	moon += vec3(0.09,0.06,0.05)*smoothstep(radius-4.,radius,d);
	float cover = cloud_cover(UV*vec2(1280.,720.));
	vec3 clouds = sky + vec3(0.077,0.174,0.195) + vec3(0.12,0.26,0.23)*halo;
	COLOR = vec4(mix(mix(atmosphere,moon,disc), clouds, cover*0.89),1.);
}
