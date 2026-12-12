shader_type canvas_item;
render_mode unshaded;

uniform sampler2D mist_noise : repeat_enable, filter_linear;

float haze(vec2 delta, vec2 radius) {
	vec2 q = delta / radius;
	return exp(-dot(q, q));
}

float cloud(vec2 uv) {
	return texture(mist_noise, uv).r;
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 pool = p - vec2(340.0, 542.0);
	vec2 lip = p - vec2(340.0, 328.0);
	vec3 paint = COLOR.rgb;
	float wet = smoothstep(0.05, 0.41, paint.b - paint.r);
	float light = 0.92 + 0.068 * sin(TIME * 1.48) + 0.05 * sin(TIME * 2.67 + 1.6);
	float lower = haze(pool, vec2(122.0, 42.0));
	float upper = haze(lip, vec2(67.0, 34.0));
	float pillar = haze(p - vec2(340.0, 433.0), vec2(37.0, 127.0));
	float ground = smoothstep(670.0, 700.0, p.y);
	float floor_light = haze(p - vec2(382.0, 728.0), vec2(182.0, 89.0));

	// Two drifting wave fields project broken light onto the original masonry.
	// All sampling of the illustration stays fixed, including the stone joints.
	vec2 q = p * vec2(0.0048, 0.0065 + ground * 0.007);
	float a = cloud(q + TIME * vec2(-0.041, 0.056));
	float b = cloud(q * 1.28 + TIME * vec2(0.023, -0.058) + a * 0.18);
	float caustic = 1.0 - smoothstep(0.012, 0.115, abs(a + b - 1.0));
	float surround = haze(pool + vec2(0.0, 90.0), vec2(203.0, 141.0))
		+ 0.6 * haze(lip, vec2(110.0, 88.0));
	float stone = smoothstep(0.026, 0.33, paint.r);
	vec3 blue = vec3(0.12, 0.77, 1.0);
	paint += blue * light * (0.116 * surround * stone + 0.235 * lower + 0.24 * upper + 0.275 * pillar);
	paint += blue * caustic * (0.074 * surround * stone + floor_light * (0.065 * stone + 0.15 * wet));
	paint += blue * floor_light * wet * (0.32 * (a + b - 1.0) + 0.07);

	// Foreshortened ripples stay inside the turquoise parts of each basin.
	float rad = length(pool * vec2(1.0, 7.45));
	float ring = sin(rad * 0.265 - TIME * 5.8 + a * 4.0);
	float waterline = wet * (1.0 - smoothstep(85.0, 103.0, rad));
	paint += (vec3(0.52, 0.27, 0.18) * smoothstep(0.64, 1.0, ring)
		- vec3(0.02, 0.16, 0.12) * smoothstep(0.0, 0.84, -ring)) * waterline;
	paint += vec3(0.58, 0.39, 0.28) * wet * (lower + upper) * smoothstep(0.63, 0.88, b);
	paint += vec3(0.47, 0.30, 0.22) * haze(pool, vec2(30.0, 10.0));

	vec2 wind = p / vec2(340.0, 174.0);
	float mist = cloud(wind + TIME * vec2(0.027, 0.064));
	float veil = haze(pool + vec2(0.0, 50.0), vec2(145.0, 52.0))
		+ 0.48 * haze(lip + vec2(0.0, 28.0), vec2(82.0, 39.0))
		+ 0.45 * haze(p - vec2(338.0, 666.0), vec2(222.0, 35.0));
	paint += vec3(0.43, 0.85, 1.0) * veil * smoothstep(0.33, 0.86, mist + (b - 0.5) * 0.24) * 0.28;
	COLOR.rgb = paint;
}
