shader_type canvas_item;
render_mode unshaded, blend_add;

// This current belongs to the temple, even after the book is gone.
uniform sampler2D mist : repeat_enable, filter_linear;
uniform float density : hint_range(0.0, 2.0) = 1.0;
uniform float speed : hint_range(0.0, 2.0) = 1.0;

void fragment() {
	vec2 p = UV * vec2(1672.0, 556.0) + vec2(0.0, 385.0);
	float t = TIME * speed;
	// The trail falls toward the viewer and lifts into the dark at the right wall.
	float far_wall = smoothstep(1270.0, 1680.0, p.x);
	float path = 665.0 + 115.0*smoothstep(550.0, 861.0, p.x)
			+ 18.0*sin(p.x*0.016 - t*0.37) - 237.0*far_wall
			- 129.0*smoothstep(1530.0, 1690.0, p.x);
	vec2 q = vec2(p.x, p.y-path);
	float height = smoothstep(1160.0, 1630.0, p.x);
	vec2 uv = q/vec2(743.0, 423.0);
	vec2 curl;
	curl.x = texture(mist, uv*0.76 + vec2(-t*0.024,t*0.022)).r;
	curl.y = texture(mist, uv*1.13 + vec2(0.28-t*0.032,0.54+t*0.019)).r;
	uv += (curl-0.5)*vec2(0.18,0.14);
	float billow = texture(mist, uv + vec2(-t*0.045,t*0.032)).r;
	float detail = texture(mist, uv*2.85 + vec2(-t*0.082, billow*0.24+t*0.086)).r;
	float lace = texture(mist, uv*6.7 + vec2(-t*0.16, t*0.17)).r;
	float d = (q.y + (billow-0.5)*96.0 + (detail-0.5)*38.0)/(1.0 + height*0.72);
	float filament = exp(-pow(abs(d)/12.0,2.0));
	float wisp = exp(-pow(abs(d + 34.0*sin(p.x*0.017 - t*0.7) + 9.0)/23.0,2.0));
	float haze = exp(-pow(abs(d+15.0)/60.0,2.0));
	float falloff = smoothstep(393.0,550.0,p.y) * smoothstep(142.0,222.0,abs(p.x-426.0));
	float alpha = (0.56*filament + 0.44*wisp + 0.60*haze) * falloff
			* smoothstep(0.19,0.77,billow*0.55+detail*0.30+lace*0.15);
	vec3 tint = mix(vec3(0.071,0.28,0.64), vec3(0.034,0.17,0.39), smoothstep(660.0,1020.0,p.x));
	COLOR = vec4(tint, alpha*density);
}
