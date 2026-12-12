shader_type canvas_item;
render_mode unshaded, blend_add;

uniform sampler2D currents : repeat_enable, filter_linear;
instance uniform float intensity = 0.5;
instance uniform vec3 tint = vec3(1.0, 0.30, 0.045);

void fragment() {
	// Only the lava falls on either side of the memorial vent smoke.
	vec2 p = UV * vec2(922.0,625.0) + vec2(0.0,74.0);
	vec2 wind = (p + vec2(-14.0, 41.0)*TIME) / vec2(684.0, 610.0);
	float eddy = texture(currents, wind + vec2(0.34,0.19)).r - 0.5;
	wind.x += eddy * 0.108;
	float mist = texture(currents,wind).r;
	float streak = texture(currents,wind*vec2(2.13,1.56)).r;
	float veil = smoothstep(0.28,0.76,mix(mist,streak,0.29));
	float x = p.x + 65.0*eddy;
	float bank = 1.0 - smoothstep(46.0,149.0,min(abs(x-117.0),abs(x-713.0)));
	float bottom = mix(532.0, 602.0, step(480.0,p.x));
	float vertical = smoothstep(0.0,106.0,bottom-p.y) * (1.0 - smoothstep(150.0,392.0,bottom-p.y));
	float edge = smoothstep(0.0,0.09,UV.x)*(1.0-smoothstep(0.91,1.0,UV.x));
	COLOR = vec4(mix(vec3(0.83,0.24,0.067),tint,0.47),veil*vertical*bank*edge*intensity*0.39);
}
