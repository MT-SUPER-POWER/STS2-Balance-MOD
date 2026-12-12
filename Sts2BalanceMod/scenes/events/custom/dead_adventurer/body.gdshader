shader_type canvas_item;
render_mode unshaded;

instance uniform float focus = 0.0;
instance uniform vec2 beam = vec2(800.0, 716.0);
instance uniform float sweep = 0.0;

void fragment() {
	vec2 p = UV * vec2(1920.0,1080.0);
	vec2 delta = (p - beam) / vec2(125.0,82.0);
	float spot = exp(-dot(delta,delta)) * focus;
	float track = (p.x + p.y * 0.31 - 795.0 - sweep * 415.0) / 43.0;
	float glint = exp(-track * track) * sin(sweep * PI);
	vec3 base = COLOR.rgb;
	COLOR.rgb = base * (vec3(0.88,1.01,1.09) + vec3(0.73,0.31,0.06) * (spot + glint));
}
