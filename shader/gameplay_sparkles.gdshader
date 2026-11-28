
shader_type canvas_item;

uniform float sparkle_intensity : hint_range(0.0, 3.0) = 0.0;

uniform vec3 gold_color : source_color = vec3(1.0, 0.65, 0.05);
uniform vec3 white_color : source_color = vec3(1.0, 1.0, 1.0);

uniform float effect_time = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

void fragment() {
    vec2 grid = UV * vec2(48.0, 27.0);
    vec2 cell = floor(grid);
    vec2 local = fract(grid) - 0.5;

    // STAR SPAWNING
    float cycle_time = 0.67;
    float cycle = floor(effect_time / cycle_time);
    float cycle_progress = fract(effect_time / cycle_time);

    float current_seed = hash21(
        cell + vec2(cycle * 17.0, cycle * 31.0)
    );

    float previous_seed = hash21(
        cell + vec2((cycle - 1.0) * 17.0,
                    (cycle - 1.0) * 31.0)
    );

    // STAR VISIBILITY
    float current_visible = step(0.99, current_seed);
    float previous_visible = step(0.99, previous_seed);

    float current_fade = smoothstep(0.0, 0.25, cycle_progress);
    float previous_fade = 1.0 - smoothstep(0.55, 1.0, cycle_progress);

    // TWINKLING
    float current_twinkle = sin(
        effect_time * (2.0 + current_seed * 4.0)
        + current_seed * 20.0
    );

    current_twinkle = smoothstep(
        0.1, 0.9, current_twinkle * 0.5 + 0.5
    );

    float previous_twinkle = sin(
        effect_time * (2.0 + previous_seed * 4.0)
        + previous_seed * 20.0
    );

    previous_twinkle = smoothstep(
        0.1, 0.9, previous_twinkle * 0.5 + 0.5
    );

    // STAR SHAPE
    float distance_from_center = length(local);

    float core = 1.0 - smoothstep(
        0.02, 0.16, distance_from_center
    );

    float rays_x = 1.0 - smoothstep(
        0.0, 0.055, abs(local.x)
    );

    float rays_y = 1.0 - smoothstep(
        0.0, 0.055, abs(local.y)
    );

    float rays = max(
        rays_x * (1.0 - smoothstep(0.06, 0.48, abs(local.y))),
        rays_y * (1.0 - smoothstep(0.06, 0.48, abs(local.x)))
    );

    float star_shape = max(core, rays * 0.55);

    // CALCULATE BOTH BATCHES
    float current_sparkle =
        current_visible * current_fade *
        current_twinkle * star_shape;

    float previous_sparkle =
        previous_visible * previous_fade *
        previous_twinkle * star_shape;

    // COMBINE STAR BATCHES
    float sparkle = max(current_sparkle, previous_sparkle);

    // STAR COLORS
    vec3 current_color = current_seed < 0.5
        ? gold_color : white_color;

    vec3 previous_color = previous_seed < 0.5
        ? gold_color : white_color;

    vec3 sparkle_color = mix(
        previous_color,
        current_color,
        current_sparkle / max(
            current_sparkle + previous_sparkle, 0.001
        )
    );

    // FINAL OUTPUT
    float alpha = clamp(
        sparkle * sparkle_intensity,
        0.0,
        1.0
    );

    COLOR = vec4(sparkle_color * alpha, alpha);
}
