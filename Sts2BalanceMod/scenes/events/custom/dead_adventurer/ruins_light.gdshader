shader_type canvas_item;
render_mode unshaded;

// Read the existing Exordium plate at its original coordinates. Colour and
// illumination are separate from the art and can fade all the way back to it.
uniform sampler2D vapor : repeat_enable, filter_linear;
instance uniform float amount = 1.0;
instance uniform float tension = 0.0;
instance uniform float reaction = 0.0;
instance uniform float focus = 0.0;
instance uniform vec2 beam = vec2(800.0, 716.0);
instance uniform vec2 origin = vec2(0.0);
instance uniform vec3 warning = vec3(0.20, 0.69, 0.88);
instance uniform float sound = 0.0;
instance uniform float discovered = 0.0;
varying vec2 point;

void vertex() {
	point = VERTEX - origin;
}

float halo(vec2 p, vec2 radius) {
	vec2 v = p / radius;
	return exp(-dot(v,v));
}

void fragment() {
	vec2 p = point;
	vec3 paint = COLOR.rgb;
	float floor_mask = smoothstep(615.0, 733.0, p.y);
	float stone = smoothstep(0.03, 0.42, dot(paint, vec3(0.39,0.42,0.19)));
	vec3 shade = paint * mix(vec3(0.80,0.97,1.25), vec3(0.71,0.77,0.95), floor_mask);
	// Cold light from the broken arch and the high left opening.
	vec2 arch = p - vec2(1002.0, 461.0);
	float portal = halo(arch, vec2(96.0,215.0)) * smoothstep(0.065,0.23,paint.r);
	float spill = halo(p - vec2(944.0,685.0),vec2(258.0,67.0));
	float doorway = halo(p - vec2(334.0,385.0),vec2(111.0,197.0));
	float ray_x = p.x - 0.72 * p.y;
	float clouds = texture(vapor,vec2(ray_x * 0.00235 - TIME * 0.016,0.15 + TIME * 0.008)).r;
	float shafts = smoothstep(0.32,0.84,clouds) * halo(vec2(ray_x - 111.0,p.y - 348.0),vec2(267.0,483.0));
	float quiet = 1.0 - 0.38 * tension;
	vec3 moon = vec3(0.24,0.72,0.84);
	shade += moon * quiet * (portal * 0.55 + doorway * stone * 0.62 + shafts * 0.21 + spill * (0.14 + 0.28 * stone));
	// Raking light reveals only the nearby tiles, leaving shadow between the stones.
	float pool = halo(p - vec2(802.0,732.0),vec2(285.0,102.0));
	float scan = halo(p - beam,vec2(142.0,75.0));
	float glow = 0.84 + 0.086 * sin(TIME * 2.37) + 0.035 * cos(TIME * 5.47);
	shade += vec3(1.0,0.58,0.21) * (0.2 + 0.8 * stone)
		* (pool * (0.23 * glow + 0.26 * reaction) + 0.52 * scan * focus);
	float alcove = halo(p - vec2(1440.0,528.0),vec2(303.0,246.0));
	shade += warning * (alcove + 0.39 * halo(p - vec2(1405.0,736.0),vec2(315.0,47.0)))
		* (0.45 + stone) * (sound * (0.15 + tension * 0.24) + discovered * 0.47);
	float vignette = smoothstep(0.5,1.2,length((p - vec2(923.0,565.0))/vec2(1083.0,635.0)));
	shade *= 1.0 - vignette * (0.42 + 0.25 * tension);
	shade *= 1.0 - 0.55 * halo(p - vec2(960.0,273.0),vec2(414.0,150.0));
	COLOR.rgb = mix(paint, shade, amount);
}
