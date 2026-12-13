shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float pixel_size = 1.0;

void fragment() {
	vec2 cell = pixel_size * SCREEN_PIXEL_SIZE;
	vec2 uv = (floor(SCREEN_UV / cell) + 0.5) * cell;
	COLOR = texture(screen_texture, uv);
}