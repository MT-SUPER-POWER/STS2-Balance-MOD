shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D currents : repeat_enable, filter_linear;
instance uniform float phase = 0.0;
instance uniform float strength = 0.5;
instance uniform vec3 tint = vec3(1.0, 0.26, 0.025);

float ellipse(vec2 p, vec2 radius) {
	vec2 q = p / radius;
	return exp(-dot(q, q));
}

// A tongue has a broad foot in the coals and a narrow, windblown tip.
float tongue(vec2 p, float height, float width, float lean, float detail) {
	float y = clamp(p.y / height, 0.0, 1.0);
	float edge = width * (1.0 - y) * (0.87 + 0.26 * sin(y * 7.0 + detail));
	float x = p.x + lean*y*y + 4.9*y*sin(y*7.4 + detail);
	return 1.0 - smoothstep(-1.4, 1.4, max(abs(x) - edge, p.y - height));
}

void fragment() {
	vec2 p = (UV - vec2(0.5, 0.75)) * vec2(272.0, -280.0);
	float t = TIME + phase;
	float draft = sin(1.82 * TIME) * 0.62 + sin(3.16 * t) * 0.38;
	float flicker = sin(t*6.4) * 0.07 + sin(t*9.24) * 0.043;
	float power = strength * (1.0 + flicker);
	float h = 16.0 + 66.0 * power;
	vec2 uv = (p - vec2(0.0, t*107.0)) / vec2(157.0, 343.0);
	float eddy = texture(currents, uv).r - 0.5;
	float detail = texture(currents, uv * 2.06 + vec2(phase, -0.1*t)).r - 0.5;
	vec2 f = p;
	f.x += (eddy * 30.0 + detail * 8.0) * smoothstep(-15.0, 43.0, p.y);
	f.y += eddy * 21.0 + detail * 9.0;
	float lean = draft * h * 0.22;
	float tip = tongue(f, h, 20.0, lean, t*5.1);
	float l = tongue(f + vec2(21.0,0.0), h * (0.67 + 0.17*sin(t*4.37)), 12.0, lean*0.59 + 8.0, t*4.0);
	float r = tongue(f - vec2(21.0,0.0), h * (0.58 + 0.16*cos(t*5.4)), 12.0, lean*0.76 - 9.0, t*3.2);
	float coal = smoothstep(-5.0, 1.5, p.y - p.x*p.x * 0.006);
	float flame = max(tip, max(l,r)) * coal * smoothstep(0.01, 0.28, strength);
	float center = tongue(f + vec2(0.0, 3.0), h*0.67, 14.0, lean*0.51, t*6.0);
	float belly = ellipse(p, vec2(33.0, h*0.28));
	vec3 bright = mix(tint, vec3(1.0, 0.96, 0.65), 0.72);
	vec3 light = mix(tint, bright, clamp(center*0.83 + belly, 0.0, 1.0));
	float halo = ellipse(p - vec2(0.0, h*0.38), vec2(64.0, 28.0 + h*0.57));
	float reflection = ellipse(p + vec2(0.0, 42.0), vec2(84.0, 17.0));
	vec3 aura = tint * min(power, 1.32) * (0.44*halo + 0.19*reflection + 0.42*belly);
	aura *= 1.0 - flame * 0.57;
	COLOR = vec4(light * flame + aura, flame * 0.89);
}
