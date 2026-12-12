shader_type canvas_item;
render_mode unshaded;

instance uniform float wake = 1.0;
instance uniform float tribute = 0.0;
instance uniform float wave = 0.0;
instance uniform vec3 memory_color = vec3(1.0, 0.36, 0.04);

// Keep the relic's silhouette and painted facets. Edge light comes from
// below the mask, where the three votives and the molten river are.
void fragment() {
	vec4 art = texture(TEXTURE, UV);
	float pigment = smoothstep(0.08, 0.31, art.r);
	vec2 d = TEXTURE_PIXEL_SIZE * 3.3;
	float lower = texture(TEXTURE, UV + vec2(0.0, d.y)).r;
	float side = min(texture(TEXTURE, UV + vec2(d.x, 0.0)).r, texture(TEXTURE, UV - vec2(d.x, 0.0)).r);
	float edge = smoothstep(0.13,0.5,art.r - min(lower, side));
	float facet = smoothstep(0.49, 0.98, art.r);
	vec3 enamel = art.rgb * vec3(0.97, 0.52, 0.45) * (0.60 + 0.46 * facet);
	float light = 0.5 + 0.27 * sin(TIME * 2.07) + 0.23 * sin(TIME * 3.63 + UV.x * 5.1);
	enamel *= 0.69 + 0.22*wake + 0.10*light;
	vec3 ember = vec3(1.0,0.37,0.035);
	enamel += ember * (0.20 + 0.27*wake) * edge * (0.31 + UV.y);
	enamel += ember * smoothstep(0.28, 0.9, UV.y) * (0.07 + 0.12*light) * facet;
	float gleam = 1.0 - smoothstep(0.0, 0.16, abs(0.73*UV.y + 0.27*UV.x - wave));
	enamel += memory_color * (0.15 + 0.19 * edge + 0.60 * gleam) * tribute * facet;
	COLOR = vec4(enamel * pigment, art.a * mix(0.25, 1.0, pigment));
}
