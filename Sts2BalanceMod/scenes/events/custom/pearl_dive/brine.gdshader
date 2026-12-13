shader_type canvas_item;
render_mode unshaded;

instance uniform bool animated = true;
instance uniform bool bank = false;
instance uniform bool playing = false;

void fragment() {
	vec3 c = COLOR.rgb;
	if (animated) {
		float t = TIME*.64;
		vec2 p = UV * vec2(1920.0,1080.0);
		float water = sin(.042*p.y + sin(.017*p.x + t) + t*.9);
		float lap = sin(.081*p.y - .031*p.x + .74*water - t*.75);
		float reflection = .24 + .43*smoothstep(.26,.94,water) + .33*smoothstep(.52,.92,lap);
		float wet = smoothstep(.012,.073,c.g-c.r);
		vec2 d = bank ? (p-vec2(463.0,747.0))/vec2(438.0,212.0) : (p-vec2(469.0,354.0))/vec2(411.0,346.0);
		float intensity = exp(-dot(d,d)) * (playing ? .48 : 1.0);
		c += intensity * reflection * (vec3(.15,.32,.25)*wet + vec3(.021,.086,.085));
	}
	COLOR.rgb = c;
}
