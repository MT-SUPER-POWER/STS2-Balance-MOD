shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

// Shared ink palette with valve.svg and basin.svg. The UV guide breaks the
// light bands along individual ridges so they move with the animated shell.
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D cuts : filter_linear_mipmap_anisotropic, repeat_disable;
uniform int part : hint_enum("Blue shell", "Lining", "Rolled rim", "Ivory") = 0;
instance uniform bool upper_valve;
instance uniform bool hinge_fold;
instance uniform float tide_time = 0.0;
instance uniform float opening = 0.0;
instance uniform float pearl_light = 1.0;
varying vec3 point;

void vertex() {
	point = VERTEX;
}

float band(float threshold, float value) {
	float w = max(0.014, fwidth(value) * 0.65);
	return smoothstep(threshold-w,threshold+w,value);
}

vec3 blue_shell(float v) {
	vec3 c = mix(vec3(.031,.063,.141),vec3(.08,.112,.225),band(.17,v));
	c = mix(c,vec3(.164,.207,.35),band(.30,v));
	c = mix(c,vec3(.276,.353,.545),band(.46,v));
	c = mix(c,vec3(.394,.493,.655),band(.61,v));
	c = mix(c,vec3(.624,.746,.837),band(.76,v));
	return mix(c,vec3(.709,.862,.90),band(.93,v));
}

vec3 lining(float v) {
	vec3 c = mix(vec3(.067,.047,.122),vec3(.167,.12,.241),band(.15,v));
	c = mix(c,vec3(.319,.218,.337),band(.35,v));
	c = mix(c,vec3(.52,.335,.431),band(.53,v));
	return mix(c,vec3(.737,.518,.527),band(.71,v));
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float key = dot(n,normalize(vec3(.65,.82,.25)));
	float side = clamp(abs(dot(n,VIEW)),0.0,1.0);
	// Sample a brush-width patch to keep the fine paint grain out of the ink thresholds.
	vec2 dUV = vec2(.0045,0.0);
	vec3 mean = texture(paint,UV).rgb * .32 + (
		texture(paint, UV+dUV).rgb + texture(paint, UV-dUV).rgb +
		texture(paint, UV+dUV.yx).rgb + texture(paint, UV-dUV.yx).rgb) * .17;
	vec3 pigment = pow(max(mean,vec3(0.0)),vec3(0.45455));
	float value = dot(pigment,vec3(.28,.51,.21));
	float current = sin(point.x*2.7 + point.z*3.5 + .54*sin(point.y*5.1 + tide_time*.7) - tide_time*.88);
	vec3 color;
	if (part == 0) {
		float brush = texture(cuts,UV).r - .5;
		float grain = smoothstep(.10,.52,value);
		float v = .068 + .32*grain + .29*key + brush*1.02;
		if (!upper_valve) {
			v = .022 + .32*grain + .23*dot(n,vec3(.76,.10,.48)) + brush*.90;
		}
		// UV2 follows the nine flutes sculpted in Blender. Keep the ink
		// inside each groove and the broken highlights on its lit shoulder.
		float rib = (UV2.x * 12.0 - 6.0) * TAU;
		float weight = smoothstep(.98,2.36,point.z);
		float cut = 1.0 - smoothstep(-.98,-.55,cos(rib));
		float flash = smoothstep(.65,.99,cos(rib-.73)) * smoothstep(.21,.73,key);
		v += (.074*cos(rib) - .163*cut + .109*flash) * weight;
		color = blue_shell(v);
		float water = .5 + .5*current;
		float edge = (1.0-band(.18 + water*.07,side)) * smoothstep(.04,.5,n.x);
		color = mix(color,vec3(.65,.87,.91),edge*.68);
		color += vec3(.019,.047,.046)*water*max(0.0,key);
	} else if (part == 1) {
		float exposed = smoothstep(.4,3.8,point.z);
		float shade = (value-.10)*1.6 + exposed*.32 + opening*.10 + .09*key;
		color = lining(shade - (upper_valve ? .13 : .0));
		vec2 d = (point.xz-vec2(0.0,2.45))/vec2(1.07,.85);
		if (hinge_fold) {
			color = mix(vec3(.067,.047,.122),vec3(.162,.118,.232),1.0-smoothstep(-.15,.22,point.y+.14*abs(point.x)));
		} else if (!upper_valve) {
			color += vec3(.11,.03,.17)*exp(-dot(d,d))*pearl_light*opening;
			color *= 1.0 - .60*(1.0-smoothstep(.38,.89,length(d)))*pearl_light;
		}
	} else if (part == 2) {
		float lit = .46 + .39*key + (value-.4)*.23 + .13*sin(UV2.x*12.0*TAU);
		float gleam = band(.39,lit) * (1.0-smoothstep(.072,.114,abs(UV.y-.086)*3.0));
		color = mix(vec3(.145,.115,.22),vec3(.355,.339,.477),band(.28,lit));
		color = mix(color, upper_valve ? vec3(.63,.742,.81) : vec3(.875,.684,.613),gleam);
		color += vec3(.18,.18,.15)*band(.80,lit);
	} else {
		color = mix(vec3(.53,.33,.34),vec3(.97,.864,.68),band(.12,key));
	}
	ALBEDO = pow(max(color,vec3(0.0)),vec3(2.2));
}
