shader_type canvas_item;
render_mode unshaded;

// Local flame coordinates. The wick is at (0.5, 0.92), and only the
// silhouette above it moves. This layer never samples the room texture.
instance uniform float phase = 0.0;
instance uniform float width = 0.16;

#include "res://Sts2BalanceMod/scenes/events/custom/match_and_keep/flame_motion.gdshaderinc"

void fragment() {
	vec2 flame = flame_shape(UV - vec2(0.5, 0.92), candle_time(phase), phase, width, 0.0);
	vec3 fire = mix(vec3(1.0, 0.35, 0.035), vec3(1.0, 0.78, 0.12), flame.x * smoothstep(0.18, 0.92, UV.y));
	fire = mix(fire, vec3(1.0, 0.94, 0.53), flame.y);
	COLOR = vec4(fire, flame.x) * COLOR;
}
