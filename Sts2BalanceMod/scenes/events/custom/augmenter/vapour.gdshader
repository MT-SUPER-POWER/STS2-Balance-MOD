shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D turbulence : repeat_enable, filter_linear;
instance uniform vec3 response = vec3(0.0);
instance uniform float vanish = 0.0;
instance uniform float dim = 0.0;
varying vec2 p;

void vertex() {
	p = VERTEX - vec2(530.0, 368.0);
}

void fragment() {
	float t = TIME;
	vec2 uv = (p + vec2(27.0, 19.0)*t) / vec2(1037.0,681.0);
	float curl = texture(turbulence, uv + vec2(0.41,0.26)).r - 0.5;
	uv += vec2(curl*0.18,0.11*sin(0.008*p.x+0.75*t+curl));
	float fumes = texture(turbulence, uv * 1.71).r;
	float cloud = smoothstep(0.30, 0.79, mix(texture(turbulence,uv).r,fumes,0.41));
	float slope = clamp(0.37 * (p.x-437.0), 0.0, 221.0);
	float bank = smoothstep(655.0,870.0,p.y+slope+86.0*curl+vanish*411.0);
	float room = 1.0 - smoothstep(806.0,1037.0,p.x);
	float edge = smoothstep(0.62, 1.16, length((p-vec2(879,437))/vec2(936,518)));
	vec3 hue = mix(vec3(0.16,0.108,0.172),vec3(0.39,0.16,0.50),response.y);
	hue = mix(hue,vec3(0.40,0.103,0.041),response.z);
	float vapor = (0.18 + 0.48*cloud) * bank * room;
	vapor += (0.23+0.38*dim)*edge*cloud;
	// Current from the condenser stays behind the dialogue column.
	float height = (454.0-p.y)/382.0;
	float chimney = abs(p.x - 783.0 - 78.0*height + curl*104.0);
	float smoke = (1.0-smoothstep(4.0,83.0,chimney)) * smoothstep(0.0,0.27,height)
			* (1.0-smoothstep(0.34,1.0,height)) * cloud;
	vec3 color = mix(vec3(0.026,0.012,0.035),hue,cloud*0.72) * vapor;
	color += mix(vec3(0.56,0.28,0.085), hue, response.y+0.13) * (0.33+0.38*response.y) * smoke;
	COLOR = vec4(color, clamp(vapor*0.84 + smoke*0.17,0.0,0.91));
}
