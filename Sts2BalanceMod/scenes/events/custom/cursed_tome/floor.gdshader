shader_type canvas_item;
render_mode unshaded, blend_add;

// Fog banks cross the nave both behind and in front of the props.
uniform sampler2D mist : repeat_enable, filter_linear;
uniform bool foreground = false;
uniform float density : hint_range(0.0,2.0) = 1.0;

void fragment() {
	vec2 p = UV * vec2(1672.0,556.0) + vec2(0,385);
	float t = TIME * (foreground ? 1.0 : 0.62);
	float y = foreground ? 821.0 : 574.0;
	float path = y + 32.0*sin(p.x*0.006 + 0.15*t) + 16.0*sin(p.x*0.017 - 0.19*t);
	vec2 uv = vec2(p.x/811.0,(p.y-path)/429.0);
	float a = texture(mist,uv+vec2(t*0.033,-0.015*t)).r;
	float b = texture(mist,uv*1.43+vec2(-t*0.018,a*0.31+t*0.04)).r;
	float c = texture(mist,uv*4.15+vec2(b*0.12,a*0.22+t*0.06)).r;
	float height = p.y-path + (a-0.5)*92.0 + (b-0.5)*58.0;
	float filaments = smoothstep(0.30,0.74,0.3*a+0.5*b+0.2*c);
	float bank = exp(-pow(abs(height)/89.0,2.0)) * (0.06 + filaments*0.48);
	float wisp = exp(-pow(abs(height+19.0*sin(uv.x*15.0+t*.34))/23.0,2.0))*filaments*0.62;
	float edge = smoothstep(0.0,0.15,UV.y)*(1.0-smoothstep(0.86,1.0,UV.y));
	// The rear fog bank passes behind the painted masonry.
	if (!foreground) {
		edge *= smoothstep(130.0,229.0,abs(p.x-426.0)) + 0.04;
	}
	vec3 hue = mix(vec3(0.064,0.37,0.77),vec3(0.034,0.17,0.40),smoothstep(390.0,1180.0,p.x));
	COLOR = vec4(hue, (bank+wisp) * density * edge);
}
