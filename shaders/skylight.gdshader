shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;

// One translucent plane behind the playable path. Broad skylight, no fog volume.
void fragment() {
	float u = UV.x + UV.y * 0.24;
	float soft = exp(-pow(abs(u - 0.64) * 7.4, 2.0));
	float strips = 0.55 + 0.28 * sin(107.0*u) + 0.17 * sin(47.0*u);
	float glow = soft * (0.55 + strips * 0.45);
	float rim = exp(-pow(abs(u - 0.26) * 14.0, 2.0));
	ALBEDO = vec3(1.0, 0.97, 0.86);
	ALPHA = (glow * 0.44 + rim * 0.18) * (1.0-smoothstep(0.12,1.0,UV.y));
}
