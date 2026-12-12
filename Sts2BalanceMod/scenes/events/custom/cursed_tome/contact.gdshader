shader_type canvas_item;
render_mode unshaded;

instance uniform float fold = 0.0;

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float width = mix(0.78, 0.39, fold) * (1.0 + q.y * 0.05);
	float edge = max(abs(q.x) - width, abs(q.y - 0.04) - 0.84);
	float alpha = (1.0 - smoothstep(-0.06, 0.13, edge)) * 0.79;
	COLOR = vec4(0.055, 0.013, 0.08, alpha * COLOR.a);
}
