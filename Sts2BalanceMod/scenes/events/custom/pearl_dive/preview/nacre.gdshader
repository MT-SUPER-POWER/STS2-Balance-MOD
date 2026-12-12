shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D gem : source_color;
uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool use_gem = false;
instance uniform float glint = 0.0;

void fragment() {
	vec3 n = normalize(NORMAL);
	vec2 uv = n.xy * vec2(0.441, -0.441) + 0.5;
	uv = (region.xy + uv * region.zw) / vec2(textureSize(gem, 0));
	vec3 colour = use_gem ? texture(gem, uv).rgb * vec3(0.12,0.10,0.29) : vec3(0.033,0.014,0.06);
	float rim = 1.0 - smoothstep(0.11,0.34,n.z);
	colour += vec3(0.20,0.12,0.28)*rim*max(-n.y,0.0);
	colour += vec3(0.12,0.051,0.20) * smoothstep(0.78,0.98,dot(n,vec3(0.38,0.54,0.75))) * glint;
	colour *= smoothstep(-0.01,0.19,n.z);
	vec2 point = abs(n.xy - vec2(0.34,0.52));
	float star = 1.0 - smoothstep(0.0,0.013 + 0.055 * glint, point.x*0.24 + point.y*0.15 + point.x*point.y*8.0);
	ALBEDO = colour + vec3(0.96,0.79,1.0) * (star + (1.0-smoothstep(0.035,0.085,length(point))));
}
