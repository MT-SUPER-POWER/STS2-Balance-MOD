shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D grain : repeat_enable, filter_linear;
instance uniform float corruption = 0.0;
instance uniform float energy = 1.0;
instance uniform float fold = 0.0;
varying vec3 pos;
varying vec3 n;

void vertex() {
	float u = clamp(abs(VERTEX.x)/1.706,0.0,1.0);
	float v = VERTEX.z > 0.0 ? 0.0 : 1.0;
	float deckle = -0.184 + 0.173*(1.0-exp(-u*9.0)) - 0.087*u*u + 0.007*sin(9.0*u+3.0*v);
	float depth = clamp((VERTEX.y + 0.337)/(0.337 + deckle),0.0,1.0);
	VERTEX.y = mix(VERTEX.y,mix(-0.337,-0.005,depth),fold);
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 pigment = COLOR.rgb;
	vec2 stone_uv = vec2(pos.x + 0.51*pos.z, pos.y - 0.63*pos.z);
	float stain = smoothstep(0.47,0.51,texture(grain,stone_uv*0.37).r);
	float key = dot(n, normalize(vec3(-0.6, 0.92, 0.33)));
	float toon = 0.53 + 0.27 * smoothstep(-0.12,0.06,key) + 0.43 * smoothstep(0.45,0.56,key);
	vec3 stone = pigment * toon * (0.57 + 0.10*stain);
	float metal = smoothstep(0.18,0.50,pigment.r - pigment.b);
	vec3 light = mix(vec3(0.48,0.16,1.0),vec3(1.0,0.055,0.16),corruption);
	float lip = exp(-abs(pos.y + 0.34)*1.79);
	stone += light * lip * (0.024 + pigment*0.44) * energy;
	stone += vec3(0.19,0.12,0.04)*metal*step(0.86,key);
	ALBEDO = stone;
}
