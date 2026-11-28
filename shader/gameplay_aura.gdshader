
shader_type canvas_item;

uniform float aura_intensity : hint_range(0.0, 3.0) = 1.0;
uniform vec3 gold_color : source_color = vec3(1.0, 0.65, 0.05);
uniform float glow_width : hint_range(0.001, 0.05) = 0.011;
uniform float energy_speed : hint_range(0.1, 2.0) = 0.45;
uniform float aura_time = 0.0;


// DISTANCE FROM A POINT TO A LINE SEGMENT
float segment_distance(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;

	float t = clamp(
		dot(p - a, ab) / dot(ab, ab),
		0.0,
		1.0
	);

	return length((p - (a + t * ab)) * vec2(1280.0, 720.0));
}


void fragment() {
	// NORMALIZED POLYGON EDGE POSITIONS
	vec2 left_top = vec2(460.0 / 1280.0, 40.0 / 720.0);
	vec2 left_bottom = vec2(229.0 / 1280.0, 1.0);

	vec2 right_top = vec2(820.0 / 1280.0, 40.0 / 720.0);
	vec2 right_bottom = vec2(1051.0 / 1280.0, 1.0);


	// EDGE DISTANCES
	float left_distance = segment_distance(UV, left_top, left_bottom);
	float right_distance = segment_distance(UV, right_top, right_bottom);


	// GOLDEN GLOW
	float left_glow = exp(
		-pow(left_distance / (glow_width * 1280.0), 2.0)
	);

	float right_glow = exp(
		-pow(right_distance / (glow_width * 1280.0), 2.0)
	);


	// POSITION ALONG EDGES
	vec2 left_direction = left_bottom - left_top;
	vec2 right_direction = right_bottom - right_top;

	float left_t = clamp(
		dot(UV - left_top, left_direction) / dot(left_direction, left_direction),
		0.0,
		1.0
	);

	float right_t = clamp(
		dot(UV - right_top, right_direction) / dot(right_direction, right_direction),
		0.0,
		1.0
	);


	// RISING ENERGY WITH LONGER TRAILS
	float energy_position = 1.0 - fract(aura_time * energy_speed);

	float left_energy = exp(
		-pow((left_t - energy_position) / 0.22, 2.0)
	);

	float right_energy = exp(
		-pow((right_t - energy_position) / 0.22, 2.0)
	);


	// COMBINE GLOW AND ENERGY
	float left_aura = left_glow * (0.25 + left_energy * 0.55);
	float right_aura = right_glow * (0.25 + right_energy * 0.55);

	float aura = max(left_aura, right_aura);


	// FINAL OUTPUT
	float alpha = clamp(
		aura * aura_intensity * 0.85,
		0.0,
		1.0
	);

	COLOR = vec4(gold_color, alpha);
}
