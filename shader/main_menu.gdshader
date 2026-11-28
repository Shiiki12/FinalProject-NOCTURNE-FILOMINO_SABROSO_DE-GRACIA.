shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(1.0, 1.0, 1.0, 0.8);
uniform float glow_strength : hint_range(0.0, 2.0) = 1.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	COLOR = vec4(
		glow_color.rgb,
		tex.a * glow_color.a * glow_strength
	);
}