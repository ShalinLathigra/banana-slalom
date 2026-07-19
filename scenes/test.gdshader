shader_type canvas_item;

varying vec4 modulate;
void vertex() {
	// Called for every vertex the material is visible on.
	modulate = COLOR;
}

void fragment() {
	// Called for every pixel the material is visible on.
	vec4 tex = texture(TEXTURE, fract(vec2(UV.x * 36.0 + TIME, UV.y * 5.0)));
	COLOR = modulate * tex.r * (1.0 - UV.y * 3.0);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
