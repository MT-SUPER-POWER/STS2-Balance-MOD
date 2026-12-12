shader_type canvas_item;
render_mode unshaded, blend_add;

uniform sampler2D turbulence : filter_linear, repeat_enable;
instance uniform vec3 response = vec3(0.0);

void fragment() {
	vec2 p = UV*vec2(235,319) + vec2(618,205);
	vec2 q = p - vec2(721.0, 431.0);
	vec2 uv = (q + vec2(0.0, TIME*81.0)) / vec2(257.0,400.0);
	float wind = texture(turbulence, uv).r-0.5;
	float eddy = texture(turbulence, uv*vec2(2.72,1.7) + vec2(wind*0.4,0.03*TIME)).r;
	float depth = clamp(-q.y / 149.0, 0.0, 1.0);
	float x = abs(q.x + wind * (13.0 + depth*24.0));
	float glass = (1.0-smoothstep(39.0,48.0,abs(q.x))) * smoothstep(-155.0,-134.0,q.y)
			* (1.0-smoothstep(-2.0,1.0,q.y));
	float hot = response.y + response.z;
	float fill = 0.24 + 0.35*hot + 0.046*sin(TIME*2.6 + q.x*0.13);
	float vapour = smoothstep(0.19,0.62,eddy + wind*0.43) * (1.0 - smoothstep(0.0,41.0,x));
	float light = vapour * (0.73 - depth*0.7 + hot*0.27);
	light += 0.44 * smoothstep(-0.024,0.022, fill + 0.19*wind - depth) * (0.78+0.38*eddy);
	vec3 hue = mix(vec3(1.0,0.37,0.045),vec3(0.66,0.32,1.0),response.y);
	if (glass > 0.0) {
		for (int i=0;i<12;++i) {
			float k = float(i);
			float age = fract(TIME*(0.36+0.12*cos(2.61*k))+0.618*k);
			vec2 center = vec2(31.0*sin(k*4.2+age*1.8)+sin(12.0*age)*2.0, -3.0-age*132.0);
			float radius = (1.3+3.4*fract(k*0.29))*(1.0+age*0.26);
			float edge = abs(length(q-center)-radius);
			light += (1.0-smoothstep(0.05,1.15,edge)) * sin(PI*age) * (0.33 + 0.36*hot);
		}
	}
	float glint = exp(-abs(x-37.0)*1.22) * 0.18;
	COLOR = vec4(hue,glass * (glint + light) * (0.64+hot*0.31));
}
