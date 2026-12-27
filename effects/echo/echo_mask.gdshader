shader_type canvas_item;

uniform float transition_size : hint_range(0.0, 1.0) = 1.0;
uniform vec2 player_screen_pos;
uniform float player_light_radius = 120.0;

uniform vec2 echo_positions[10];
uniform float echo_radii[10];
uniform float echo_opacities[10];
uniform int active_echoes_count = 0;

uniform vec3 glow_color : source_color = vec3(0.25, 0.68, 0.82);
uniform float echo_intensity : hint_range(0.1, 5.0) = 1.6;
uniform float ambient_darkness : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 screen_size = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 pixel = SCREEN_UV * screen_size;
	float player_dist = distance(pixel, player_screen_pos * screen_size);
	float visibility = 0.7 * (1.0 - smoothstep(0.0, max(player_light_radius, 1.0), player_dist));

	for (int i = 0; i < min(active_echoes_count, 10); i++) {
		float radius = echo_radii[i] * screen_size.y;
		if (radius > 0.0 && echo_opacities[i] > 0.0) {
			float relative_dist = distance(pixel, echo_positions[i] * screen_size) / radius;
			float echo_light = (1.0 - smoothstep(0.6, 1.0, relative_dist)) * echo_opacities[i];
			visibility = max(visibility, echo_light * echo_intensity);
		}
	}

	float transition_radius = length(screen_size) * transition_size;
	float reveal = 1.0 - smoothstep(transition_radius - 10.0, transition_radius, player_dist);
	visibility = clamp(visibility, 0.0, 1.0) * reveal;

	vec2 screen_offset = (SCREEN_UV - vec2(0.5)) * vec2(1.25, 0.9);
	float vignette = smoothstep(0.18, 0.72, length(screen_offset));
	vec3 shadow = mix(vec3(0.020, 0.034, 0.057), vec3(0.004, 0.008, 0.018), vignette);
	COLOR = vec4(shadow + glow_color * visibility * 0.12, (1.0 - visibility) * ambient_darkness);
}
