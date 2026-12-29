shader_type canvas_item;
// Keep just the cyan weapon trail on the forward half of each knight frame.
void fragment() {
	float mask = smoothstep(0.2,0.55,COLOR.b-COLOR.r);
	mask *= smoothstep(0.49,0.66,fract(UV.x*8.0));
	COLOR = vec4(0.55,1.0,0.97,COLOR.a * mask * 0.56);
}
