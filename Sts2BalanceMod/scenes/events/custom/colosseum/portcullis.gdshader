shader_type canvas_item;
render_mode unshaded;

instance uniform float lift : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = UV * vec2(64.0, 74.0);
	float arch = 1.0 - smoothstep(30.5, 32.0, length(vec2(p.x - 32.0, min(p.y - 32.0, 0.0))));
	float y = p.y + 75.0 * lift;
	float bar = mod(p.x + 0.08 * p.y, 9.5);
	float crossbar = mod(y, 24.0);
	float edge = min(abs(bar - 4.75) - 1.82, abs(crossbar - 12.0) - 2.1);
	float lattice = 1.0 - smoothstep(-0.3, 0.65, edge);
	float metal = smoothstep(4.6, 6.35, bar);
	if (abs(crossbar - 12.0) < 2.15) {
		metal = 1.0 - smoothstep(9.6, 11.55, crossbar);
		metal += 0.56 * (1.0 - smoothstep(0.6, 1.35, length(vec2(bar - 4.75, crossbar - 12.0))));
	}
	vec3 iron = mix(vec3(0.23, 0.104, 0.069), vec3(0.79, 0.44, 0.21), metal);
	iron *= (0.45 + UV.y * 0.62) * (1.0 - 0.5 * lift);
	COLOR = vec4(iron, arch * lattice * (1.0 - smoothstep(71.0, 73.0, y)));
}
