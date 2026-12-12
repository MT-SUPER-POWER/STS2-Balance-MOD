shader_type canvas_item;
render_mode unshaded;

uniform vec2 gaze;
uniform float blink;
uniform float heartbeat;
uniform float phase;
uniform float flare;
uniform float released;
varying vec4 ink;
void vertex() {
	ink = COLOR;
}

// Upper and lower contours of the eye in the mounted 1000 x 760 illustration.
// Move the lids over the cornea, leaving the outer silhouette and glints in place.
vec2 lid_edges(float x) {
	const vec2 arc[10] = vec2[10](
		vec2(387.,390.),vec2(253.,450.),vec2(182.,492.),vec2(147.,517.),
		vec2(131.,530.),vec2(131.,537.),vec2(146.,534.),vec2(179.,506.),
		vec2(241.,454.),vec2(362.,364.));
	float section = clamp((x - 131.) / 74.5, 0., 8.999);
	int i = int(section);
	return mix(arc[i], arc[i + 1], fract(section));
}

void fragment() {
	vec2 size = vec2(1000.,760.);
	vec2 pos = UV * size;
	vec2 center = vec2(478.,323.);
	vec2 shift = gaze * vec2(55.,26.);
	vec2 ray = pos - center - shift;
	float pupil = length(ray / vec2(244.,139.));
	float lens = 1. - smoothstep(0.26, 1.11, pupil);
	float contract = 0.08 * sin(phase * 3.6) + heartbeat * 0.12 + flare * 0.53;
	vec2 iris_uv = (pos - shift * lens + ray * lens * contract) / size;
	// The original large portrait has no mipmaps. Filter the moving slivers
	// around the star so a look across the hand does not cause them to sparkle.
	vec2 dx = dFdx(iris_uv) * 0.25;
	vec2 dy = dFdy(iris_uv) * 0.25;
	vec3 pigment = texture(TEXTURE, iris_uv).rgb * 0.28;
	pigment += 0.18 * (texture(TEXTURE, iris_uv - dx - dy).rgb + texture(TEXTURE, iris_uv - dx + dy).rgb
		+ texture(TEXTURE, iris_uv + dx - dy).rgb + texture(TEXTURE, iris_uv + dx + dy).rgb);
	float glint = exp(-pow(abs(ray.x * 0.002 - ray.y * 0.004 - 0.95 * sin(phase * 1.7)), 2.) * 92.);
	float outside = 1. - smoothstep(0.68,1.28, pupil);
	pigment += vec3(0.13,0.24,0.19) * glint * outside * 0.64;
	float fire = (0.19 * heartbeat + flare * 0.86) * exp(-2.55 * pupil * pupil);
	pigment += vec3(1.,0.62,0.14) * fire * smoothstep(0., 0.5, pigment.r);
	pigment += vec3(1.,0.43,0.06) * flare * exp(-20. * pupil);
	pigment *= mix(vec3(1.), vec3(0.53,0.86,0.90), released);

	vec2 bounds = lid_edges(pos.x);
	float span = bounds.y - bounds.x;
	float seam = mix(bounds.x, bounds.y, 0.72);
	float top = mix(bounds.x, seam + 1., blink);
	float low = mix(bounds.y, seam - 1., blink);
	float gap = min(pos.y - top, low - pos.y);
	float outer = min(pos.y - bounds.x, bounds.y - pos.y);
	float cover = smoothstep(-4., 1., outer) * (1. - smoothstep(-2., 2., gap));
	float width = clamp(span * 0.045, 2., 17.);
	float ridge = -gap / width;
	float fold = abs(pos.x - 462.) / 330.;
	float relative = (pos.y - bounds.x) / max(1., span);
	float cut = abs(pos.x - 459.) * 0.0015 + abs(pos.x - 548.) * 0.00061;
	vec3 lid = vec3(0.076,0.25,0.25);
	lid += vec3(0.05,0.102,0.11) * (1.0 - smoothstep(0.50,0.514,cut + relative * 0.46));
	lid *= 1.0 - 0.32 * smoothstep(0.53,0.54,cut + relative * 0.34);
	lid = mix(lid, vec3(0.047,0.159,0.167), step(seam, pos.y));
	lid *= 1.0 - 0.32 * smoothstep(0.95, 1.11, ridge - fold * 3.8);
	float bevel = 1. - smoothstep(0.10,0.24,abs(ridge - 0.91));
	lid = mix(lid,vec3(0.34,0.76,0.77),bevel * (0.90 - 0.54 * fold));
	lid = mix(vec3(0.007,0.046,0.058), lid, smoothstep(0.39,0.52,ridge));
	cover *= smoothstep(4., 24., span) * smoothstep(0.01,0.12,blink);
	pigment = mix(pigment,lid,cover);
	COLOR = vec4(pigment, 1.) * ink;
}
