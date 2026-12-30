shader_type canvas_item;
render_mode unshaded;
uniform float water_time;
#include "res://world/clouds.gdshaderinc"
uniform float moon_visible;
uniform float flow_speed : hint_range(0.1, 3.0) = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(23.87, 77.15))) * 43758.54);
}

void fragment() {
	// UV is local to the canal. Neither camera motion nor the player drives the ripples.
	float t = water_time * flow_speed;
	float x = UV.x * 15720.0;
	float y = UV.y;
	float row = floor(y * 52.0);
	float phase = hash(vec2(row, 3.0)) * 6.283;
	float drift = sin(t * 1.5 + phase) * 6.0 + t * 4.0;
	float sparkle = sin((x + drift) * 0.112 + phase + t) * 0.5 + 0.5;
	float broken = hash(vec2(floor((x + drift) / 6.0), row));
	float glint = smoothstep(0.48, 0.98, sparkle * 0.73 + broken * 0.51);
	float highlight = pow(max(0.0, sin(x * 0.015 + 0.14 * sin(phase + t))), 16.0);
	vec3 deep = mix(vec3(0.017, 0.193, 0.244), vec3(0.006, 0.079, 0.126), y);
	vec3 reflections = mix(vec3(0.035, 0.37, 0.4), vec3(0.97, 0.65, 0.23), highlight);
	deep += reflections * glint * (0.86 - y * 0.55) * (0.44 + 0.56 * sin(phase + t * 1.7));
	deep += vec3(0.24, 0.54, 0.54) * (1.0 - smoothstep(0.002, 0.018, y));
	float distance_x = abs(SCREEN_UV.x-center.x/1280.0 + 0.016*sin(phase+t));
	float path = 1.0-smoothstep(0.,0.075+0.055*y,distance_x);
	if (path > 0. && moon_visible > 0.) {
		float cloud_light = 1. - 0.89*cloud_cover(center);
		deep += vec3(0.48,0.86,0.75)*path*moon_visible*cloud_light*glint*glint*(0.25+0.65*broken);
	}
	COLOR = vec4(deep, 0.89);
}
