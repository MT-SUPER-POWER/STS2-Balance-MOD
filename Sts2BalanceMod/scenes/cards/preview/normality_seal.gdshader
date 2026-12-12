shader_type canvas_item;
render_mode unshaded;

// One diagonal per play, then the lock lands at the crossing.
uniform float phase;
uniform sampler2D seal_art : filter_linear, repeat_disable;
uniform vec3 catch_amount;
uniform float flash;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}

vec4 lash(vec2 uv, float progress, float flip) {
	vec2 pos = (uv - 0.5) * vec2(258.0 * flip, 152.0);
	vec2 axis = normalize(vec2(258., 141.));
	float along = dot(pos, axis) + 147.0;
	float across = dot(pos, vec2(-axis.y, axis.x));
	float anchor = 1.0 - smoothstep(135., 150., abs(along - 147.));
	float slack = 1.0 - catch_amount.z * 0.87;
	across -= anchor * (10.0 * (1.0-progress) + 3.5 * slack * sin(0.043 * along - phase * 4.0 + flip));
	float lead = progress * 321.0 - along;
	float visible = smoothstep(0., 11., lead) * smoothstep(0., 13., along) * (1.0 - smoothstep(281., 294., along));
	// The two consecutive links between these joints on the lower-left Bound
	// strand have matching ends. Follow its slope and sample across the links.
	float dist = mod((along + 148.0 * (1.0-progress)) / 0.38, 108.0);
	vec2 coord = (vec2(229.,645.) + vec2(0.45,1.) * dist + vec2(1.,-0.45) * across / 0.39) / 1024.;
	vec4 chain = texture(seal_art, coord);
	float bevel = texture(seal_art, coord + vec2(0.003, 0.002)).a - texture(seal_art, coord - vec2(0.003, 0.002)).a;
	float shadow = texture(seal_art, coord - vec2(0.006,0.0)).a;
	float sheen = pow(0.5 + 0.5 * sin(phase * 4.2 - 0.043 * along + flip), 5.);
	float hot = exp(-0.003 * lead * lead);
	vec3 metal = mix(vec3(0.95,0.62,0.24), vec3(0.98,0.37,0.14), catch_amount.z);
	vec3 paint = mix(vec3(0.11,0.042,0.20),metal, smoothstep(0.50, 1.02, chain.r));
	paint += (bevel * 0.42 + sheen * 0.37 + flash * 0.39 + hot) * vec3(1.0,0.89,0.6);
	float coverage = smoothstep(0.54,0.83,chain.a);
	vec3 low = mix(vec3(0.15,0.03,0.23), vec3(0.09,0.03,0.12), shadow);
	return vec4(mix(low, paint, coverage), max(chain.a, shadow * 0.83) * visible);
}

void fragment() {
	vec4 a = lash(UV, catch_amount.x, 1.);
	vec4 b = lash(UV, catch_amount.y, -1.);
	float alpha = a.a + b.a * (1. - a.a);
	vec3 result = (a.rgb * a.a * (1. - b.a) + b.rgb * b.a) / max(alpha, 0.001);
	vec2 eye_uv = (UV - 0.5) / (1.04 + flash * 0.14 * catch_amount.z) + 0.5;
	vec4 eye = texture(TEXTURE,eye_uv);
	float medallion = 1. - smoothstep(0.96, 1.09, length((eye_uv - 0.5) * vec2(5.05, 3.85)));
	float gap = length((eye_uv - vec2(0.5,0.468)) * vec2(8.,5.));
	float blink = 0.5 + 0.5 * sin(phase * 3.9);
	vec3 seal = (eye.rgb - 0.50) * 1.23 + vec3(0.40,0.29,0.14);
	seal += vec3(0.73, 0.24, 0.05) * (0.25 + blink * 0.38 + flash) * (1. - smoothstep(0.0,1.,gap));
	seal += vec3(1.,0.79,0.36) * (0.47 * flash + 0.33 * smoothstep(0.58,0.85,eye.g));
	float eye_a = medallion * eye.a * catch_amount.z;
	result = mix(result, seal, eye_a);
	alpha = max(alpha, eye_a);
	COLOR = vec4(result, alpha) * tint;
}
