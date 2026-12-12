shader_type canvas_item;
render_mode unshaded;

instance uniform float seed_phase = 0.0;
instance uniform float sun = 0.0;
varying float fold;

void vertex() {
	// A shared gust moves across the stands. Each rail pins its own top edge.
	float u = UV.x;
	float v = UV.y;
	float local = TIME * (1.62 + 0.34 * sin(seed_phase)) + seed_phase;
	float gust = 0.56 + 0.32 * sin(TIME * 0.83 - MODEL_MATRIX[3].x * 0.005);
	float ripple = 6.5 * v - local + 1.1 * u + 0.35 * sin(local * 1.57);
	float crest = 12.7 * v - local * 1.48 + u * 3.0;
	float slack = v * (0.25 + 0.75 * v);
	float billow = slack * (0.25 * gust * sin(ripple) + 0.055 * sin(crest));
	// The mesh shortens when it bows into depth.
	VERTEX.x = u - 0.5 + billow + 0.19 * gust * slack;
	VERTEX.y = v - v * v * (0.034 + 0.032 * gust * cos(ripple) + 0.017 * sin(crest));
	fold = 0.085 * sin(14.0 * u + v * 1.8 + 0.6 * sin(local))
		+ (0.12 * cos(ripple) + 0.06 * cos(crest)) * v - 0.22 * exp(-v * 16.0);
}

void fragment() {
	// Integrate the fine gold embroidery over a pixel on the distant tiers.
	vec2 dx = dFdx(UV) * 0.26;
	vec2 dy = dFdy(UV) * 0.26;
	vec4 dye = 0.25 * (texture(TEXTURE, UV - dx - dy) + texture(TEXTURE, UV + dx - dy)
		+ texture(TEXTURE, UV - dx + dy) + texture(TEXTURE, UV + dx + dy));
	vec3 shadow = dye.rgb * vec3(0.54, 0.50, 0.62) + vec3(0.10, 0.042, 0.058);
	vec3 golden = dye.rgb * vec3(0.88, 0.88, 0.57) + vec3(0.22, 0.14, 0.09);
	COLOR = vec4(mix(shadow, golden, sun) * (1.0 + fold), dye.a);
}
