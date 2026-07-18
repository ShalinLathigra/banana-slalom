shader_type canvas_item;

uniform sampler2D noise;

varying vec4 modulate;

void vertex() {
	// Called for every vertex the material is visible on.
	modulate = COLOR;
}

void fragment() {
	// Called for every pixel the material is visible on.
	vec4 tex = texture(TEXTURE, UV);
	float t = pow(1.0 - tex.r, 4);
	vec2 uv = vec2(fract(UV.x - TIME), fract(UV.y + TIME * -0.1));
	float n = texture(noise, uv).r;
	COLOR = n * t * modulate;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
