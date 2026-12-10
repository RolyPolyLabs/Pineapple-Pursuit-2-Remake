shader_type canvas_item;
// hue: 0 to 1 colour shift. brightness: -1 black to 1 white. grey: 0 or 1.

uniform float hue = 0.0;
uniform float brightness = 0.0;
uniform float grey = 0.0;

vec3 shift_hue(vec3 c, float amount) {
	const vec3 k = vec3(0.57735);
	float a = amount * TAU;
	return c * cos(a) + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - cos(a));
}

void fragment() {
	vec4 c = COLOR;
	c.rgb = shift_hue(c.rgb, hue);
	c.rgb = mix(c.rgb, vec3(min(c.r, min(c.g, c.b))), grey);
	c.rgb = clamp(c.rgb + vec3(brightness), 0.0, 1.0);
	COLOR = c;
}
