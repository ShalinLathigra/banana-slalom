shader_type canvas_item;

uniform sampler2D danger_pattern;
uniform sampler2D gradient_pattern;
uniform sampler2D noise;

varying vec4 modulate;
void vertex() {
	modulate = COLOR;
	// Called for every vertex the material is visible on.
}

void fragment() {
	float grad = texture(gradient_pattern, vec2(UV.x, 1.0-UV.y) * (8.0 + sin(TIME) * 2.0)).r;
	float a = texture(danger_pattern, fract(UV * 8.0)).r;
	float n = texture(noise, fract(UV + vec2(TIME * 0.2, cos(TIME) * 0.6))).r;
	COLOR = vec4(modulate.rgb, grad * a * n);
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
