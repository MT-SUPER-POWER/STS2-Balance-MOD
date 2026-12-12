shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D front : filter_linear;
uniform sampler2D back : filter_linear;
uniform float charge;
varying float face;

void vertex() {
	face = NORMAL.z;
	// BoxMesh normally packs all six faces in a 3×2 atlas. Each printed
	// face here consumes a whole Match and Keep slot, including its margin.
	UV = vec2(0.5 + VERTEX.x * sign(face) / 360.0, 0.5 - VERTEX.y / 492.0);
}

void fragment() {
	// The viewport textures already contain the frame, artwork and lettering.
	vec4 paper = face>0.0 ? texture(front,UV) : texture(back,UV);
	if (abs(face)<0.5) {
		discard;
	}
	if (paper.a < 0.015) {
		discard;
	}
	vec3 pigment = paper.rgb / max(0.001,paper.a);
	float sheen = pow(1.0-abs(dot(normalize(NORMAL),VIEW)),2.0);
	pigment += vec3(1.0,0.72,0.50)*(0.20*sheen + 0.07*charge);
	ALBEDO = OUTPUT_IS_SRGB ? pigment : pow(pigment,vec3(2.2));
	ALPHA = paper.a;
}
