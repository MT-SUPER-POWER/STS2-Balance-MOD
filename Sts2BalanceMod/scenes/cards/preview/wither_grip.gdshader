shader_type canvas_item;
render_mode unshaded;

// The packed portraits have no mipmaps. Subpixel samples keep the painted
// ridges from sparkling as the fingers bend, especially at hand scale.
varying vec4 shade;

void vertex() {
	shade = COLOR;
}

void fragment() {
	vec2 dx = dFdx(UV) * 0.25;
	vec2 dy = dFdy(UV) * 0.25;
	vec4 ink = texture(TEXTURE, UV) * 0.28;
	ink += 0.18 * (texture(TEXTURE, UV - dx - dy) + texture(TEXTURE, UV - dx + dy)
		+ texture(TEXTURE, UV + dx - dy) + texture(TEXTURE, UV + dx + dy));
	COLOR = shade * ink;
}
