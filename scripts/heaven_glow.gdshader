shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;

uniform vec4 glow_color : source_color = vec4(1.0, 0.82, 0.5, 1.0);
uniform float intensity = 1.4;

void fragment() {
	vec2 c = (UV - vec2(0.5, 0.55)) * vec2(1.0, 1.7);
	float a = pow(clamp(1.0 - length(c) * 1.7, 0.0, 1.0), 2.0);
	ALBEDO = glow_color.rgb * intensity;
	ALPHA = a;
}
