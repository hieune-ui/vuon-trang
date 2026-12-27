shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;

instance uniform float floor_y = 0.0;
instance uniform float mesh_height = 7.0;
instance uniform float light_range = 11.0;
varying vec3 world_pos;
varying vec3 lens;

void vertex() {
	lens = (MODEL_MATRIX * vec4(0.0, 0.5 * mesh_height, 0.0, 1.0)).xyz;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// The cone continues below the stone. Feather at the actual horizontal plane too.
	float vertical = 1.0 - smoothstep(0.77, 1.0, UV.y);
	float foot = smoothstep(0.0, 0.85, world_pos.y - floor_y);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec2 cell = floor(world_pos.xy * 84.0 + vec2(-0.7, 1.7) * TIME);
	float noise = fract(52.982 * fract(dot(cell, vec2(0.06711, 0.00583))));
	ALBEDO = vec3(0.54, 0.83, 1.0);
	float dist = distance(world_pos, lens);
	ALPHA = (1.0 - smoothstep(0.94 * light_range, light_range, dist)) * vertical * foot * (0.135 + fresnel * 0.34 + 0.06 * pow(noise, 7.0));
}
