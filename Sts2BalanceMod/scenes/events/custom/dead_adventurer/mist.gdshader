shader_type canvas_item;
render_mode unshaded;

uniform sampler2D vapor : repeat_enable, filter_linear;
instance uniform float breath = 0.0;
instance uniform float sound = 0.0;
instance uniform float tension = 0.0;
instance uniform float revealed = 0.0;
instance uniform vec3 tint = vec3(0.18, 0.65, 0.83);

float falloff(vec2 p) {
	return exp(-dot(p,p));
}

void fragment() {
	vec2 p = UV * vec2(1920.0, 440.0) + vec2(0.0, 410.0);
	vec2 q = p / vec2(665.0, 218.0);
	float drift = TIME * 0.032;
	float fog = texture(vapor,q + vec2(drift,0.04 * sin(TIME * 0.53))).r;
	float curl = texture(vapor,q * 1.68 + vec2(-drift * 0.86, fog * 0.28 + TIME * 0.025)).r;
	float ridge = (p.y - 652.0 - 19.0 * sin(p.x * 0.005 + TIME * 0.32) - fog * 37.0) / 55.0;
	float band = exp(-ridge * ridge) * smoothstep(0.28, 0.85, fog * 0.67 + curl * 0.47);
	float trail = falloff((p - vec2(1388.0 - 119.0 * sound,619.0 - 31.0 * sound))/vec2(299.0,102.0));
	float cold = smoothstep(0.34,0.80, curl * 0.69 + fog * 0.5);
	float cloud = cold * trail * (0.12 + 0.23 * tension + breath * sound * 0.64);
	float alpha = band * (0.23 + 0.11 * tension) + cloud;
	alpha *= smoothstep(410.0,481.0,p.y) * (1.0 - smoothstep(755.0,847.0,p.y));
	COLOR = vec4(mix(vec3(0.28,0.56,0.62), tint, 0.68 * trail),alpha * (1.0 - revealed));
}
