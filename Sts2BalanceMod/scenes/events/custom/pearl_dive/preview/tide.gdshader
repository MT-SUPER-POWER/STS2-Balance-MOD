shader_type canvas_item;
render_mode unshaded;

uniform sampler2D drains : source_color, filter_linear, repeat_disable;
uniform bool has_drains = false;
instance uniform bool playing = false;
instance uniform bool animated = true;

float hash(float n) {
	return fract(sin(n * 12.379) * 143.379);
}

// In the game atlas the first drain is centred at (440, 248). In the
// standalone editor the pack is not mounted, so use the same silhouette.
vec3 wall(vec2 p) {
	vec2 uv = (p - vec2(232.0, 88.0)) / vec2(1638.4, 768.0);
	if (has_drains) {
		return texture(drains, uv).rgb;
	}
	vec2 d = p - vec2(584.0, 286.0);
	float r = length(vec2(d.x, min(d.y, 0.0)));
	vec3 base = mix(vec3(0.15, 0.11, 0.19), vec3(0.15, 0.32, 0.31), exp(-r * r / 42000.0));
	if (r < 99.0) {
		return vec3(0.1, 0.38, 0.31);
	}
	return base * (0.85 + 0.15 * smoothstep(0.0, 3.0, mod(r, 37.0)));
}

void fragment() {
	vec2 p = UV * vec2(1920.0, 1080.0);
	float t = animated ? TIME * 0.68 : 0.0;
	float depth = p.y - 286.0;
	vec3 shadow = vec3(0.033, 0.033, 0.075);
	vec3 scene;
	if (depth <= 0.0) {
		scene = wall(p) * vec3(0.78, 0.77, 0.86);
	} else {
		// Flatten the reflection into torn horizontal bands as the tide recedes.
		float lane = 10.0 * log(1.0 + depth * 0.026) + 0.16 * sin(p.x * 0.018 + t);
		float row = floor(lane);
		float seed = hash(row + 9.0);
		float wave = sin(row * 4.1 + t * 1.8) + sin(depth * 0.102 + p.x * 0.014 - t);
		float x = p.x + (wave + seed - 0.5) * (5.0 + depth * 0.15);
		vec3 echo = wall(vec2(x, 280.0 - min(180.0, depth * 0.79 + wave * 6.0)));
		vec3 pool = vec3(0.068, 0.095, 0.146) + vec3(0.021, 0.034, 0.038) * seed;
		float light = smoothstep(0.05, 0.58, echo.g - echo.r);
		scene = mix(pool, echo * vec3(0.54, 0.80, 0.92),
			(0.37 + 0.4 * smoothstep(0.4, 0.83, seed + 0.13 * wave)) * (1.0 - smoothstep(65.0, 395.0, depth)));
		// Break the reflection into short flecks with tapered ends.
		float along = (p.x - 584.0) * 0.012 + 9.0 * seed + t * (seed - 0.5);
		float sliver = max(0.0, sin(along * 4.0 + row) + 0.6 * cos(along * 2.0 - t) - 0.42);
		float band = abs(fract(lane) - 0.48);
		float line = 1.0 - smoothstep(0.0, 0.04 + 0.18 * sliver, band);
		scene += vec3(0.36, 0.54, 0.37) * line * sliver * (light + 0.12) * exp(-depth / 210.0);
	}
	float distance_to_gate = length((p - vec2(584.0, 283.0)) / vec2(220.0, 188.0));
	scene += vec3(0.032, 0.114, 0.092) * exp(-distance_to_gate * distance_to_gate);
	float opening = smoothstep(38.0, 360.0, p.x) * (1.0 - smoothstep(638.0, 1120.0, p.x));
	scene = mix(shadow, scene, 0.09 + 0.91 * opening);
	if (playing) {
		scene *= 0.68;
	}
	COLOR = vec4(scene, 1.0);
}
