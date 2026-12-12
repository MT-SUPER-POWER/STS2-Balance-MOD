shader_type canvas_item;
render_mode unshaded;

void fragment() {
	// Soft shade under the native layout, with the far-right spectator still in frame.
	vec2 p = UV * vec2(1671.0, 941.0);
	float side = smoothstep(610.0, 914.0, p.x - 0.09 * (p.y - 410.0));
	side *= 1.0 - 0.76 * smoothstep(1390.0, 1700.0, p.x);
	float height = smoothstep(-127.0, 233.0, p.y) * (1.0 - smoothstep(581.0, 897.0, p.y));
	COLOR = vec4(0.047, 0.026, 0.067, side * height * 0.85);
}
