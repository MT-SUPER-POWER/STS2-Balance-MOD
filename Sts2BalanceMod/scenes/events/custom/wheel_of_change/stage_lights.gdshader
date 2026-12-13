shader_type canvas_item;
render_mode unshaded;

// Preserve the 3440 x 1616 stage and all lamp positions. Only the floor and
// the shadows beyond the curtains extend past the illustration's edges.
uniform float marquee : hint_range(0.0, 1.5) = 1.0;
uniform float spotlights : hint_range(0.0, 1.5) = 1.0;
instance uniform float chase = 0.0;
instance uniform float speed = 0.0;
instance uniform float landing = 0.0;
instance uniform bool playing = false;
const vec2 TABLE[9] = {
	vec2(105,1170), vec2(208,1245), vec2(376,1306), vec2(583,1347),
	vec2(841,1362), vec2(1100,1346), vec2(1305,1304), vec2(1464,1246), vec2(1556,1180)
};
const vec2 ARCH[8] = {
	vec2(320,637), vec2(321,462), vec2(331,313), vec2(408,197),
	vec2(1350,201), vec2(1419,321), vec2(1426,470), vec2(1425,644)
};
varying vec4 tint;
varying vec2 stage_pixel;

void vertex() {
	tint = COLOR;
	vec2 center = 0.5 / TEXTURE_PIXEL_SIZE;
	VERTEX = center + (VERTEX - center) * 1.8;
	stage_pixel = VERTEX;
}

float pool(vec2 d, vec2 radius) {
	vec2 q = d / radius;
	return exp(-dot(q, q));
}

vec3 bulb(vec2 d, float index, float radius, float phase) {
	float wave = 0.5 + 0.5 * cos(phase - index * 1.54);
	float power = 0.24 + 0.56 * wave * wave + 0.12 * speed + landing * 0.29;
	float r2 = dot(d, d) / (radius * radius);
	return power * (1.0 - smoothstep(70.0, 130.0, r2)) * (vec3(1.0, 0.86, 0.42) * exp(-r2 * 0.72)
			+ vec3(0.70, 0.26, 0.03) * exp(-r2 * 0.065) + vec3(0.24, 0.07, 0.012) * exp(-r2 * 0.012));
}

// Soft shafts start at the painted fixtures. The footprint and floor reflection
// follow the same axis so the moving beam stays attached to its reflection.
vec3 beam(vec2 p, vec2 source, float slope, vec3 lamp) {
	vec2 d = p - source;
	float depth = max(0.0, d.y);
	float axis = d.x - depth * slope;
	float spread = 20.0 + depth * 0.28;
	float x = axis / spread;
	float cone = exp(-2.3 * x * x) * smoothstep(0.0, 50.0, depth)
			* (1.0 - smoothstep(310.0, 960.0, depth));
	float haze = 0.93 + 0.07 * sin(x * 11.0 + TIME * 0.85);
	float floor_light = pool(vec2(axis, p.y - 979.0), vec2(239.0, 60.0));
	float reflection = d.x - (979.0 - source.y) * slope + sin(p.y * 0.09) * 10.0;
	float glint = pool(vec2(reflection, p.y - 1150.0), vec2(75.0, 223.0));
	return lamp * (0.88 + speed * 0.33 + landing * 0.48) * (cone * haze * 0.38
			+ 0.16 * floor_light + 0.095 * glint + 0.48 * pool(d, vec2(60.0, 38.0)));
}

void fragment() {
	vec2 p = stage_pixel;
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 sample_pixel = p;
	// Ease into the floor extension below the brass rim. Keep the reflections
	// under their lamps and preserve the slope where the painted tiles meet it.
	float depth = max(p.y - 1490.0, 0.0);
	if (depth > 0.0) {
		float reach = size.y - 1491.0;
		sample_pixel.y = 1490.0 + reach * depth / length(vec2(depth, reach));
		sample_pixel.x += (size.x * 0.5 - p.x) * (p.y - sample_pixel.y) / (p.y + 3700.0);
	}
	vec2 uv = clamp(sample_pixel, vec2(0.5), size - 0.5) * TEXTURE_PIXEL_SIZE;
	vec3 paint = texture(TEXTURE, uv).rgb;
	float phase = TIME * 2.25 + chase;
	vec3 light = vec3(0.0);
	if (p.x < 1690.0 && p.y < 850.0) {
		for (int i = 0; i < 8; i++) {
			vec2 d = p - ARCH[i];
			if (dot(d,d) < 50000.0) {
				light += bulb(d, float(i), 16.0, phase);
			}
		}
	}
	if (p.x < 1900.0 && p.y > 834.0) {
		for (int i = 0; i < 9; i++) {
			vec2 d = p - TABLE[i];
			if (abs(d.x) < 260.0) {
				light += bulb(d, float(8 - i), 22.0, phase);
				float gloss = smoothstep(0.1, 0.75, paint.r) * smoothstep(50.0, 130.0, d.y);
				light += vec3(0.39, 0.15, 0.03) * gloss * pool(d, vec2(52.0, 290.0))
						* (0.65 + 0.35 * cos(phase + float(i) * 1.54));
			}
		}
	}
	float exposure = playing ? 0.48 : 0.9 - 0.37 * smoothstep(1290.0, 2070.0, p.x);
	vec3 lit = paint * exposure + vec3(0.013, 0.009, 0.033) + marquee * light;
	float eyes = pool(p - vec2(794, 487), vec2(26, 12)) + pool(p - vec2(883, 489), vec2(26, 12));
	lit += vec3(0.86, 0.63, 0.05) * eyes * (0.45 + speed * 0.20 + landing * 0.42);
	if (p.x > 1450.0) {
		float sway = sin(TIME * 0.69);
		vec3 stage = beam(p, vec2(2015,135), -0.54 + 0.16 * sway, vec3(0.13,0.33,1.0));
		stage += beam(p, vec2(1910,293), 0.16 - 0.19 * sway, vec3(0.65,0.17,0.97));
		stage += beam(p, vec2(2184,381), 0.23 * sway, vec3(0.075,0.33,0.95));
		stage += beam(p, vec2(2518,351), 0.25 * sin(TIME * 0.84), vec3(1.0,0.18,0.43));
		stage += beam(p, vec2(2935,233), -0.14 - 0.21 * sway, vec3(1.0,0.37,0.06));
		lit += stage * spotlights * smoothstep(1450.0, 1760.0, p.x);
	}
	if (!playing) { lit *= 1.0 - 0.45 * pool(p - vec2(2370, 761), vec2(772, 471)); }
	float edge = max(max(-p.x, p.x - size.x), -p.y);
	float darkness = max(smoothstep(-48.0, 225.0, edge), smoothstep(0.0, 445.0, depth));
	COLOR = vec4(mix(lit, vec3(0.021, 0.011, 0.039), darkness), 1.0) * tint;
}
