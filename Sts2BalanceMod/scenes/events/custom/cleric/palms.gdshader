shader_type canvas_item;
render_mode unshaded, blend_add;

uniform sampler2D smoke : repeat_enable, filter_linear;
instance uniform float gold = 0.0;
instance uniform float blue = 0.0;
instance uniform float dim = 0.0;

// A rising, tapering tongue of fire. Only this additive layer moves.
float plume(vec2 q, float height, float width, float offset) {
	float t = TIME * (1.91 + offset * 0.13) + offset;
	float h = clamp(q.y / height, 0.0, 1.0);
	float drift = (12.0 + h * 17.0) * sin(h * 6.0 - t) + 7.0 * sin(h * 11.7 - t * 1.89);
	float column = q.x + drift * (0.12 + h);
	float wobble = texture(smoke, vec2(column * 0.004 + offset, q.y * 0.0026 - t * 0.113)).r;
	float span = width * (1.0 - h) * (0.55 + wobble) * (0.83 + 0.19 * sin(h * 18.0 - t * 2.35));
	return (1.0 - smoothstep(span * 0.42, span + 1.1, abs(column)))
		* smoothstep(-7.0,27.0,q.y) * (1.0 - smoothstep(height * 0.78, height,q.y));
}

float orbit(vec2 p, float tilt, float phase, float scale) {
	float a = tilt + 0.12 * sin(TIME * 1.7 + phase);
	vec2 q = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))) * p / vec2(94.0,37.0) / scale;
	float angle = atan(q.y,q.x) - phase - TIME * (1.9 + 0.17 * phase);
	float glow = pow(max(0.0,cos(angle)),2.0);
	float d = abs(length(q) - 1.0);
	return (1.0 - smoothstep(0.002,0.016 + 0.078 * glow,d)) * glow;
}

void fragment() {
	vec2 p = UV * vec2(840.0,610.0);
	vec2 hand = p - vec2(214.0,430.0);
	float spin = orbit(hand,0.43,0.7,1.0 + gold * 0.32) + orbit(hand,1.72,2.3,0.87 + gold * 0.48);
	float heart = 1.0 - smoothstep(24.0, 76.0 + gold * 21.0,length(hand));
	vec2 q = vec2(p.x-587.0,465.0-p.y);
	float a = plume(q,228.0 + 60.0 * blue + 12.0 * sin(TIME * 2.81),43.0,1.0);
	float b = plume(q + vec2(31.0,0.0),158.0 + blue*67.0,21.0,3.5);
	float c = plume(q - vec2(39.0,3.0),153.0 + blue*47.0,23.0,5.4);
	vec3 fire = vec3(0.02,0.53,0.98) * (a * 0.52 + b * 0.77 + c * 0.68);
	vec3 spell = vec3(1.0,0.79,0.13) * (spin * (0.64 + gold * 0.4) + heart * 0.17);
	COLOR = vec4((fire + spell) * (1.0 - dim),1.0);
}
