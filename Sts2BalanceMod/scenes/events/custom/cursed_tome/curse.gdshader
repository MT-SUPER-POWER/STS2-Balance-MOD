shader_type canvas_item;
render_mode unshaded;

instance uniform float gaze = 0.0;
instance uniform vec2 sigil = vec2(518.0, 371.0);
uniform sampler2D manuscript : source_color, filter_linear_mipmap;

float halo(vec2 delta, vec2 radii) {
	vec2 q = delta / radii;
	return exp(-dot(q, q));
}

// A narrow slit opens in the drifting ink. Both lids close over the iris.
vec3 watching_eye(vec3 base, vec2 p, float t, float amount) {
	float blink = smoothstep(0.94, 1.0, cos(t * 1.9));
	float opening = amount * (1.0 - 0.98 * blink);
	vec2 q = p / 81.0;
	float lid = abs(q.y) - 0.395 * pow(max(0.0,1.0 - q.x*q.x),1.62) * opening;
	float shape = 1.0 - smoothstep(0.96, 1.03, abs(q.x));
	vec3 rim = vec3(1.0, 0.22, 0.33);
	vec3 col = base + rim * amount * shape * 0.46 * exp(-10.0 * abs(lid));
	vec2 iris = q;
	float r = length(iris);
	float ring = 1.0 - smoothstep(0.36, 0.39, r);
	vec3 sclera = vec3(0.12, 0.014, 0.17);
	vec3 fire = mix(vec3(1.0, 0.67, 0.32), vec3(0.96, 0.16, 0.23), smoothstep(0.22,0.24,r));
	fire = mix(vec3(0.066, 0.006, 0.09), fire, smoothstep(0.047, 0.071, abs(iris.x) + iris.y*iris.y));
	fire += halo(iris + vec2(0.084, 0.12), vec2(0.045)) * 0.95;
	col = mix(col, mix(sclera, fire, ring), shape * amount * (1.0 - smoothstep(-0.018, 0.008, lid)));
	return col + rim * shape * amount * 0.8 * exp(-69.0 * abs(lid));
}


void fragment() {
	vec2 p = UV*vec2(500.0,480.0) + vec2(190.0,10.0);
	vec2 eye = mix(sigil,vec2(425.0,183.0 + sin(TIME*1.3)*4.0),smoothstep(0.0,1.0,gaze));
	vec2 q = (p - eye)/(0.23+0.77*gaze);
	vec3 mark = watching_eye(vec3(0.045,0.008,0.081), q, TIME, gaze);
	// Project the etched rays and orbit from the same manuscript as the right page.
	vec2 st = (vec2(1147.0,484.0) + q*3.05) / vec2(1536.0,1024.0);
	vec3 pigment = texture(manuscript,st).rgb;
	float rays = (1.0-smoothstep(0.1,0.55,pigment.g)) * smoothstep(0.018,0.090,pigment.b-pigment.g);
	rays *= (1.0 - smoothstep(66.0,72.0,abs(q.y))) * (1.0 - smoothstep(107.0,114.0,abs(q.x)));
	float mask = 1.0 - smoothstep(0.59,1.21,length(q / vec2(100.0,56.0)));
	rays *= smoothstep(0.80,1.12,length(q/vec2(90.0,48.0)));
	COLOR = vec4(mix(mark,vec3(1.0,0.43,0.36),rays),gaze*max(mask,rays));
}
