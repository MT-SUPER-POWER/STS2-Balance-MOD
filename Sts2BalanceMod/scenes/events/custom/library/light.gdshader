shader_type canvas_item;
render_mode unshaded;

// Coordinates in the full illustration, before it is fitted to the viewport.
uniform sampler2D haze : repeat_enable, filter_linear;
instance uniform vec2 book;
instance uniform float warmth = 1.0;

float glow(vec2 p, vec2 radius) {
	vec2 q = p / radius;
	return exp(-dot(q, q));
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec3 wall = COLOR.rgb;
	float t = TIME;
	vec2 lamp = p - vec2(446.0, 195.0);
	vec2 page = p - book;
	float flicker = 0.96 + 0.065 * sin(1.7*t) + 0.025 * sin(4.7*t);
	vec3 moon = vec3(0.22, 0.62, 1.0);
	vec3 honey = vec3(1.0, 0.52, 0.135);
	vec3 cream = vec3(1.0, 0.81, 0.39);

	// Light through the ribs of the high lantern. Shafts broaden with distance.
	float height = max(0.0, lamp.y);
	float ray = (lamp.x - 0.21 * height) / (65.0 + 0.42 * height);
	float dust = texture(haze, vec2(ray * 0.36 + 0.016*t, t * 0.013)).r;
	float beam = exp(-ray * ray * 4.0) + 0.61 * exp(-96.0 * pow(abs(ray - 0.55), 2.0))
			+ 0.35 * exp(-180.0 * pow(abs(ray + 0.67), 2.0));
	float cone = smoothstep(10.0, 75.0, lamp.y) * (1.0 - smoothstep(280.0, 545.0, lamp.y));
	vec3 light = moon * (0.18 * glow(lamp, vec2(106.0, 121.0)) * flicker
			+ beam * cone * (0.054 + 0.24 * dust * dust)) * (1.12 - 0.4 * warmth);

	// Indirect amber light catches the raised parts of the stonework and book spines.
	float relief = smoothstep(0.018, 0.32, max(wall.r, wall.b * 0.74));
	float spill = glow(page + vec2(-35.0, 72.0), vec2(234.0, 192.0));
	float floor_mask = glow(page - vec2(74.5, 22.0), vec2(206.0, 44.5)) * smoothstep(-32.0, 0.0, page.y);
	float cloud = texture(haze, p / vec2(392.0, 212.5) + vec2(0.015, -0.024) * t).r;
	float reflection = relief * (0.31 * spill + 0.34 * floor_mask);
	light += honey * warmth * (reflection + spill * (0.04 + 0.15 * cloud));
	light += honey * glow(page + vec2(0.0, 19.5), vec2(95.0, 52.5)) * warmth * 0.18;
	light += cream * glow(page, vec2(46.0, 16.0)) * warmth * 0.12;
	vec3 lit = wall * (0.74 + 0.26 * warmth) + light;
	// Roll bright highlights off gently so the shelves remain visible through the glow.
	vec3 peak = max(lit - 0.78, vec3(0.0));
	lit = min(lit, vec3(0.78)) + peak * 0.22 / (0.22 + peak);
	COLOR = vec4(lit, 1.0 - smoothstep(805.0, 960.0, p.x));
}
