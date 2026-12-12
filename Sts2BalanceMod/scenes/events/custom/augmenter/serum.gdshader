shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

instance uniform vec3 response = vec3(0.0);
instance uniform float activity = 0.0;
instance uniform float drain = 0.0;
instance uniform float drip = 0.0;
instance uniform float clock = 0.0;
instance uniform float fade = 0.0;

float halo(vec2 q, vec2 radius) {
	q /= radius;
	return exp(-dot(q,q));
}

// Liquid rises along the glass. The free surface stays level in world space.
void fragment() {
	vec2 p = UV * vec2(240.0, 312.0) + vec2(268.0,192.0);
	vec2 axis = normalize(vec2(18.8, 67.0));
	vec2 local = p - vec2(361.4,320.5);
	vec2 q = vec2(dot(local,vec2(axis.y,-axis.x)), dot(local,axis));
	float width = 8.6 + q.y*0.014;
	float casing = (1.0 - smoothstep(width-0.85, width+0.3, abs(q.x)))
		* smoothstep(0.5,3.5,q.y) * (1.0-smoothstep(66.5,69.0,q.y));
	float level = local.y - 8.0 - 54.0*drain + 0.023*q.x*q.x + sin(clock*3.5 + q.x*0.26)*0.92;
	float wet = smoothstep(-0.9,0.8,level);
	float surface = 1.0 - smoothstep(0.12,1.45,abs(level));
	vec3 hue = mix(vec3(0.01,0.82,1.0),vec3(0.77,0.33,1.0),response.y);
	hue = mix(hue,vec3(1.0,0.30,0.022),response.z);
	vec3 dark = vec3(0.025,0.057,0.080) + hue * (0.18 + 0.14*cos(q.x*0.52));
	vec3 fluid = hue * (0.44 + 0.42 * halo(q,vec2(6.5,81.0)) + 0.13 * sin(q.y*0.12+clock*3.0));
	if (casing > 0.0) {
		for (int i = 0; i < 8; ++i) {
			float k = float(i);
			float life = fract(clock * (0.31 + 0.16*sin(k*3.8)) + k * 0.618);
			float y = 65.0 - life*58.0;
			float x = sin(k*5.52+life*3.6)*5.0 + sin(life*11.0+k);
			float r = (1.1+0.95*fract(k*0.719)) * smoothstep(0.0,0.16,life);
			vec2 b = q - vec2(x,y);
			float ring = 1.0 - smoothstep(0.05,0.74,abs(length(b)-r));
			fluid *= 0.99 - 0.55 * (1.0-smoothstep(0.0,r+0.1,length(b)));
			fluid += vec3(0.72,0.94,1.0) * (0.57*ring + halo(b+vec2(0.54)*r, vec2(0.66))) * sin(PI*life);
		}
	}
	vec3 body = mix(dark,fluid,wet) + surface * vec3(0.86,0.96,1.0);
	float specular = halo(vec2(q.x+5.3,q.y-23.0),vec2(0.88,34.0));
	body += vec3(0.47,0.67,0.78)*specular;
	float flash = halo(q - vec2(0.0, 11.0+activity*69.0),vec2(22.0,6.0)) * sin(PI*activity);
	vec3 aura = hue * (0.16*halo(q-vec2(0.0,36.0),vec2(16.0,42.0)) + 0.47*flash);
	// A bead builds below the needle and breaks on the thumb.
	vec2 d = p - vec2(391.0, 440.5 + drip * 3.3);
	float bead = 1.0-smoothstep(2.0+drip,3.0+drip,length(d*vec2(1.0,0.83)));
	aura += hue * (halo(d,vec2(7.0+drip*5.0)) * (0.39 + drip*0.53) + bead);
	aura += vec3(0.88,1.0,1.0) * halo(d + vec2(1.1), vec2(0.94));
	COLOR = vec4(body * casing * 0.95 + aura, casing * 0.95) * (1.0 - fade);
}
