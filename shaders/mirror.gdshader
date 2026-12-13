shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

void fragment() {
	COLOR = texture(screen_texture, vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y));
}