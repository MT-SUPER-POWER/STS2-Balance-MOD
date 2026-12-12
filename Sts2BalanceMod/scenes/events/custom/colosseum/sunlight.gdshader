shader_type canvas_item;
render_mode unshaded;

uniform sampler2D clouds : repeat_enable, filter_linear;
uniform vec2 sun_position = vec2(610.0, 69.0);
instance uniform float cheers = 0.0;
instance uniform float retreat = 0.0;

float falloff(vec2 v) {
	return exp(-dot(v, v));
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 d = p - sun_position;
	vec3 paint = COLOR.rgb;
	float radius = length(d);
	vec2 direction = d / max(radius, 0.001);
	// Wind opens and closes gaps between shafts, without moving the sun or the masonry.
	float wind = TIME * 0.034;
	float gaps = texture(clouds, direction * vec2(0.76, 0.38) + vec2(wind, 0.29)).r;
	float wisps = texture(clouds, direction * 2.64 + vec2(wind * 0.73, 0.83)).r;
	float aperture = smoothstep(0.35, 0.76, gaps * 0.7 + wisps * 0.3);
	float strands = sin(direction.x * 48.0 + 1.57 * sin(direction.x * 17.0) + 1.17 * gaps);
	float ray = smoothstep(-0.55, 1.0, strands) * (0.24 + 0.80 * aperture);
	float shafts = smoothstep(0.58, 0.97, direction.y) * (1.0 - smoothstep(95.0, 680.0, radius));
	float sky = 1.0 - smoothstep(124.0, 253.0, p.y);
	float lit = falloff((p - vec2(552.0, 435.0)) / vec2(339.0, 425.0));
	float material = smoothstep(0.09, 0.78, paint.r);
	float ground = smoothstep(695.0, 736.0, p.y) * (1.0 - smoothstep(805.0, 856.0, p.y));
	float sun_patch = falloff((p - vec2(519.0, 765.0)) / vec2(329.0, 115.0)) * ground;

	// Warm the lit stone and audience. Preserve details and the shadows on the sand.
	vec3 room = paint * vec3(0.94, 0.85, 0.88);
	float bounce = lit * (0.13 + 0.23 * paint.r) * (1.0 - sky) * (1.0 - 0.77 * ground);
	room += vec3(1.0, 0.54, 0.11) * material * (bounce * (1.0 + 0.13 * cheers) + sun_patch * 0.23);
	room += vec3(1.0, 0.81, 0.36) * ray * shafts * (0.21 + material * 0.17);
	room += vec3(1.0, 0.57, 0.18) * shafts * (0.05 + 0.25 * aperture);
	float glints = smoothstep(0.61, 0.90, paint.r) * lit * (1.0 - ground) * (1.0 - sky);
	room += vec3(1.0, 0.76, 0.27) * glints * (0.29 + 0.084 * cheers);
	room = min(room, vec3(0.80)) + 0.20 * (1.0 - exp(-max(room - 0.80, vec3(0.0)) * 5.0));

	// Widen the corona only along the beams. Keep the exposed core small.
	float scatter = exp(-radius / 151.0) * sky;
	float haze = exp(-radius / 96.0) + 0.74 * scatter;
	float spokes = pow(max(0.0, wisps), 4.0) * 0.48 + 0.46 * ray * shafts;
	float edge = smoothstep(0.45, 0.87, paint.r) * sky;
	room = mix(room, vec3(1.0, 0.67, 0.33), clamp(0.87 * haze + edge * scatter * 0.42, 0.0, 0.92));
	float glow = 0.73 * exp(-radius / 58.0) + spokes * exp(-radius / 233.0) + 0.44 * edge * scatter;
	room = mix(room, vec3(1.0, 0.93, 0.62), min(glow, 1.0));
	float disc = 1.0 - smoothstep(16.0, 33.0, radius);
	room = mix(room, vec3(1.0, 0.998, 0.91), max(disc, 0.79 * exp(-radius / 32.0)));
	COLOR.rgb = room * mix(vec3(1.0), vec3(0.56, 0.54, 0.63), retreat);
}
