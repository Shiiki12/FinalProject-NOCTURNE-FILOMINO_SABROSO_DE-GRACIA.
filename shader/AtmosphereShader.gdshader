shader_type canvas_item;

uniform float atmosphere_intensity : hint_range(0.0, 2.0) = 0.80;
uniform vec3 atmosphere_color : source_color = vec3(0.10, 0.14, 0.30);
uniform float effect_time = 0.0;

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);

	f = f * f * (3.0 - 2.0 * f);

	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);

	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv = UV;

	vec2 movement = vec2(
		effect_time * 0.075,
		-effect_time * 0.038
	);

	float mist1 = noise(uv * vec2(5.0, 3.0) + movement);
	float mist2 = noise(uv * vec2(9.0, 6.0) - movement * 1.1);

	float mist = (mist1 * 0.65 + mist2 * 0.35);

	mist = smoothstep(0.35, 0.75, mist);

	float alpha = mist * atmosphere_intensity * 1.5;
	alpha = clamp(alpha, 0.0, 0.85);

	COLOR = vec4(atmosphere_color, alpha);
}