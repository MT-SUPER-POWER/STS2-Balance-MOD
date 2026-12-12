shader_type canvas_item;
render_mode unshaded;

// World units match the card's 300 x 422 frame, independent of hand zoom.
uniform sampler2D vapor : filter_linear, repeat_enable;
uniform sampler2D grain : filter_linear, repeat_enable;
uniform float phase;
uniform float strength;
uniform float surge_age;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

float edge(vec2 pos) {
	vec2 q = abs(pos) - vec2(127.0, 188.0);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - 17.0;
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(384., 512.);
	float d = edge(p);
	if (d < -43. || d > 46.) {
		discard;
	}
	// Ice shrinks away at the front of a wave. Hot magenta stays in its wake.
	float speed = phase * 0.46;
	float climb = (207. - p.y + 0.34 * (130. - abs(p.x))) / 424.;
	float surge = 1. - smoothstep(0., 0.22, abs(climb - (surge_age * 1.27 - 0.13)));
	vec2 coord = p / vec2(101., 128.);
	coord.x += 0.16 * sin(p.y * 0.029 - phase * 2.4) + 0.05 * phase;
	coord.y += speed;
	float billow = texture(vapor, coord * 0.54).a;
	float curls = texture(vapor, vec2(0.21, 0.47) + coord * vec2(1.3, 1.05) +
		vec2(0.38, 0.26) * billow + vec2(-0.12, 0.22) * phase).a;
	float paper = texture(grain, p / 55.0 + vec2(0.0, 0.35) * phase).r;
	float f = (billow - 0.5) * 1.6 + (curls - 0.5) + 0.32 * (paper - 0.5);
	// The exposed edge is allowed to drift far outside. The inside stops short of the text.
	float room = smoothstep(0., 24., -p.y) + smoothstep(172., 202., p.y);
	float limit = 1. - smoothstep(15. + 12. * room, 23. + 16. * room, -d);
	float appetite = mix(0.45, 1.0, smoothstep(-176., 160., p.y)) + 0.38 * strength + 0.46 * surge;
	float pocket = abs(d - 5. * f) / (12.0 * appetite + 4.);
	float flame = f - pocket + 0.65;
	float veil = smoothstep(-0.95, 0.42, flame);
	float cut = smoothstep(-0.09, 0.08, flame);
	float inner = smoothstep(0.28, 0.42, flame);
	float fire = smoothstep(0.66, 0.78, flame);
	vec3 color = mix(vec3(0.065,0.013,0.12), vec3(0.32,0.018,0.20), veil);
	color = mix(color, vec3(0.095,0.038,0.15), cut);
	color = mix(color, vec3(0.45,0.045,0.26), inner);
	color = mix(color, vec3(0.86,0.055,0.39), fire);
	// Wind tightens into thin arcing threads instead of a smooth uniform glow.
	float filament = abs(flame - (0.12 + 0.18 * sin(coord.y * 4.1)));
	float light = (1. - smoothstep(0.0, 0.112, filament)) * smoothstep(0.26, 0.62, curls);
	color += vec3(0.83, 0.11, 0.38) * light;
	float seam = d + 3.4 + 6.5 * f + 2.7 * sin(p.y * 0.043 + p.x * 0.042 + phase * 3.3);
	float soul = 1.0 - smoothstep(0.7, 2.8 + surge * 1.9, abs(seam));
	float bloom = 1. - smoothstep(0.0, 12., abs(seam));
	float pulse = smoothstep(0.38, 0.81, billow + 0.36 * sin(climb * 12. - 3.1 * phase + p.x * 0.029));
	float cold = clamp(pulse + surge, 0., 1.);
	color = mix(color, vec3(0.16,0.36,0.40), cold * bloom);
	color += cold * (bloom * 0.37 + soul * 0.79) * vec3(0.5,1.,0.88);
	color += surge * (0.10 + 0.18 * fire) * vec3(1., 0.43, 0.44);
	float opacity = max(max(cut * 0.85, veil * 0.72), cold * max(soul, bloom * 0.88));
	COLOR = vec4(color, opacity * limit * (1. - smoothstep(33.,46.,d))) * tint;
}
