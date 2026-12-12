shader_type canvas_item;
render_mode unshaded;

uniform sampler2D grain : repeat_enable, filter_linear;
instance uniform float burn = 0.0;

void fragment() {
	vec2 d = TEXTURE_PIXEL_SIZE * 2.8;
	float nearby = max(max(texture(TEXTURE, UV + d.xy).a, texture(TEXTURE, UV - d.xy).a),
		max(texture(TEXTURE, UV + vec2(d.x,-d.y)).a, texture(TEXTURE, UV - vec2(d.x,-d.y)).a));
	vec4 base = texture(TEXTURE, UV);
	vec3 ink = mix(vec3(0.045,0.014,0.087),base.rgb,base.a);
	float alpha = max(base.a,nearby*0.94);
	if (burn > 0.0 && alpha > 0.0) {
		// Eat through the cover from the lower corners toward the top edge.
		vec2 p = (UV - vec2(0.5,0.45)) * vec2(6.55,5.46);
		float cloud = texture(grain, p * 0.31).r;
		float detail = texture(grain, p * 1.42 + cloud * 0.05).r;
		float edge = 0.62 - 0.30*p.y - 0.18*abs(p.x) + 0.29*(cloud-0.5) + 0.09*(detail-0.5);
		float distance_to_fire = edge - mix(-0.15,1.26,burn);
		float charred = 1.0 - smoothstep(0.02,0.14,distance_to_fire);
		ink = mix(ink,vec3(0.065,0.008,0.019),charred);
		ink += vec3(1.0,0.16,0.016)*exp(-abs(distance_to_fire)*27.0);
		ink += vec3(1.0,0.74,0.19)*exp(-abs(distance_to_fire)*112.0);
		alpha *= smoothstep(-0.013,0.004,distance_to_fire);
	}
	COLOR = vec4(ink,alpha);
}
