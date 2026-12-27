shader_type canvas_item;

uniform vec2 camera_pan = vec2(0.0);

void fragment() {
	vec2 p = UV - vec2(0.5);
	p.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 far_layer = p + camera_pan * 0.35;
	vec2 near_layer = p + camera_pan;
	float glow = 1.0 - smoothstep(0.04, 0.90, length(far_layer - vec2(0.0, -0.22)));
	float alley = smoothstep(0.12, 0.68, abs(near_layer.x) + near_layer.y * 0.24);
	float bricks = 1.0 - smoothstep(0.0, 0.07, abs(fract(near_layer.y * 16.0) - 0.5));

	vec3 color = mix(vec3(0.012, 0.023, 0.044), vec3(0.075, 0.17, 0.23), glow);
	color *= 1.0 - alley * 0.78;
	color += vec3(0.025, 0.046, 0.057) * bricks * alley;
	COLOR = vec4(color, 1.0);
}
