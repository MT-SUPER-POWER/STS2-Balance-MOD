shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D pages : filter_linear, repeat_disable;
uniform sampler2D mist : repeat_enable, filter_linear;
instance uniform float corruption = 0.0;
instance uniform float energy = 0.0;

// Sample the live 3D projection so the vapour follows the turning leaf.
float ink_at(vec2 pixel) {
	vec4 c = texture(pages, (pixel - vec2(65.0, 43.0)) / vec2(720.0, 800.0));
	// Ink turns crimson as we read. Reject the warm paper and gold trim.
	float ink = smoothstep(0.075, 0.24, max(c.b, c.r) - c.g);
	ink *= smoothstep(-0.03, 0.08, c.b - c.g) * (1.0 - smoothstep(0.19, 0.44, c.g));
	return ink * c.a * (1.0 - smoothstep(145.0, 174.0, abs(pixel.x - 425.0)));
}

void fragment() {
	vec2 p = UV * vec2(900.0, 640.0);
	vec3 hue = mix(vec3(0.59, 0.12, 1.0), vec3(1.0, 0.065, 0.28), corruption);
	float strength = 0.0;
	float veil = 0.0;
	if (energy > 0.001 && p.x > 154.0 && p.x < 695.0 && p.y > 42.0 && p.y < 494.0) {
		vec2 flow = (p + vec2(0.0, TIME * 52.0)) / vec2(420.0, 520.0);
		float wind = texture(mist, flow + vec2(0.31, 0.17)).r - 0.5;
		float curl = wind * 76.0 + 12.0 * sin(p.y * 0.038 + TIME * 1.9 + p.x * 0.022);
		flow.x += curl / 360.0;
		float billow = texture(mist, flow).r;
		float filaments = texture(mist, flow * vec2(2.6, 1.55) + vec2(0.0, TIME * 0.042)).r;
		float density = smoothstep(0.29, 0.73, mix(billow, filaments, 0.36));

		// Short, brighter curls start directly in the strokes on both pages.
		float lift = mix(60.0, 95.0, corruption);
		float stroke = ink_at(p);
		float vapour = 0.0;
		for (int i = 0; i < 8; ++i) {
			float h = (float(i) + 0.6) / 8.0;
			vapour += ink_at(p + vec2(0.65 * curl, lift) * h * h) * (1.0 - h);
		}
		vapour *= (0.17 + 0.94 * density) * (0.62 + filaments) * 0.19;
		strength = stroke * (0.08 + 0.10 * density) + (0.66 - 0.16 * stroke) * vapour;
		// Let purple show over the bright vellum without bleaching the lettering.
		veil = vapour * (1.0 - stroke) * 0.84;

		// Diffuse the individual strokes into soft, connected vapour above the page.
		float height = mix(177.0, 225.0, corruption);
		float h = max(0.0, (342.0 - p.y) / height);
		float x = (p.x - 425.0) * (1.0 + 0.34 * h) + curl * h * 1.6;
		float width = 1.0 - smoothstep(93.0, 175.0, abs(x));
		float body = smoothstep(0.05, 0.32, h) * (1.0 - smoothstep(0.32, 0.98, h + 0.38 * (0.5 - billow)));
		float page = texture(pages, vec2(0.5 + x / 720.0, 0.35)).a;
		float mist_body = mix(0.13, 0.64, density) * (0.50 + 0.70 * filaments);
		float plume = width * body * page * mist_body * mix(1.19, 1.0, corruption);
		strength += plume;
		veil += plume * 0.55;
	}
	COLOR = vec4(hue * min(0.72, strength * energy), min(0.48, veil * energy));
}
