shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D ink : source_color, filter_linear_mipmap_anisotropic;
instance uniform float corruption = 0.0;
instance uniform float energy = 1.0;
instance uniform float progress = 0.0;
instance uniform float fold = 0.0;
varying float curve;

void vertex() {
	// Keep the bound edge fixed along the curved gutter. At PI the page
	// mirrors the right leaf onto the left with exactly the same camber.
	float u = clamp(VERTEX.x / 1.706, 0.0, 1.0);
	float theta = PI * (progress - 0.115*sin(PI*progress)*u*(1.0 - 0.17*VERTEX.z));
	float x = VERTEX.x;
	VERTEX.x = x*cos(theta);
	VERTEX.y = mix(VERTEX.y, -0.003, fold) + (x - 0.07*u)*sin(theta);
	curve = sin(theta);
}

void fragment() {
	vec2 uv = UV;
	if (!FRONT_FACING) { uv.x = 1.0 - uv.x; }
	vec3 tex = texture(ink,uv).rgb;
	float glyph = 1.0 - smoothstep(0.04,0.21,tex.g);
	float flicker = sin(TIME * 2.7 + uv.y*19.0 + uv.x*3.0);
	float seam = smoothstep(0.0,0.12,abs(uv.x-0.5));
	vec3 vellum = tex * mix(vec3(0.95,0.90,1.05),vec3(1.0,0.65,0.67),corruption);
	vec3 rune = mix(vec3(0.22,0.014,0.46),vec3(0.50,0.006,0.07),corruption);
	vec3 col = mix(vellum,rune*(0.48+0.32*flicker)*energy,glyph);
	ALBEDO = col * (0.60+seam*0.40) * (1.0-0.27*curve) * (0.76+0.24*energy);
}
