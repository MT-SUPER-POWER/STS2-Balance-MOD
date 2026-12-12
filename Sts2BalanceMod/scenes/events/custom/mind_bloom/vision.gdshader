shader_type canvas_item;
render_mode unshaded;

uniform sampler2D billows : repeat_enable, filter_linear;
instance uniform vec3 flame = vec3(1.0, 0.23, 0.025);
instance uniform vec3 core = vec3(1.0, 0.87, 0.29);
instance uniform float shift = 0.0;
instance uniform float heat = 1.0;
instance uniform float spread = 0.0;
instance uniform float surge = 0.0;

const vec2 BROW = vec2(474.0, 477.0);

// The flames are painted in three values. Animate the light between those
// values while keeping the contours of the sleeping face and skulls fixed.
float oval(vec2 delta, vec2 radius) {
	return 1.0 - smoothstep(0.74, 1.0, length(delta / radius));
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec3 art = COLOR.rgb;
	vec2 q = p - BROW;
	float mask = max(oval(q - vec2(0.0, 78.0), vec2(111.0, 127.0)),
			oval(q - vec2(0.0, 205.0), vec2(71.0, 165.0)));
	float field = 1.0 - smoothstep(737.0, 1015.0, p.x);
	float pulse = 0.5 + 0.5 * sin(TIME * 1.66);
	// Two currents fork at the temples, curling back together above the crown.
	vec2 drift = vec2(q.x + 0.00074 * q.x * q.y, q.y + TIME * 119.0);
	float swell = texture(billows, drift / vec2(650.0, 1100.0)).r;
	drift.x += (swell - 0.5) * 93.0 + 14.0 * sin(drift.y * 0.021);
	float tongues = texture(billows, drift / vec2(342.0, 780.0)).r;
	float wisps = texture(billows, (drift + vec2(73.0, TIME * 91.0)) / vec2(148.0, 498.0)).r;
	float fire = mix(swell, tongues, 0.62) + (wisps - 0.5) * 0.22;
	float warm = smoothstep(0.05, 0.86, art.r - art.b);
	float bright = smoothstep(0.14, 0.75, art.g);
	float alive = warm * (1.0 - mask) * (0.35 + 0.65 * field);

	// The choice travels from the brow to the outer curls of smoke.
	float distance_along_fire = length(q * vec2(1.0, 0.86)) / 740.0 + (fire - 0.5) * 0.25;
	float front = spread * 1.65 - 0.18 - distance_along_fire;
	float wave = smoothstep(-0.12, 0.12, front);
	float crest = (1.0 - smoothstep(0.0, 0.17, abs(front))) * surge;
	float dye = wave * shift * (1.0 - 0.60 * mask);
	vec3 spark = mix(vec3(1.0, 0.39, 0.048), flame, dye);
	vec3 hot = mix(vec3(1.0, 0.91, 0.40), core, dye);
	vec3 lit = mix(art, flame * (0.13 + 0.92 * art.r) + hot * art.g * 0.23, dye * warm);
	lit = mix(lit, hot * (0.86 + 0.14 * art.g), dye * bright);
	lit *= 1.0 + (heat - 1.0) * (0.18 + 0.82 * warm);
	lit += (fire - 0.5) * vec3(0.24, 0.30, 0.17) * alive * heat;
	float lick = smoothstep(0.55, 0.59, fire + 0.13 * (bright - 0.5));
	float edge = smoothstep(0.70, 0.74, fire + 0.09 * bright);
	lit = mix(lit, hot, alive * heat * (0.23 * lick + 0.29 * edge));
	// Reflected light on the cheeks and low fire beneath the smoke.
	float reflected = (0.45 * pulse + 0.55 * swell) * 0.12 + surge * 0.18;
	lit += spark * reflected * mask * (0.32 + art.r * 0.68);
	lit += spark * (swell - 0.3) * 0.13 * warm * (1.0 - bright);
	lit += hot * crest * (0.04 + 0.55 * warm) * field;
	lit += spark * surge * 0.17 * field * smoothstep(0.22, 0.78, fire);
	// Let the smoke close behind the native event text, including long translations.
	float shadow = smoothstep(671.0, 884.0, p.x) * smoothstep(90.0, 312.0, p.y)
			* (1.0 - smoothstep(523.0, 810.0, p.y));
	COLOR.rgb = mix(lit, vec3(0.085, 0.019, 0.104), 0.77 * shadow);
}
