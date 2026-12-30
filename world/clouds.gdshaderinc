// Sample the unbroken band of painted clouds above the tallest spire.
// The last 260 pixels overlap the first 260, so the loop has no visible seam.
uniform sampler2D cloud_source : source_color, filter_linear, repeat_disable;
uniform vec2 cloud_offset;
uniform vec2 center;

float cloud_band(float x, float y) {
	if (y <= 0.0 || y >= 126.0) { return 0.0; }
	float u = mod(x,3360.);
	float g = texture(cloud_source,vec2(u,y)/vec2(3620.,620.)).g;
	if (u < 260.) {
		float end = texture(cloud_source,vec2(u+3360.,y)/vec2(3620.,620.)).g;
		g = mix(end,g,smoothstep(0.,260.,u));
	}
	float edge = smoothstep(0.,14.,y) * (1.-smoothstep(104.,126.,y));
	return edge * smoothstep(0.32,0.78,g);
}

float cloud_cover(vec2 p) {
	float high = cloud_band(p.x*0.75 + cloud_offset.x, p.y*0.78 + 16.);
	float low = cloud_band(2380. - p.x*0.62 - cloud_offset.y, (p.y-68.)*0.72);
	return clamp(high*0.82 + low*0.74,0.,1.);
}
