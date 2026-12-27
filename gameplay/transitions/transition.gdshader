shader_type canvas_item;

uniform float transition_size : hint_range(0.0, 1.0) = 1.0;
uniform vec2 player_screen_pos = vec2(0.5);
uniform vec4 overlay_color : source_color = vec4(0.008, 0.014, 0.027, 1.0);
uniform vec3 rim_color : source_color = vec3(0.22, 0.66, 0.79);

void fragment() {
	vec2 screen_size = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 center = player_screen_pos * screen_size;
	vec2 far_corner = max(abs(center), abs(screen_size - center));
	float feather = max(12.0, screen_size.y * 0.035);
	float radius = mix(-feather, length(far_corner) + feather, transition_size);
	float dist = length(SCREEN_UV * screen_size - center);
	float cover = smoothstep(radius - feather, radius + feather, dist);
	float rim = 1.0 - smoothstep(0.0, feather * 1.4, abs(dist - radius));
	float rim_strength = sin(transition_size * PI) * rim * 0.45;

	COLOR = vec4(mix(overlay_color.rgb, rim_color, rim_strength), cover * overlay_color.a);
}
