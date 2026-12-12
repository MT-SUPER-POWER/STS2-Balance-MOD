shader_type canvas_item;
render_mode unshaded;

instance uniform bool playing = false;
instance uniform bool animated = true;

// Widely spaced facets break up the shallows. Flatten distant ripples toward
// the top of the frame and let the colour of the water carry the right half.
vec2 offset_for(vec2 cell) {
	vec3 v = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.xx + v.yz) * v.zy);
}

float caustics(vec2 p, float t) {
	p.y += 0.21 * sin(p.x * 2.15 + t) + 0.063 * sin(p.x * 5.0 + p.y * 2.1 - t);
	p.x += 0.15 * sin(p.y * 2.8 - t) + 0.022 * sin(p.y * 6.6 + t);
	vec2 cell = floor(p);
	vec2 f = fract(p);
	vec2 nearest = vec2(9.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 at = vec2(float(x), float(y));
			vec2 seed = offset_for(cell + at);
			vec2 d = at + 0.2 + 0.6 * seed + 0.065 * sin(t + seed * 6.28) - f;
			float ds = dot(d, d);
			nearest = vec2(min(nearest.x, ds), min(nearest.y, max(nearest.x, ds)));
		}
	}
	float width = 0.021 + 0.082 * nearest.x;
	return 1.0 - smoothstep(width - 0.009, width + 0.012, nearest.y - nearest.x);
}

void fragment() {
	float t = animated ? TIME * 0.38 : 0.0;
	vec2 uv = UV;
	vec2 reach = (uv - vec2(0.265, 0.653)) * vec2(3.2, 3.7);
	float falloff = exp(-dot(reach, reach));
	float pool = falloff * smoothstep(0.22, 0.66, uv.y) * (1.0 - 0.55 * smoothstep(0.82, 1.0, uv.y));
	vec3 deep = vec3(0.047, 0.092, 0.248);
	vec3 blue = vec3(0.108, 0.218, 0.386);
	vec3 color = mix(deep, blue, falloff);
	if (uv.y > 0.14 && uv.x < 0.87) {
		vec2 p = vec2(uv.x * 8.1, log(uv.y + 0.13) * 9.1);
		float line = caustics(p, t);
		float fade = smoothstep(0.14, 0.53, uv.y) * (1.0 - smoothstep(0.44, 0.87, uv.x));
		float light = pool * (0.7 + 0.22 * sin(p.y * 1.45 + p.x + t));
		color += vec3(0.023, 0.064, 0.089) * pool * smoothstep(0.1, 0.9, sin(p.y * 2.6 + sin(p.x * 2.3) + t));
		color += vec3(0.48, 0.70, 0.76) * line * fade * (0.062 + light);
	}
	color *= 1.0 - 0.41 * smoothstep(0.31, 0.90, uv.x);
	if (playing) {
		color *= 0.73;
	}
	COLOR = vec4(color, 1.0);
}
