shader_type canvas_item;
render_mode unshaded;

uniform sampler2D noise_map : repeat_enable, filter_linear;
instance uniform float rush = 0.0;
instance uniform float retreat = 0.0;
instance uniform float gate_dust = 0.0;
instance uniform float front_phase = 0.0;
instance uniform float front_strength = 1.0;

// Wind moves separate rolling wisps at different depths, with a thin fast edge
// skimming the sand. The arena artwork is sampled only at its original UVs.
vec2 drift(vec2 p, float speed, float offset) {
	vec2 local = p - vec2(speed * TIME, 0.0);
	float eddy = texture(noise_map, local / vec2(440.0, 179.0) + vec2(offset, TIME * 0.064)).r;
	float y = p.y + (eddy - 0.5) * 14.0 + sin(local.x * 0.014 + offset) * 2.5;
	float head = fract(local.x / 635.0 + offset);
	float gust = smoothstep(0.03, 0.44, head) * (1.0 - smoothstep(0.56, 0.95, head));
	float lift = gust * (0.53 + 0.66 * eddy);
	vec2 flow = vec2(local.x, y + 13.0 * lift);
	float grit = texture(noise_map, flow / vec2(245.0, 43.0) + vec2(-TIME * 0.105, offset)).r;
	float body = smoothstep(0.25, 0.78, eddy * 0.58 + grit * 0.75);
	float height = (y + lift * 10.0) / (3.5 + lift * 9.0);
	float plume = exp(-height * height) * lift * body;
	float trail = (1.0 - smoothstep(0.9, 4.2, abs(y))) * smoothstep(0.32, 0.74, grit) * gust;
	return vec2(plume, trail);
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	float x = p.x - 481.0;
	float far_edge = 721.0 + 0.00023 * x * x;
	float near_edge = 848.0 - 0.00019 * (p.x - 650.0) * (p.x - 650.0);
	float bounds = smoothstep(far_edge, far_edge + 12.0, p.y)
		* (1.0 - smoothstep(near_edge - 16.0, near_edge, p.y));
	bounds *= smoothstep(126.0, 211.0, p.x) * (1.0 - smoothstep(901.0, 1074.0, p.x));
	// Protect the dark foreground spectators and silhouettes in the arena.
	bounds *= smoothstep(0.22, 0.65, COLOR.r);
	vec2 rear = drift(vec2(p.x, p.y - far_edge - 27.0), 93.0, 0.21);
	vec2 mid = drift(vec2(p.x, p.y - 790.0 - x * 0.028), 133.0, 0.63);
	vec2 front = drift(vec2(p.x, p.y - near_edge + 15.0), 167.0, 0.08);
	vec2 sand = rear * 0.75 + mid + front * 0.84;
	// The leading edge moves left to right, followed by a slower settling tail.
	float age = front_phase - smoothstep(108.0, 1030.0, p.x) * 0.33;
	float gust = smoothstep(0.0, 0.19, age) * (1.0 - smoothstep(0.26, 0.67, age));
	sand *= 0.06 + front_strength * gust + 0.47 * rush;
	vec2 doorway = (p - vec2(570.0, 732.0)) / vec2(86.0, 18.0);
	sand.x += gate_dust * exp(-dot(doorway, doorway));
	float amount = (sand.x * 0.72 + sand.y * 0.47) * bounds;
	float backlit = smoothstep(0.17, 0.58, sand.x) * (1.0 - 0.53 * sand.y);
	vec3 dust = mix(vec3(0.68, 0.32, 0.09), vec3(1.0, 0.878, 0.57), backlit);
	COLOR = vec4(dust * (1.0 - 0.45 * retreat), clamp(amount * (1.0 + 0.48 * rush), 0.0, 0.79));
}
