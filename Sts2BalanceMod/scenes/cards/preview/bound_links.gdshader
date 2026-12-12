shader_type canvas_item;
render_mode unshaded;

// The mounted Bound texture has the chain relief in R, a moving light map in G,
// and a feathered silhouette in A. Keep the original four corner strands.
uniform float phase;
uniform vec3 catch_amount;
uniform float hit;
uniform float sealed;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 v = UV - 0.5;
	vec2 side = vec2(sign(v.x), smoothstep(-0.16, -0.09, v.y) * 2. - 1.);
	vec2 p = abs(v);
	// Pull the two ends feeding this diagonal, then let the other one follow.
	// The original lower right chain stops noticeably lower than the left.
	float engaged = side.x * side.y > 0.0 ? catch_amount.x : catch_amount.y;
	float tension = engaged * 0.66 + catch_amount.z * 0.34;
	float pin = smoothstep(-0.16, -0.02, v.y) * (1. - smoothstep(0.0, 0.40, v.y));
	float lag = dot(side, vec2(1.42, 0.79));
	float track = p.y - p.x;
	float free_play = 1. - tension * 0.64;
	float bow = sin(phase * 3.7 + lag + 9. * track) * 0.018 * free_play;
	float shake = 0.007 * sin(phase * 6.6 - 20. * track + lag) * free_play;
	float wave = sin(phase * 2.8 - 12. * track + lag);
	vec2 uv = UV + side * (vec2(0.79,0.61) * (bow + shake) + vec2(0.91,-0.7) * wave * 0.013);
	uv += v * (hit * 0.055 + 0.032 * tension);
	uv += vec2(side.x * 0.047, side.x > 0.0 ? 0.150 : 0.027) * pin * engaged;
	vec4 strand = texture(TEXTURE, uv);
	float pixels = texture(TEXTURE, uv + vec2(0.003, 0.004)).a;
	float high = texture(TEXTURE, uv - vec2(0.002, 0.003)).a;
	float metal = clamp((strand.r - 0.38) * 1.6, 0., 1.);
	float glint = texture(TEXTURE, uv * vec2(0.42,0.7) + vec2(phase * 0.44, -phase * 0.12)).g;
	float chase = pow(0.5 + 0.5 * cos(phase * 4.7 + lag + 27. * track), 4.);
	vec3 dark = vec3(0.135, 0.056, 0.255);
	vec3 gold = mix(vec3(0.97, 0.68, 0.26), vec3(1., 0.24, 0.19), sealed);
	vec3 rim = mix(vec3(0.46, 0.21, 0.9), vec3(1.0, 0.13, 0.36), sealed);
	vec3 paint = mix(dark, gold, metal * (0.52 + 0.52 * glint));
	paint = mix(paint, vec3(1.0, 0.95, 0.67), metal * smoothstep(0.65,1.,glint) * 0.69);
	paint += vec3(0.8,0.64,0.41) * (0.74 * chase + max(0.,hit) * 1.1) * metal;
	paint += (pixels - high) * vec3(0.48, 0.4, 0.31);
	float line = smoothstep(0.46, 0.88, strand.a);
	paint = mix(rim * (0.74 + chase + hit), paint, line);
	float a = max(strand.a, high * 0.74);
	COLOR = vec4(paint, a * (0.85 + tension * 0.12)) * tint;
}
