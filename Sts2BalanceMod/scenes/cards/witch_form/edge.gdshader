shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

// Both passes are transparent, premultiplied viewport textures. A small
// coverage filter keeps the threadwork legible at ordinary combat scale.
void fragment() {
	vec2 d = 0.27*max(TEXTURE_PIXEL_SIZE,fwidth(UV));
	vec4 col = texture(TEXTURE, UV)*0.38;
	col += 0.155*(texture(TEXTURE,UV+d) + texture(TEXTURE,UV-d)
		+texture(TEXTURE,UV+vec2(d.x,-d.y)) + texture(TEXTURE,UV-vec2(d.x,-d.y)));
	COLOR = col;
}
