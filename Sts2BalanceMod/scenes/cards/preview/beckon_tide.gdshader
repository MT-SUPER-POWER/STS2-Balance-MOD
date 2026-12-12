shader_type canvas_item;
render_mode unshaded;

uniform sampler2D waves : repeat_enable, filter_linear;
uniform sampler2D tide : repeat_enable, filter_linear;
uniform sampler2D mist : repeat_enable, filter_linear;
uniform float phase;
uniform float heartbeat;
uniform float pull;
uniform float flare;
uniform float released;
uniform float undertow;
varying vec4 shade;
void vertex() {
	shade = COLOR;
}

float lip(vec2 p) {
	vec2 q = abs(p) - vec2(119.,180.);
	return length(max(q, vec2(0.))) + min(max(q.x,q.y),0.) - 24.;
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(402.,524.);
	vec2 delta = p + vec2(5.5,87.25);
	float dist = length(delta);
	float d = lip(p);
	float deep = 1. - smoothstep(16., 24., -d);
	float outside = 1. - smoothstep(30., 50., d);
	// Map Soul Fysh's own call onto expanding, slightly elliptical wavefronts.
	float angle = atan(delta.y, delta.x);
	float radial = length(delta * vec2(0.94,1.08));
	float phi = 0.5 + 0.46 * sin(angle * 3. + phase * 1.45);
	vec2 uv = vec2(radial * 0.00140 - phase * 0.147 + pull * 0.14, phi);
	float echo = texture(waves, uv).r;
	float wave = smoothstep(0.04, 0.61, echo);
	// Two opposing currents break up the silhouette and expose the original frame.
	vec2 flow = p * vec2(0.0036,0.0042) + vec2(-0.065,0.27)*phase;
	float current = texture(mist, flow).r;
	float curl = texture(mist, flow * 1.86 + vec2(0.1, -0.32)*phase + current * 0.225).r;
	float foam = texture(tide, p / 205. + vec2(current * 0.18, phase * 0.085)).r;
	float current_d = d + (current - 0.46)*15.0 + (curl - 0.53)*7. + sin(phase * 3. + angle * 7.)*2.;
	float swell = (7.5 + current * 8. + 3. * heartbeat + 4. * wave);
	float band = abs(current_d - 3.*pull) / swell;
	float body = 1. - smoothstep(0.65,1.13,band);
	float edge = 1. - smoothstep(0.04,0.19, abs(band - 0.87));
	float glint = (1. - smoothstep(0.08,0.26,abs(band - 0.60))) * smoothstep(0.26,0.83, curl);
	float luster = smoothstep(0.45, 0.56, current + 0.54 * (curl - 0.4));
	vec3 dark = vec3(0.015, 0.071, 0.095);
	vec3 green = vec3(0.042, 0.297, 0.304);
	vec3 aqua = vec3(0.16, 0.69, 0.64);
	vec3 gold = vec3(1.0, 0.58, 0.12);
	vec3 color = mix(dark, green, luster * 0.89);
	color = mix(color,aqua, (0.34 + 0.15 * heartbeat) * smoothstep(0.28, 0.72, foam));
	color *= 1. - edge * 0.53;
	color += vec3(0.25,0.82,0.83) * glint * (0.53 + 0.34 * heartbeat);
	float ripple = (1. - smoothstep(0., 30., abs(current_d))) * wave;
	color += mix(vec3(0.39,0.97,0.90),gold,pull) * ripple * (0.36 + heartbeat);
	float haze = 1.0 - smoothstep(0.09, 1.65, band);
	float a = max(max(body * 0.91, edge), max(haze * 0.59, ripple * 0.92));
	// A warm answering wave travels back along the rim only when life is lost.
	float backwash = exp(-0.00097 * pow(abs(dist - undertow * 365.),2.0));
	float heated = clamp(0.24 * pull + flare * 0.35 + backwash * 0.86, 0., 1.);
	color = mix(color, mix(vec3(0.44,0.06,0.02), gold, luster) + glint * 0.6 + ripple * 0.57, heated);
	// The first crest escapes the silhouette, then fades into the water.
	float echo_out = smoothstep(10.,20.,d) * wave * heartbeat;
	color += mix(vec3(0.19,0.8,0.75), gold, heated) * echo_out;
	a = max(a, echo_out * 0.42);
	a *= deep * outside;
	a *= 1. - 0.94 * released;
	COLOR = vec4(color, a) * shade;
}
