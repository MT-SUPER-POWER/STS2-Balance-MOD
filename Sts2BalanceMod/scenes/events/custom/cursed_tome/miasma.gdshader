shader_type canvas_item;
render_mode unshaded, blend_add;

uniform sampler2D pages : filter_linear, repeat_disable;
uniform sampler2D mist : repeat_enable, filter_linear;
instance uniform float corruption = 0.0;
instance uniform float energy = 0.0;

// Read only purple/red ink from the live 3D page projection. Alpha excludes
// the temple; the blue component separates the runes from the brass trim.
float ink_at(vec2 pixel) {
	vec2 uv = (pixel - vec2(65.0, 43.0)) / vec2(720.0, 800.0);
	vec4 print_color = texture(pages, uv);
	float ink = smoothstep(0.05,0.20,print_color.b-print_color.g);
	float inside = 1.0 - smoothstep(145.0,174.0,abs(pixel.x-425.0));
	return ink * print_color.a * inside * smoothstep(0.15,0.33,print_color.r);
}

void fragment() {
	vec2 p = UV * vec2(900.0,640.0);
	float t = TIME;
	vec3 hue = mix(vec3(0.60,0.11,1.0),vec3(1.0,0.045,0.16),corruption);
	float strength = 0.0;
	if (energy > 0.001 && p.x > 154.0 && p.x < 695.0 && p.y > 42.0 && p.y < 494.0) {
		float noise = texture(mist, p/vec2(448.0,316.0) + vec2(t*0.014,t*0.098)).r;
		float pulse = sin(t*2.3 + p.x*0.024 + p.y*0.013);
		float length_px = mix(66.0,156.0,corruption) * (0.85 + noise*0.30);
		// Keep a bright root attached to the strokes, then let it unwind into the air.
		strength = ink_at(p) * (0.08 + 0.03*pulse);
		for (int i=0;i<9;i++) {
			float h = (float(i)+0.6)/9.0;
			float rise = h*h;
			float curl = sin(p.y*0.042+t*1.48+p.x*0.031+rise*3.7);
			vec2 source = p + vec2(11.0*curl+58.0*(noise-0.5),length_px) * rise;
			float wisp = ink_at(source) * (1.0-h) * (0.55+noise);
			strength += wisp * 0.065;
		}
		strength *= smoothstep(0.19,0.64,noise+0.14*pulse);
		// Carry the top lines out into the air in ribbons, retaining the gaps between glyphs.
		float h = clamp((333.0-p.y)/mix(139.0,206.0,corruption),0.0,1.0);
		float pull = 1.0 + 0.92*corruption*h;
		float root_x = 425.0+(p.x-425.0)*pull + h*(26.0*sin(t*1.4+p.y*0.024) + (noise-0.5)*65.0);
		float trails = 0.0;
		for (int i=0; i<8; ++i) {
			float offset = float(i)-3.5;
			trails += ink_at(vec2(root_x+offset*2.4,329.0+offset*7.0));
		}
		float in_air = smoothstep(0.01,0.30,h) * (1.0 - smoothstep(0.54,1.0,h));
		strength += in_air * smoothstep(0.05,3.4,trails) * (0.10+noise*0.32) * (0.80+0.18*pulse);
	}
	COLOR = vec4(hue, min(0.86,strength*energy));
}
