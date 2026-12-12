// Both the real flame and its reflection use this clock and the same silhouette.
float candle_time(float seed_phase) {
	return TIME * (0.83 + 0.71 * fract(seed_phase * 0.763)) + seed_phase * 3.2;
}

float candle_energy(float t, float seed_phase) {
	return 0.94 + 0.048 * sin(1.27*t) + 0.024 * cos(2.11*t + seed_phase);
}

float candle_draft(float t, float seed_phase) {
	float draft = 0.46 + 0.26 * sin(0.41 * t + seed_phase) + 0.18 * sin(0.67 * t);
	return draft * (sin(t) + 0.31 * sin(1.79 * t + seed_phase));
}

// Return coverage of the amber body and hot core in local wick coordinates.
vec2 flame_shape(vec2 local, float t, float seed_phase, float half_width, float softness) {
	float h = 0.74 + 0.026 * sin(1.27 * t) + 0.012 * cos(2.11 * t + seed_phase);
	float y = -local.y / h;
	float v = clamp(y, 0.0, 1.0);
	float bend = v * v * (0.081 * candle_draft(t, seed_phase) + 0.014 * sin(6.0*v - t));
	float x = local.x - bend;
	float r = half_width * sqrt(max(0.0, sin(PI * v))) * (1.0 - v) * (1.17 + 0.034*sin(6.0*v - 1.26*t));
	float edge = max(abs(x) - r, max(-y, y - 1.0));
	float body = 1.0 - smoothstep(-0.018 - softness, 0.015 + softness, edge);
	float inner = clamp(y / 0.72, 0.0, 1.0);
	float inner_radius = half_width * 0.62 * sqrt(max(0.0, sin(PI * inner))) * (1.0 - inner);
	float core = 1.0 - smoothstep(-0.014 - softness, 0.024 + softness, max(abs(x + 0.008) - inner_radius, inner - 0.97));
	return vec2(body * smoothstep(-0.02, 0.06, y), core);
}
