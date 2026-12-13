shader_type canvas_item;
// Blocky pixels and a slight bulge. Change the values every frame for a "boiling" look.

uniform float pixel_size = 1.0;  // In texture pixels. 1 means no change.
uniform float bulge = 0.0;       // 0 means no bulge.

void fragment() {
	vec2 uv = UV;
	vec2 v = uv - 0.5;
	uv = 0.5 + v * (1.0 - bulge * dot(v, v));
	vec2 cells = 1.0 / TEXTURE_PIXEL_SIZE / pixel_size;
	uv = (floor(uv * cells) + 0.5) / cells;
	COLOR = texture(TEXTURE, uv) * COLOR;
}