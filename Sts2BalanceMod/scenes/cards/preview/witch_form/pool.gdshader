shader_type canvas_item;
render_mode unshaded;
uniform float clock;
uniform float brightness;

// A low, liquid ink pool like the violet floor in the full-art portrait.
void fragment() {
	vec2 p = (UV-0.5)*2.0;
	float r = max(0.001,length(p));
	float a = atan(p.y,p.x);
	float offset = clock*1.570796;
	float wave = sin(a*3.0 + offset + 7.0*r);
	float wave2 = sin(5.0*a - offset + 16.0*r + 0.64*wave);
	float drift = sin(2.0*a + offset - 13.0*r);
	float radial = r + 0.035*wave + 0.042*wave2 + 0.035*drift;
	float ring = sin(radial*24.0 + 1.7*wave - offset);
	float mask = (1.0-smoothstep(0.56,0.99,radial))*smoothstep(0.03,0.29,r);
	vec3 ink = vec3(0.114,0.041,0.156);
	vec3 wine = vec3(0.480,0.138,0.391);
	vec3 highlight = vec3(1.0,0.56,0.79);
	vec3 paint = mix(ink,wine,0.56+0.34*ring+0.1*drift);
	float thin = smoothstep(0.96,1.0,ring);
	vec2 turn = mat2(vec2(cos(offset),sin(offset)),vec2(-sin(offset),cos(offset)))*p;
	float mist = texture(TEXTURE,turn*0.46+0.5).r;
	paint = mix(paint,highlight,(0.23+brightness*0.34)*thin+0.48*mist);
	paint += highlight*brightness*(0.31+0.17*ring);
	COLOR = vec4(paint,mask*0.79)*COLOR.a;
}
