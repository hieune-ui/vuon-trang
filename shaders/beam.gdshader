shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
void fragment(){
	float flicker = 0.96 + 0.04*sin(TIME*19.0);
	ALBEDO = vec3(0.47,0.82,1.0);
	ALPHA = flicker * (0.14 + 0.36 * pow(1.0-abs(dot(NORMAL,VIEW)), 3.0));
}
