shader_type canvas_item;
render_mode unshaded;

// The lip and the impact are 204 illustration pixels apart. Advect details
// by travel time under gravity, so streaks stretch as the water accelerates.
float band(float x, float w) {
	return 1.0 - smoothstep(0.0, w, abs(x));
}

void fragment() {
	vec2 p = UV * vec2(96.0, 240.0) - vec2(48.0, 22.0);
	float h = clamp(p.y / 204.0, 0.0, 1.0);
	float flight = sqrt(h + 0.06);
	float t = (flight - 0.245) * 7.6 - TIME * 8.6;
	float movement = sin(t * 1.7) + 0.54 * sin(t * 3.3 + 0.8) + 0.23 * cos(t * 7.4);
	float x = p.x + (sin(h * 5.0 + TIME * 1.9) + movement * 0.68) * h;
	float r = 6.6 / sqrt(flight) + movement * 0.65 + 3.6 * smoothstep(0.88, 1.0, h);
	float lip = smoothstep(-9.0, 1.0, p.y + 1.1 * cos(x * 0.52));
	float body = (1.0 - smoothstep(r - 1.0, r + 0.8, abs(x))) * lip;
	float z = x / r;
	float thread = z + 0.13 * sin(8.4 * h + t) + 0.07 * cos(12.0 * h - t * 0.15);
	float lines = band(thread + 0.63, 0.23) + 0.67 * band(thread - 0.48, 0.19);
	float streak = smoothstep(0.44, 1.0, sin(4.1 * t + sin(5.5 * z + t) + z * 2.4));
	vec3 rgb = mix(vec3(0.04, 0.65, 0.83), vec3(0.26, 0.96, 1.0), 0.45 + 0.35 * cos(thread * 9.0 + t * 0.4));
	rgb += vec3(0.62, 0.29, 0.19) * (lines + 0.53 * streak + 0.6 * band(z, 0.42));
	float alpha = body * (0.83 + 0.14 * cos(z * 5.0 + t * 0.75));
	// Short detached rivulets and a broken crown at the waterline.
	float side = band(abs(x) - r - 2.8 - movement, 1.65);
	float flecks = side * smoothstep(0.45, 0.9, cos(2.8 * t + x * 0.17)) * lip * (1.0 - h * h);
	float wave = 0.58 * sin(x * 0.7 + TIME * 6.3) + 0.42 * cos(x * 1.6 - TIME * 4.9);
	vec2 impact = vec2(p.x, p.y - 204.0);
	float foam = 1.0 - smoothstep(0.46, 1.0, length(impact / vec2(26.0, 6.5)) - wave * 0.23);
	float crest = band(impact.y + 4.0 + 8.0 * wave, 4.0) * band(p.x, 23.0);
	float white = max(foam, max(crest, flecks));
	rgb = mix(rgb, vec3(0.87, 1.0, 1.0), white);
	alpha = max(alpha * (1.0 - smoothstep(202.0, 206.5, p.y)), white);
	COLOR = vec4(rgb, alpha);
}
