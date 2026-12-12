shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha;

uniform vec3 knot_one;
uniform vec3 knot_two;
uniform vec3 knot_tip;
uniform float phase;
uniform float flare;
uniform float hit;
uniform float presence;
uniform float distance_fade;

varying vec3 rest;
varying float group;
varying float hem;
varying float strand;

// Gently rotate the fabric cross section from -Y to the local tangent.
// The normal follows the same rotation as the mesh.
vec3 follow(vec3 p, vec3 target) {
	vec3 axis = cross(vec3(0.0,-1.0,0.0),target);
	return p + cross(axis,p) + cross(axis,cross(axis,p))/max(0.015,1.0-target.y);
}

void vertex() {
	// The Blender mesh stores the surface category in U and the weave direction in V.
	group = floor(UV.x*8.0);
	strand = UV.y;
	rest = VERTEX;
	hem = 0.0;
	float open = 1.0+0.16*flare-0.21*hit + 0.024*sin(phase);
	VERTEX.y += (clamp(VERTEX.y,-0.69,0.07)+0.30)*(open-1.0);
	if (group==3.0 || group==4.0) {
		vec3 root = vec3(0.0,-0.64,0.0);
		float t = clamp((-VERTEX.y-0.64)/5.93,0.0,1.06);
		vec3 a = mix(root,knot_one,t);
		vec3 b = mix(knot_one,knot_two,t);
		vec3 c = mix(knot_two,knot_tip,t);
		vec3 p = mix(a,b,t);
		vec3 q = mix(b,c,t);
		vec3 dir = normalize(q-p+vec3(0.001,-0.001,0.0));
		vec3 bend = mix(p,q,t);
		float weight = smoothstep(0.0,0.20,t);
		float wave = phase-6.3*t+0.43*VERTEX.x;
		float turn = weight*(0.19*sin(wave)-0.59*t-0.29*hit);
		vec2 offset = mat2(vec2(cos(turn),-sin(turn)),vec2(sin(turn),cos(turn))) * VERTEX.xz;
		vec3 ribbon = vec3(offset.x,0.0,offset.y);
		ribbon.x += sin(wave*1.34)*t*0.39;
		ribbon.z += cos(wave*0.93)*t*0.41;
		if (group==4.0) {
			ribbon.x += UV.y*0.19*sin(phase*2.0-6.1*UV.y);
			ribbon.z += UV.y*0.27*sin(phase-5.7*UV.y);
		}
		// Taper the thin tips into the old path; the hood stays rigid.
		VERTEX = mix(VERTEX,bend+follow(ribbon,dir),weight);
		NORMAL = normalize(mix(NORMAL,follow(NORMAL,dir),weight));
		hem = t;
		if (group==4.0) hem = max(hem,0.87*UV.y);
	}
}

void fragment() {
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) n=-n;
	// The painted palette and highlights are authored in display space. Convert
	// the whole result together on Forward+, including the rim and the stitches.
	vec3 tint = pow(max(COLOR.rgb,vec3(0.0)),vec3(0.4545));
	float edge = 1.0-clamp(dot(n,VIEW),0.0,1.0);
	vec3 key = normalize(vec3(-0.46,0.73,0.52));
	float l = dot(n,key);
	float skin = (0.58 + 0.19*smoothstep(-0.3,-0.16,l)+0.24*smoothstep(0.19,0.24,l)+0.13*smoothstep(0.67,0.70,l));
	float brushed = sin(33.0*rest.y + 2.8*rest.x + sin(7.0*rest.z)*2.3);
	float gloss = dot(n,normalize(vec3(-0.54,0.62,0.55)))+0.022*brushed;
	vec3 pink = mix(vec3(0.96,0.40,0.72),vec3(1.0,0.32,0.32),hit);
	vec3 reflected = mix(vec3(0.46,0.22,0.42),pink,flare*0.88);
	vec3 col = tint*skin*vec3(0.78,0.82,0.89);
	if (group==1.0) {
		// The open mouth and eyelets carry no specular glints.
		col = tint*0.78+pink*0.22*(hit+flare)*max(0.0,n.z);
	} else if (group==2.0) {
		col = tint*(1.04+0.24*l) + pink*(flare+hit)*0.45;
	} else {
		float seam = smoothstep(0.55,0.86,edge);
		float crown = group == 0.0 ? 1.0 : 0.0;
		col += reflected * (0.09*pow(edge,1.8) + (0.08+0.54*max(0.0,n.y))*seam);
		col += pink * (0.094*flare + 0.084*hit) * (0.4+edge);
		col += crown*reflected*(0.15*smoothstep(0.80,0.88,gloss) + 0.52*smoothstep(0.965,0.983,gloss));
		if (group==5.0) col = tint + pink*0.18;
		if (group==3.0 || group==4.0) {
			float silk = sin(21.0*rest.x+6.0*rest.z+rest.y*2.3+sin(2.4*rest.y));
			float fringe = smoothstep(0.76,0.94,edge) * smoothstep(0.26,0.73,l);
			col += reflected * (0.049*silk + 0.21*fringe + 0.027*sin(3.0*hem+phase));
		}
	}
	col += vec3(0.009,0.013,0.031);
	col = mix(col,vec3(0.27,0.14,0.36),0.16*(1.0-distance_fade));
	col = mix(col,pink,0.07*smoothstep(0.47,1.0,hem));
	col = max(col,vec3(0.0));
	ALBEDO = OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2));
	ALPHA = presence * (1.0 - smoothstep(0.56,1.03,hem));
}
