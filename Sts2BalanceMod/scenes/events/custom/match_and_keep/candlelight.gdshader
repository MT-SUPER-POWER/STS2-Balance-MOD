shader_type canvas_item;
render_mode unshaded;

// All lights live in the 1672 x 940 painting, independent of viewport crop.
uniform float firelight : hint_range(0.0, 1.5) = 1.0;
instance uniform bool playing = false;
varying vec4 tint;

#include "res://Sts2BalanceMod/scenes/events/custom/match_and_keep/flame_motion.gdshaderinc"

void vertex() {
	tint = COLOR;
}

float pool(vec2 delta, vec2 radius) {
	vec2 q = delta / radius;
	return exp(-dot(q, q));
}

// The convex lens compresses and mirrors the two front candles.
vec3 reflection(vec2 lens, vec2 wick, float size, float seed_phase) {
	float t = candle_time(seed_phase);
	vec2 local = (lens - wick) / size;
	local.x = -local.x + 0.23 * local.y * sign(wick.x);
	vec2 flame = flame_shape(local, t, seed_phase, 0.19, 0.088);
	vec2 hot = local + vec2(0.04 * candle_draft(t, seed_phase), 0.29);
	vec3 amber = vec3(0.57, 0.22, 0.025) * flame.x + vec3(0.18, 0.27, 0.09) * flame.x * flame.y;
	return candle_energy(t, seed_phase) * (amber + vec3(0.48, 0.16, 0.025) * pool(hot, vec2(0.50, 0.61)));
}

vec3 monocle(vec2 p, vec3 base) {
	vec2 q = (p - vec2(770.0, 321.0)) / 34.0;
	float r = length(q);
	float t = candle_time(0.0);
	float draft = candle_draft(t, 0.0);
	float energy = candle_energy(t, 0.0) * firelight;
	// A narrow shadow falls to the far side of the brass frame, away from the key light.
	vec2 shadow = q - vec2(0.15 + 0.045 * draft, -0.13 * energy);
	float contact = smoothstep(1.21, 1.30, r) * (1.0 - smoothstep(1.20, 1.43, length(shadow)));
	base *= 1.0 - contact * vec3(0.31, 0.40, 0.42);
	float brass = 1.0 - smoothstep(0.045, 0.13, abs(r - 1.15));
	base += vec3(0.27, 0.21, 0.075) * brass * energy * pool(q - vec2(-0.89, 0.70 + 0.1*draft), vec2(0.51, 0.44));

	if (r < 1.0) {
		// Preserve the painted glass and let the upper rim shade the reflections.
		float occlusion = smoothstep(-0.56, -0.04, q.y + 0.26*q.x + 0.16*q.x*q.x + 0.07*draft);
		vec3 glass = base * (0.77 + 0.26 * occlusion) + vec3(0.025, 0.089, 0.12) * (1.0 - r*r);
		vec3 flames = reflection(q, vec2(-0.45, 0.47), 0.91, 0.0)
				+ 0.44 * reflection(q, vec2(0.64, 0.25), 0.52, 2.3);
		glass += flames * firelight * (0.45 + 0.55 * occlusion) * (1.0 - smoothstep(0.70, 1.0, r));
		float edge = 1.0 - smoothstep(0.0, 0.095, abs(r - 0.83));
		glass += vec3(0.30, 0.16, 0.04) * energy * edge * pool(q - vec2(-0.42, 0.72), vec2(0.38, 0.27));
		base = mix(base, glass, 1.0 - smoothstep(0.92, 1.0, r));
	}
	return base;
}

// Suppress the original painted flame only inside a fixed wick mask.
// The background is sampled once, always at the original UV.
void candle(vec2 p, vec2 wick, float height, float phase, inout vec3 paint, inout vec3 light) {
	vec2 d = (p - wick) / height;
	if (abs(d.x) < 3.2 && abs(d.y) < 4.0) {
		vec2 bulb = d + vec2(0.0, 0.43);
		float mask = (1.0 - smoothstep(0.81, 1.34, length(bulb / vec2(0.33, 0.69))))
				* smoothstep(-0.015, 0.07, -d.y);
		paint = mix(paint, vec3(0.13, 0.044, 0.029), mask);
		float t = candle_time(phase);
		float flicker = candle_energy(t, phase);
		float halo = pool(d + vec2(0.0, 0.4), vec2(0.59, 0.83));
		float bounce = pool(d - vec2(0.0, 0.55), vec2(1.65, 2.0));
		light += flicker * (vec3(0.48, 0.15, 0.025) * halo + vec3(0.16, 0.055, 0.018) * bounce);
	}
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec3 paint = texture(TEXTURE, UV).rgb;
	vec3 light = vec3(0.0);
	candle(p, vec2(31.0, 647.0), 104.0, 0.0, paint, light);
	candle(p, vec2(146.0, 776.0), 77.0, 1.7, paint, light);
	candle(p, vec2(273.0, 938.0), 91.0, 3.1, paint, light);
	candle(p, vec2(1646.0, 420.0), 75.0, 4.5, paint, light);
	candle(p, vec2(1616.0, 698.0), 71.0, 2.3, paint, light);
	candle(p, vec2(571.0, 355.0), 57.0, 0.7, paint, light);
	candle(p, vec2(1099.0, 355.0), 54.0, 5.9, paint, light);

	// The incense drifts above the left brass bowl, away from the cards.
	float smoke = pool(p - vec2(95.0, 381.0), vec2(74.0, 122.0));
	smoke *= 0.8 + 0.2 * sin(p.y * 0.031 + TIME * 1.4);
	float wood = smoothstep(0.05, 0.44, paint.r);
	float left = sin(TIME * 1.05) + 0.34 * sin(TIME * 1.75);
	float right = sin(TIME * 1.53 + 1.2) + 0.27 * sin(TIME * 2.14);
	float table = pool(p - vec2(225.0 + 7.0 * left, 775.0), vec2(292.0, 163.0)) * (0.85 + left * 0.12)
			+ pool(p - vec2(1500.0 + 6.0 * right, 673.0), vec2(238.0, 181.0)) * (0.88 + right * 0.10);
	light += vec3(0.35, 0.17, 0.057) * wood * table;
	// Flickering grazing light follows the curtain folds and casts the books'
	// shadow left across the table. Keep the card area quiet.
	float folds = smoothstep(0.045, 0.26, paint.r + paint.b * 0.45);
	float velvet = pool(p - vec2(120, 401), vec2(194, 226)) * (0.71 + 0.18 * left)
			+ pool(p - vec2(1533, 312), vec2(214, 191)) * (0.82 + 0.15 * right);
	light += vec3(0.37, 0.12, 0.036) * velvet * folds;
	float shadow = pool(p - vec2(1424.0, 685.0 + 6.0 * right), vec2(122, 30))
			+ pool(p - vec2(235.0, 613.0 + 4.0 * left), vec2(135, 20));
	paint *= 1.0 - 0.36 * shadow;
	light += vec3(0.11, 0.082, 0.078) * smoke * smoothstep(0.1, 0.35, paint.b);
	// Keep the dealer on one exposure. Confine the text scrim to the wall
	// behind the description so it never bisects the face or the card fan.
	float shade = playing ? 0.60 - 0.28 * pool(p - vec2(836.0, 475.0), vec2(490.0, 530.0)) : 0.88;
	vec3 lit = paint * shade + vec3(0.016, 0.009, 0.03) + light * firelight;
	if (!playing) {
		float scrim = smoothstep(989.0, 1065.0, p.x) * pool(p - vec2(1160, 355), vec2(354, 175));
		lit *= 1.0 - 0.89 * scrim;
		if (distance(p, vec2(770.0, 321.0)) < 80.0) {
			lit = monocle(p, lit);
		}
	}
	COLOR = vec4(lit, 1.0) * tint;
}
