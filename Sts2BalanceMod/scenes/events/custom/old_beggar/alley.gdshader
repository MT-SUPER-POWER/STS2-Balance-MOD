shader_type canvas_item;
render_mode unshaded;
uniform sampler2D haze : repeat_enable, filter_linear;
instance uniform float offering = 0.0;
instance uniform float reveal = 0.0;
instance uniform float dim = 0.0;
const vec2 SIZE = vec2(1828.0, 860.0);

float oval(vec2 v, vec2 radius) {
	vec2 p = v / radius;
	return exp(-dot(p,p));
}

void vertex() {
	VERTEX = (VERTEX - 0.5 / TEXTURE_PIXEL_SIZE) * 1.78 + 0.5 / TEXTURE_PIXEL_SIZE;
}

void fragment() {
	vec2 uv = (UV - 0.5) * 1.78 + 0.5;
	vec2 p = uv * SIZE;
	vec3 paint = texture(TEXTURE,clamp(uv,vec2(0.0004),vec2(0.9996))).rgb;
	vec2 hand = p - vec2(373.0,428.0);
	vec2 border = abs(p - SIZE * 0.5) - SIZE * 0.5;
	float smoke = texture(haze,p / vec2(435.0,186.0) + TIME * vec2(0.039,0.024)).r;
	float flicker = 0.53 + 0.23 * sin(TIME * 1.74) + 0.13 * cos(TIME * 3.4) + 0.10 * cos(TIME * 5.3);
	float street = oval(p-vec2(536.0,393.0),vec2(190.0,239.0));
	float lantern = smoothstep(0.48,0.94,paint.r) * smoothstep(0.26,0.55,paint.g - paint.b);
	float cells = texture(haze, vec2(floor(p.x/19.0),floor(p.y/24.0)) * 0.13 + TIME * 0.019).r;
	paint *= 1.0 + street * lantern * (0.74 * cells - 0.37);
	vec3 amber = vec3(1.0,0.42,0.06);
	vec3 cold = vec3(0.10,0.76,1.0);
	paint += amber * (0.07 + 0.13 * flicker) * oval(p - vec2(574.0,119.0),vec2(62.0,66.0));
	float height = 28.0 + 8.0 * flicker + 2.5 * sin(2.43 * TIME);
	float h = clamp((127.0 - p.y) / height,0.0,1.0);
	float tip = 574.0 + h * h * (4.0 * sin(TIME * 2.14) + 3.1 * sin(TIME * 3.75));
	float spark = 1.0 - smoothstep(1.0,2.0 + (1.0-h)*5.0,abs(p.x-tip));
	paint += vec3(0.97,0.46,0.02) * spark * smoothstep(0.0,0.4,h) * (1.0-smoothstep(0.78,1.0,h));
	paint += amber * street * smoothstep(0.42,0.85,smoke) * 0.111;
	paint += amber * oval(p - vec2(536.0,579.0),vec2(138.0,83.0)) * flicker * paint.r * 0.48;
	float glint = offering * (0.71 + 0.16 * sin(TIME * 3.21));
	paint += (amber + cold * 0.34) * glint * oval(hand,vec2(66,45)) * 0.65;
	paint += cold * oval(hand,vec2(126,108)) * smoothstep(0.04,0.23,reveal) * 0.49;
	paint *= 1.0 - dim * 0.43;
	vec3 night = vec3(0.012,0.016,0.032) + vec3(0.007,0.031,0.065)
		* oval(p - vec2(510.0,15.0),vec2(130.0,157.0)) * (0.59 + smoke);
	paint = mix(paint,night,max(smoothstep(-28.0,0.0,border.x),smoothstep(-78.0,0.0,border.y)));
	// Open a gap at the outstretched palm. Behind it is the live Cleric scene.
	float transition = smoothstep(0.0,1.0,reveal);
	float rough = texture(haze,p/307.0 + vec2(smoke * 0.25,0.12 * TIME)).r;
	float distance_to_hand = length(hand * vec2(0.72,1.0));
	float rim = distance_to_hand - (1490.0 * transition - 84.0) + 67.0 * (rough - 0.5);
	float edge = exp(-abs(rim) / 27.0) * smoothstep(0.0,0.12,reveal);
	paint += mix(cold,amber,rough * 0.75) * edge * 0.70;
	COLOR = vec4(paint, smoothstep(-32.0,27.0,rim));
}
