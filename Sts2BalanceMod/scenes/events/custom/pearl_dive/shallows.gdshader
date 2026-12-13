shader_type canvas_item;
render_mode unshaded, blend_add;

// Low mist stays behind the pilings. The second, lower layer picks up
// reflected light only where the bank is wet, below the open mouth.
instance uniform bool bank = false;
instance uniform bool playing = false;
uniform float intensity : hint_range(0.0, 1.5) = 0.54;

float hash(vec2 p) {
	vec3 q = fract(p.xyx*vec3(.1031,.11369,.13787));
	q += dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}

float mist(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1.0,0.0)),f.x),
		mix(hash(i+vec2(0.0,1.0)), hash(i+1.0),f.x),f.y);
}

float falloff(vec2 d) {
	return exp(-dot(d,d));
}

void fragment() {
	float t = TIME*.15;
	vec2 p = UV;
	vec2 flow = p * vec2(4.7,7.8);
	float eddy = mist(flow*.58 + vec2(t*.6,0.0));
	flow.y += 1.6*eddy + .1*sin(p.x*27.0-t);
	float wisp = mist(flow-vec2(t,t*.16)) * .57
		+ mist(flow*vec2(2.0,3.5)+vec2(t*.71,-t*.29)) * .29
		+ mist(flow*vec2(4.1,5.3)-vec2(t*.8,0.0)) * .14;
	vec3 glow;
	if (!bank) {
		float distance = p.y - .41;
		float pool = falloff(vec2((p.x-.43)*2.98,distance*6.7));
		float light = falloff((p-vec2(.43,.33))*vec2(5.5,5.7));
		float veil = falloff((p-vec2(.43,.59))*vec2(3.7,5.7));
		glow = vec3(.085,.32,.235) * light * (.56+.47*eddy);
		glow += vec3(.26,.47,.44) * pool * smoothstep(.23,.83,wisp);
		glow += vec3(.11,.28,.34) * veil * smoothstep(.31,.76,wisp);
	} else {
		float curl = smoothstep(.30,.76,wisp);
		float low = falloff(vec2((p.x-.39)*2.98,(p.y-.55)*5.8));
		float wet = falloff(vec2((p.x-.72)*6.2,(p.y-.33)*4.9));
		glow = vec3(.068,.17,.19) * curl * (low+wet);
	}
	float fade = smoothstep(0.0,.13,p.x) * smoothstep(0.0,.16,1.0-p.x)
		* smoothstep(0.0,.17,p.y) * smoothstep(0.0,.16,1.0-p.y);
	COLOR = vec4(glow * intensity * (playing ? .53 : 1.0) * fade,1.0);
}
