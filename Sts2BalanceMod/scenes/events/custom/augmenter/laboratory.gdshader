shader_type canvas_item;
render_mode unshaded;

// Only the outside of the wide illustration is padded. All points inside
// still correspond to the author's original 1828 x 860 art.
const vec2 SIZE = vec2(1828.0, 860.0);
const vec2 GLASS = vec2(370.0, 353.0);
const vec2 EYE = vec2(453.0, 226.0);
const vec2 BURNER = vec2(721.0, 425.0);
uniform sampler2D turbulence : repeat_enable, filter_linear;
instance uniform vec3 response = vec3(0.0);
instance uniform float blink = 0.0;
instance uniform float vanish = 0.0;
instance uniform float dim = 0.0;
instance uniform float drop = 0.0;
varying vec2 pixel;

void vertex() {
	// Extend only the drawing surface. The texture is sampled at 1:1 in fragment().
	VERTEX = SIZE * 0.5 + (VERTEX - SIZE * 0.5) * vec2(1.85, 2.0);
	pixel = VERTEX;
}

float halo(vec2 delta, vec2 radius) {
	vec2 q = delta / radius;
	return exp(-dot(q,q));
}

void fragment() {
	float t = TIME;
	vec2 p = pixel;
	vec2 uv = clamp(p, vec2(0.5), SIZE - 0.5) / SIZE;
	vec3 art = texture(TEXTURE, uv).rgb;
	vec2 border = max(abs(p - 0.5*SIZE) - 0.5*SIZE, vec2(0.0));
	float depth = length(border);
	vec3 shadow = vec3(0.023, 0.011, 0.029);
	vec3 color = art;
	float breathing = 0.5 + 0.5 * sin(t * 2.33);
	float pulse = 0.56 + 0.30 * sin(t * 4.17) + 0.14 * cos(t * 9.13);
	vec2 air = p / vec2(735.0, 469.0) + vec2(t*0.013, t*0.032);
	float mist = texture(turbulence, air).r;
	float haze = texture(turbulence, air * 1.94 + vec2(mist*0.23, t*0.047)).r;
	float fog = smoothstep(0.24, 0.77, mix(mist,haze,0.46));
	float exposure = smoothstep(0.035, 0.56, art.r);
	vec3 cyan = mix(vec3(0.013,0.84,1.0),vec3(1.0,0.28,0.049),response.z);
	vec3 heat = mix(vec3(1.0,0.39,0.064),vec3(0.66,0.26,1.0),response.y);
	// A deep pool of live coals and its reflection on the brass rim and chains.
	float stove = halo(p - BURNER,vec2(132.0,136.0));
	float cast = halo(p - BURNER,vec2(422.0,336.0));
	float glint = sin(0.067 * p.y - t*2.6) * 0.5 + 0.5;
	float metal = smoothstep(0.052,0.28,art.r - art.b) * (1.0 - smoothstep(0.30,0.73,art.b));
	float brass = metal * (1.0 - smoothstep(278.0,391.0,p.y)) * halo(p-vec2(804.0,179.0),vec2(224.0,248.0));
	color += heat * (cast * exposure * (0.054 + 0.13*fog) + brass * glint * (0.20 + response.y * 0.33));
	color += heat * stove * (0.052 + 0.083*pulse + 0.16*fog + response.y*0.17 + response.z*0.16);
	// Follow the source highlights on the thumb, face, liquid and hood.
	vec2 finger = p - GLASS;
	float vial = halo(finger, vec2(42.0,69.0));
	float skin = halo(finger, vec2(134.0,132.0)) * exposure;
	float shine = (0.56 + breathing*0.36 + response.x*0.83 + response.z*0.56);
	float solvent = smoothstep(0.04,0.26,art.b-art.r)*vial;
	color = mix(color, cyan * (0.67 + art.g*0.38), min(1.0,solvent*response.z*2.0));
	color += cyan * (vial * 0.24 + skin * 0.25 + halo(p-vec2(388,442),vec2(27,13))*drop*0.45) * shine;

	vec2 eye = p - EYE;
	float iris = halo(eye,vec2(48,24))*smoothstep(0.78,0.96,art.r)*smoothstep(0.48,0.78,art.g);
	vec3 amber = mix(vec3(1.0,0.54,0.032),vec3(0.67,0.41,1.0),response.y);
	float lid = 1.0 - smoothstep(8.0 * (1.0 - blink),10.0 * (1.0 - blink) + 0.7,abs(eye.y - eye.x * 0.24));
	color = mix(color,vec3(0.063,0.019,0.012),iris*blink*(1.0-lid));
	color += amber * (1.0-blink) * (0.12 + 0.12*breathing + response.y*0.32) * (halo(eye,vec2(48,28))+iris);
	color += vec3(1.0,0.80,0.27) * iris * (1.0-blink) * glint;
	float arm = halo(p-vec2(99.0,624.0),vec2(140.0,118.0));
	color += vec3(1.0,0.25,0.02)*arm*response.z*exposure*(0.06+0.34*pulse);
	// Start the retreat at the hand and let the mist close around the hood.
	// Keep the distant shelves and the light of the furnace in view.
	float retreat = 1.0-smoothstep(634.0, 935.0, p.x + (fog-0.5)*112.0);
	float contour = smoothstep(211.0, 370.0, p.y + p.x * 0.97 + (haze-0.5)*65.0);
	float front = vanish*1.95 - length(finger)/706.0 + (fog-0.5)*0.52;
	float cover = smoothstep(0.15,0.87,front) * retreat * contour;
	vec3 smoke = shadow + vec3(0.048,0.032,0.057)*fog + heat * cast * 0.10;
	color = mix(color, smoke, cover);
	// The silhouette of the ceiling fades into the unlit margins.
	float outside = smoothstep(0.0, 30.0, depth);
	color = mix(color, shadow * (0.63+fog*0.39), outside);
	color *= 1.0 - 0.83 * dim;
	COLOR = vec4(color, 1.0);
}
