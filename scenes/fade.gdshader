shader_type canvas_item;

uniform float t: hint_range(0, 1, 0.01);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	COLOR = smoothstep(t-.01, t+.01, tex.r) * vec4(0,0,0,1.0);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
