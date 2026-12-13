shader_type canvas_item;
render_mode unshaded;

varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	vec2 d = TEXTURE_PIXEL_SIZE * 7.0;
	float rim = max(max(texture(TEXTURE, UV + vec2(d.x,0.0)).a, texture(TEXTURE, UV - vec2(d.x,0.0)).a),
		max(texture(TEXTURE, UV + vec2(0.0,d.y)).a, texture(TEXTURE, UV - vec2(0.0,d.y)).a));
	vec4 surface = texture(TEXTURE, UV);
	COLOR = vec4(mix(vec3(0.023,0.035,0.092), surface.rgb, surface.a), max(surface.a,rim)) * tint;
}
