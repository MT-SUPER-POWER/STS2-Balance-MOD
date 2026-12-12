shader_type canvas_item;
render_mode unshaded;

uniform sampler2D mist_noise : repeat_enable, filter_linear;
instance uniform float progress : hint_range(0.0, 1.0) = 0.0;

float bell(float x) {
	return exp(-x * x);
}

void fragment() {
	vec2 p = UV * vec2(820.0, 941.0) - vec2(340.0, 542.0);
	float t = progress;
	// A pair of inky eddies peel away from the basin and break into wisps.
	vec2 w = p + vec2(0.0, 16.0 + 308.0 * t);
	vec2 swirl = w / vec2(195.0, 172.0);
	float eddy = texture(mist_noise, swirl * 0.73 + vec2(t, 0.0)).r;
	float curl = texture(mist_noise, swirl + vec2(eddy * 0.84, t * 0.7)).r;
	float x = abs(w.x + sin(w.y * 0.042 + 7.0 * t) * 17.0 + (eddy - 0.5) * 104.0);
	float ribbons = bell((x - 45.0 - 176.0 * t) / (35.0 + 69.0 * t)) * bell(w.y / (45.0 + t * 114.0));
	float smoke = smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.22, 0.64, t));
	float ink = smoke * ribbons * smoothstep(0.27 + t * 0.4, 0.68, curl) * 0.94;
	vec3 violet = mix(vec3(0.10, 0.024, 0.19), vec3(0.70, 0.35, 0.98), smoothstep(0.57, 0.78, curl));

	// The reflection on the tiles is much flatter than the wave on the wall.
	float release = clamp((t - 0.15) / 0.85, 0.0, 1.0);
	float radius = 573.0 * (1.0 - pow(1.0 - release, 1.65));
	float dist = length(p * vec2(1.0, 0.85)) - radius + (eddy - 0.5) * 32.0;
	float line = bell(dist / 7.0) * 0.19 + bell(dist / 59.0) * 0.36;
	float glint = bell((length((p - vec2(32.0, 176.0)) * vec2(1.0, 3.6)) - radius) / 22.0);
	float pulse = bell(length(p / vec2(158.0, 94.0))) * bell((t - 0.29) / 0.14);
	float gold = smoothstep(0.0, 0.12, release) * (1.0 - smoothstep(0.23, 0.97, release))
		* (line * (0.38 + curl) + 0.28 * glint * smoothstep(127.0, 150.0, p.y) + 0.54 * pulse);
	gold *= 1.0 - smoothstep(310.0, 477.0, p.x);
	vec3 amber = mix(vec3(1.0, 0.62, 0.16), vec3(1.0, 0.98, 0.68), smoothstep(0.05, 0.86, gold));
	COLOR = vec4(mix(violet, amber, gold / max(gold + ink, 0.001)), clamp(ink + gold, 0.0, 1.0));
}
