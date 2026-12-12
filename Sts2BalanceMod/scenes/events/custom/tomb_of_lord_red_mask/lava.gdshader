shader_type canvas_item;
render_mode unshaded;

uniform sampler2D currents : repeat_enable, filter_linear;
instance uniform float wake = 1.0;
instance uniform float tribute = 0.0;
instance uniform float wave = 0.0;
instance uniform vec3 memory_color = vec3(1.0, 0.34, 0.05);

float glow(vec2 p, vec2 radius) {
	vec2 d = p / radius;
	return exp(-dot(d, d));
}

float lava_flow(vec2 route, float t) {
	float foam = texture(currents, (route - vec2(t * 82.0, 0.0)) / vec2(712.0, 239.0)).r;
	float streaks = texture(currents, (route - vec2(t * 126.0, 0.0)) / vec2(380.0, 153.0)).r;
	return mix(foam, streaks, 0.37);
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec3 rock = COLOR.rgb;
	float heat = smoothstep(0.73, 0.99, rock.r) * smoothstep(0.09, 0.28, rock.g);
	float t = TIME;
	float pulse = 0.53 + 0.29 * sin(1.43*t) + 0.18 * sin(2.43*t + p.x * 0.02);
	// The streams on each side of the island turn inwards below the ledge.
	float bank = smoothstep(354.0, 381.0, p.y) * smoothstep(155.0, 194.0, abs(p.x - 423.0));
	float river = max(bank, smoothstep(696.0, 718.0, p.y));
	// Crossfade velocities instead of rotating the UV axes along a bend.
	float falls = 1.0 - smoothstep(557.0, 652.0, p.y) + smoothstep(761.0, 890.0, p.y);
	float distance_to_center = abs(p.x - 451.0);
	vec2 channel = vec2(0.54*p.y - 0.84*distance_to_center, 0.84*p.y + 0.54*distance_to_center);
	float flow = mix(lava_flow(channel, t), lava_flow(p.yx, t*1.3), falls);
	float liquid = heat * river * (1.0 - smoothstep(0.14, 0.28, rock.b));
	vec3 molten = mix(vec3(0.90,0.12,0.008), vec3(1.0,0.50,0.045), smoothstep(0.30,0.47,flow));
	molten = mix(molten, vec3(1.0,0.91,0.28), smoothstep(0.57,0.63,flow));
	vec3 lit = mix(rock, molten, liquid*0.63);
	lit += vec3(0.17,0.055,0.012) * river * smoothstep(0.14,0.64,rock.r) * (flow + pulse - 0.92);

	// Keep the stone lintel dark. The reflected light follows the gold trim.
	float shrine = glow(p - vec2(429.0, 388.0), vec2(179.0, 230.0));
	float shadow = glow(p - vec2(424.0, 380.0), vec2(90.0, 113.0));
	lit *= 1.0 - 0.67 * shadow;
	float trim = smoothstep(0.38,0.95,rock.r)*smoothstep(0.08,0.47,rock.g) * shrine;
	float sweep = 1.0 - smoothstep(0.0, 0.14, abs((p.y - 147.0) / 510.0 - wave));
	lit += memory_color * trim * (0.14 + 0.19*pulse + 0.65*sweep) * tribute;
	lit += vec3(1.0,0.21,0.03) * shrine * 0.064 * pulse * wake;
	lit *= 1.0 - 0.33 * (1.0 - wake) * shrine;
	float haze = smoothstep(723.0, 985.0, p.x) * (1.0 - smoothstep(700.0, 888.0, p.y));
	COLOR.rgb = mix(lit, vec3(0.094, 0.035, 0.078), 0.53 * haze);
}
