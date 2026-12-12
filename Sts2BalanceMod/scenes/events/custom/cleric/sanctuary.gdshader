shader_type canvas_item;
render_mode unshaded;

uniform sampler2D smoke : repeat_enable, filter_linear;
instance uniform float gold = 0.0;
instance uniform float blue = 0.0;
instance uniform float dim = 0.0;
instance uniform float mist = 1.0;
const vec2 SIZE = vec2(1828.0, 860.0);

void vertex() {
	// Extend only the shadows beyond the full illustration for taller screens.
	VERTEX = (VERTEX - 0.5 / TEXTURE_PIXEL_SIZE) * 1.78 + 0.5 / TEXTURE_PIXEL_SIZE;
}

float light_at(vec2 d, vec2 radius) {
	vec2 q = d / radius;
	return exp(-dot(q, q));
}

void fragment() {
	vec2 uv = (UV - 0.5) * 1.78 + 0.5;
	vec2 p = uv * SIZE;
	vec3 paint = texture(TEXTURE,clamp(uv,vec2(0.0004),vec2(0.9996))).rgb;
	vec2 edge = abs(p - SIZE * 0.5) - SIZE * 0.5;
	float air = texture(smoke,p / vec2(621.0,212.0) + TIME * vec2(0.021,0.005)).r;
	float haze = texture(smoke,p / vec2(376.0,140.0) - vec2(TIME * 0.029, air * 0.29)).r;
	float low = light_at(p - vec2(390.0, 735.0), vec2(635.0,122.0));
	float drift = smoothstep(0.27,0.83,air * 0.62 + haze * 0.53) * low * mist;
	float halo_l = light_at(p - vec2(210.0,425.0),vec2(167.0,167.0));
	float halo_r = light_at(p - vec2(583.0,393.0),vec2(155.0,200.0));
	float warmth = 0.17 + 0.039 * sin(TIME * 1.92) + 0.03 * sin(TIME * 0.92 + 1.8) + gold * 0.53;
	float cold = 0.14 + 0.035 * sin(TIME * 2.53 + 0.27) + 0.03 * cos(TIME * 3.71) + blue * 0.50;
	vec3 amber = vec3(1.0,0.61,0.11);
	vec3 cyan = vec3(0.025,0.59,1.0);
	// Let the spells bounce onto the shoulders and cave, keeping the hand-painted edges.
	float skin = smoothstep(0.03,0.36,paint.b) * (1.0 - smoothstep(0.62,0.89,paint.g));
	vec3 aura = amber * warmth * halo_l + cyan * cold * halo_r;
	paint += aura * (0.6 + 0.49 * skin) * (1.0 - 0.72 * smoothstep(0.64,0.94,paint.g));
	float helm = light_at(p - vec2(400.0,235.0),vec2(70.0,52.0));
	float metal = smoothstep(0.31,0.66,paint.r - paint.b) * helm;
	float sweep = fract(TIME * 0.145 + 0.14);
	float strip = (p.x - 0.44 * (p.y - 235.0) - 254.0 - sweep * 735.0) / 12.0;
	paint += metal * (vec3(1.0,0.85,0.55) * exp(-strip * strip) * 0.94 + vec3(0.23,0.47,0.62) * blue);
	paint += (vec3(0.13,0.39,0.65) + aura) * drift * 0.34;
	paint += (amber * gold * halo_l + cyan * blue * halo_r) * low * 0.3;
	// Fade into a softly lit cave before reaching the edge, never repeat a row of pixels.
	vec3 shadow = vec3(0.007,0.017,0.038) + vec3(0.011,0.039,0.082)
		* light_at(p - vec2(342.0,345.0), vec2(454.0,647.0)) * (0.36 + air);
	paint = mix(paint, shadow, max(smoothstep(-49.0,0.0,edge.x), smoothstep(-83.0,0.0,edge.y)));
	COLOR = vec4(paint * (1.0 - 0.37 * dim),1.0);
}
