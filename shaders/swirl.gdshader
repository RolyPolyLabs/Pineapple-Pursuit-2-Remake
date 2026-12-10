shader_type canvas_item;
// Twists a picture around its middle.

uniform float twist = -1.75;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 o = UV - 0.5;
	float f = max(1.0 - length(o) / 0.5, 0.0);
	float a = twist * f * f;
	COLOR = texture(TEXTURE, mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))) * o + 0.5) * tint;
}
